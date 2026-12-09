// Package z3 is a small wrapper around the z3 binary (`brew install z3`).
// Expressions are built in Go, turned into SMT-LIB and piped to `z3 -in`,
// so all z3 features (minimize/maximize, Real, BitVec, ...) work without cgo bindings.
//
// Example:
//
//	s := z3.NewSolver()
//	x, y, z := s.Int("x"), s.Int("y"), s.Int("z")
//	s.Assert(x.Add(y, z).Gt(z3.Lit(4)))
//	s.Assert(x.Add(y).Lt(z3.Lit(2)))
//	s.Minimize(z)
//	m, ok := s.Solve() // m[x], m[y], m[z]
package z3

import (
	"bytes"
	"fmt"
	"os/exec"
	"strconv"
	"strings"
)

// Expr is an SMT-LIB expression: a constant, a literal or an operation on them.
type Expr struct {
	smt string
}

func (e Expr) String() string {
	return e.smt
}

// Lit is an integer literal.
func Lit(n int) Expr {
	if n < 0 {
		return Expr{fmt.Sprintf("(- %d)", -n)}
	}
	return Expr{strconv.Itoa(n)}
}

// Raw is an expression written directly in SMT-LIB, e.g. Raw("(abs x)").
func Raw(smt string) Expr {
	return Expr{smt}
}

func op(name string, args ...Expr) Expr {
	parts := make([]string, len(args))
	for i, a := range args {
		parts[i] = a.smt
	}
	return Expr{"(" + name + " " + strings.Join(parts, " ") + ")"}
}

func (e Expr) with(name string, others []Expr) Expr {
	return op(name, append([]Expr{e}, others...)...)
}

// Arithmetic

func (e Expr) Add(o ...Expr) Expr { return e.with("+", o) }
func (e Expr) Sub(o ...Expr) Expr { return e.with("-", o) }
func (e Expr) Mul(o ...Expr) Expr { return e.with("*", o) }
func (e Expr) Div(o Expr) Expr    { return op("div", e, o) } // integer division, rounds down
func (e Expr) Mod(o Expr) Expr    { return op("mod", e, o) } // always >= 0
func (e Expr) Neg() Expr          { return op("-", e) }

// Sum adds any number of expressions, handy when they come from a loop. Sum() is 0.
func Sum(es ...Expr) Expr {
	switch len(es) {
	case 0:
		return Lit(0)
	case 1:
		return es[0]
	}
	return op("+", es...)
}

// Comparisons

func (e Expr) Eq(o Expr) Expr { return op("=", e, o) }
func (e Expr) Ne(o Expr) Expr { return op("distinct", e, o) }
func (e Expr) Lt(o Expr) Expr { return op("<", e, o) }
func (e Expr) Le(o Expr) Expr { return op("<=", e, o) }
func (e Expr) Gt(o Expr) Expr { return op(">", e, o) }
func (e Expr) Ge(o Expr) Expr { return op(">=", e, o) }

// Distinct is true when all expressions have different values.
func Distinct(es ...Expr) Expr { return op("distinct", es...) }

// Logic

func (e Expr) And(o ...Expr) Expr { return e.with("and", o) }
func (e Expr) Or(o ...Expr) Expr  { return e.with("or", o) }
func (e Expr) Not() Expr          { return op("not", e) }

// If is `cond ? then : els`.
func If(cond, then, els Expr) Expr { return op("ite", cond, then, els) }

type Solver struct {
	b     strings.Builder
	ints  []Expr
	reals []Expr
	sorts map[string]string // declared name -> sort
}

func NewSolver() *Solver {
	return &Solver{sorts: map[string]string{}}
}

func (s *Solver) line(l string) {
	s.b.WriteString(l)
	s.b.WriteByte('\n')
}

// Declare declares a constant of any SMT-LIB sort, e.g. Declare("r", "Real").
// Calling it again with the same name returns the same constant.
// Int constants are read back by Solve, Int and Real constants by SolveReal.
func (s *Solver) Declare(name, sort string) Expr {
	e := Expr{name}
	if prev, ok := s.sorts[name]; ok {
		if prev != sort {
			panic(fmt.Sprintf("z3: %s is already declared as %s, not %s", name, prev, sort))
		}
		return e
	}
	s.sorts[name] = sort
	s.line("(declare-const " + name + " " + sort + ")")
	switch sort {
	case "Int":
		s.ints = append(s.ints, e)
	case "Real":
		s.reals = append(s.reals, e)
	}
	return e
}

// Real declares a real (rational) constant, its value is returned by SolveReal.
// Use it when values can be fractional, e.g. exact midpoints: 2*m = a+b.
func (s *Solver) Real(name string) Expr {
	return s.Declare(name, "Real")
}

// Int declares an integer constant, its value is returned by Solve.
// Int("x") again returns the same x, so variables can be referenced by name.
func (s *Solver) Int(name string) Expr {
	return s.Declare(name, "Int")
}

// Ints declares integer constants, e.g. Ints("a", "b") or Ints(names...) from a loop.
func (s *Solver) Ints(names ...string) []Expr {
	es := make([]Expr, len(names))
	for i, n := range names {
		es[i] = s.Int(n)
	}
	return es
}

func (s *Solver) Assert(e Expr) {
	s.line("(assert " + e.smt + ")")
}

func (s *Solver) Minimize(e Expr) {
	s.line("(minimize " + e.smt + ")")
}

func (s *Solver) Maximize(e Expr) {
	s.line("(maximize " + e.smt + ")")
}

// SMT returns the SMT-LIB script built so far, for debugging or `z3 file.smt2`.
func (s *Solver) SMT() string {
	return s.b.String()
}

// Solve runs z3 and returns the values of all Int constants: m[x].
// ok is false when the constraints are unsatisfiable (or z3 gives up).
func (s *Solver) Solve() (m map[Expr]int, ok bool) {
	vals, ok := s.run(s.ints)
	if !ok {
		return nil, false
	}
	m = make(map[Expr]int, len(s.ints))
	for i, v := range s.ints {
		m[v] = parseInt(vals[i])
	}
	return m, true
}

// SolveReal runs z3 and returns the values of all Int and Real constants as float64: m[x].
// ok is false when the constraints are unsatisfiable (or z3 gives up).
func (s *Solver) SolveReal() (m map[Expr]float64, ok bool) {
	vars := append(append([]Expr{}, s.ints...), s.reals...)
	vals, ok := s.run(vars)
	if !ok {
		return nil, false
	}
	m = make(map[Expr]float64, len(vars))
	for i, v := range vars {
		m[v] = parseReal(vals[i])
	}
	return m, true
}

// run checks the script and returns the printed value of each var.
func (s *Solver) run(vars []Expr) (vals []string, ok bool) {
	script := s.SMT() + "(check-sat)\n"
	for _, v := range vars {
		script += "(eval " + v.smt + ")\n"
	}

	cmd := exec.Command("z3", "-in")
	cmd.Stdin = strings.NewReader(script)
	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	out, err := cmd.Output()
	lines := strings.Split(strings.TrimSpace(string(out)), "\n")
	if lines[0] == "unsat" || lines[0] == "unknown" {
		return nil, false
	}
	if lines[0] != "sat" || err != nil || len(lines) != len(vars)+1 {
		panic(fmt.Sprintf("z3 failed: %v\n%s%s\nscript:\n%s", err, out, stderr.String(), script))
	}
	return lines[1:], true
}

// parseReal parses z3 numbers: "7", "7.0", "(- 7.0)", "(/ 29.0 2.0)", "(- (/ 29.0 2.0))".
func parseReal(s string) float64 {
	s = strings.TrimSpace(s)
	if strings.HasPrefix(s, "(- ") {
		return -parseReal(strings.TrimSuffix(strings.TrimPrefix(s, "(- "), ")"))
	}
	if strings.HasPrefix(s, "(/ ") {
		parts := strings.Fields(strings.TrimSuffix(strings.TrimPrefix(s, "(/ "), ")"))
		if len(parts) == 2 {
			return parseReal(parts[0]) / parseReal(parts[1])
		}
	}
	f, err := strconv.ParseFloat(s, 64)
	if err != nil {
		panic(fmt.Sprintf("z3: can't parse number %q", s))
	}
	return f
}

// parseInt parses z3 integers: "7" or "(- 7)".
func parseInt(s string) int {
	s = strings.TrimSpace(s)
	neg := strings.HasPrefix(s, "(- ")
	if neg {
		s = strings.TrimSuffix(strings.TrimPrefix(s, "(- "), ")")
	}
	n, err := strconv.Atoi(s)
	if err != nil {
		panic(fmt.Sprintf("z3: can't parse int %q", s))
	}
	if neg {
		return -n
	}
	return n
}
