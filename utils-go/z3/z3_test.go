package z3

import (
	"fmt"
	"testing"
)

func TestSolve(t *testing.T) {
	s := NewSolver()
	x, y := s.Int("x"), s.Int("y")
	s.Assert(x.Add(y).Eq(Lit(-10)))
	s.Assert(x.Sub(y).Eq(Lit(4)))
	m, ok := s.Solve()
	if !ok || m[x] != -3 || m[y] != -7 {
		t.Fatalf("got %v %v, want x=-3 y=-7", m, ok)
	}
}

func TestSystemFromLoop(t *testing.T) {
	// 2x + 3y -  z = 3
	//  x -  y + 2z = 9
	// 3x + 2y + 2z = 16
	A := [][]int{{2, 3, -1}, {1, -1, 2}, {3, 2, 2}}
	b := []int{3, 9, 16}

	s := NewSolver()
	xs := make([]Expr, 3)
	for j := range xs {
		xs[j] = s.Int(fmt.Sprintf("x%d", j))
	}
	for i, row := range A {
		terms := []Expr{}
		for j, a := range row {
			terms = append(terms, Lit(a).Mul(xs[j]))
		}
		s.Assert(Sum(terms...).Eq(Lit(b[i])))
	}
	m, ok := s.Solve()
	if !ok || m[xs[0]] != 2 || m[xs[1]] != 1 || m[xs[2]] != 4 {
		t.Fatalf("got %v %v, want 2 1 4", m, ok)
	}
}

func TestUnsat(t *testing.T) {
	s := NewSolver()
	x := s.Int("x")
	s.Assert(x.Gt(Lit(1)).And(x.Lt(Lit(0))))
	if _, ok := s.Solve(); ok {
		t.Fatal("want unsat")
	}
}

func TestMinimize(t *testing.T) {
	s := NewSolver()
	ab := s.Ints("a", "b")
	a, b := ab[0], ab[1]
	s.Assert(a.Ge(Lit(0)))
	s.Assert(b.Ge(Lit(0)))
	s.Assert(Lit(3).Mul(a).Add(Lit(5).Mul(b)).Eq(Lit(34)))
	s.Minimize(Sum(ab...))
	m, ok := s.Solve()
	if !ok || m[a] != 3 || m[b] != 5 {
		t.Fatalf("got %v %v, want a=3 b=5", m, ok)
	}
}

func TestBigInt(t *testing.T) {
	s := NewSolver()
	x := s.Int("x")
	s.Assert(x.Eq(Lit(1_000_000_000_000).Mul(Lit(1000))))
	m, ok := s.Solve()
	if !ok || m[x] != 1_000_000_000_000_000 {
		t.Fatalf("got %v %v", m, ok)
	}
}

func TestExprSMT(t *testing.T) {
	x, y, z := Raw("x"), Raw("y"), Raw("z")
	tests := []struct {
		got  Expr
		want string
	}{
		{x.Add(y, z).Gt(Lit(4)), "(> (+ x y z) 4)"},
		{x.Add(y).Lt(Lit(2)), "(< (+ x y) 2)"},
		{Lit(-3), "(- 3)"},
		{If(x.Ne(y), x.Mod(Lit(2)), Distinct(x, y, z).Not()), "(ite (distinct x y) (mod x 2) (not (distinct x y z)))"},
	}
	for _, tt := range tests {
		if tt.got.String() != tt.want {
			t.Errorf("got %s, want %s", tt.got, tt.want)
		}
	}
}

func TestIntSameName(t *testing.T) {
	s := NewSolver()
	s.Assert(s.Int("x").Add(s.Int("y")).Eq(Lit(5)))
	s.Assert(s.Int("x").Eq(Lit(2)))
	m, ok := s.Solve()
	if !ok || len(m) != 2 || m[s.Int("x")] != 2 || m[s.Int("y")] != 3 {
		t.Fatalf("got %v %v, want x=2 y=3", m, ok)
	}

	defer func() {
		if recover() == nil {
			t.Fatal("want panic when redeclaring x as Real")
		}
	}()
	s.Declare("x", "Real")
}

func TestSolveReal(t *testing.T) {
	// m is exactly halfway between a and b, which are not whole numbers
	s := NewSolver()
	a, b, m := s.Real("a"), s.Real("b"), s.Int("m")
	s.Assert(Lit(2).Mul(m).Eq(a.Add(b)))
	s.Assert(a.Sub(b).Eq(Lit(5)))
	s.Assert(m.Eq(Lit(-3)))
	vals, ok := s.SolveReal()
	if !ok || vals[a] != -0.5 || vals[b] != -5.5 || vals[m] != -3 {
		t.Fatalf("got %v %v, want a=-0.5 b=-5.5 m=-3", vals, ok)
	}
}

func TestParseReal(t *testing.T) {
	for in, want := range map[string]float64{"7": 7, "7.0": 7, "(- 7.0)": -7, "(/ 29.0 2.0)": 14.5, "(- (/ 1.0 4.0))": -0.25} {
		if got := parseReal(in); got != want {
			t.Errorf("parseReal(%q) = %v, want %v", in, got, want)
		}
	}
}
