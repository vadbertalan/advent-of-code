package graph

import (
	"reflect"
	"slices"
	"testing"
)

func TestWDGraph(t *testing.T) {
	g := NewWDGraph[string, int]()
	val := "start"
	g.AddNode("A", &val)
	g.AddNode("A", nil) // idempotent, keeps value
	g.AddNode("B", nil)
	g.AddEdge("A", "B", 5)
	g.AddEdgeUpsert("B", "A", 7)
	g.AddEdgeUpsert("B", "C", 2)
	g.AddEdgeUpsert("D", "C", 3)

	if g.Values["A"] != "start" {
		t.Errorf("Values[A] = %q, want %q", g.Values["A"], "start")
	}

	nodes := g.GetNodes()
	slices.Sort(nodes)
	if want := []string{"A", "B", "C", "D"}; !reflect.DeepEqual(nodes, want) {
		t.Errorf("GetNodes() = %v, want %v", nodes, want)
	}

	// Direction matters: A->B and B->A are separate edges with own weights
	if w, ok := g.Weight("A", "B"); !ok || w != 5 {
		t.Errorf("Weight(A, B) = %d, %t, want 5, true", w, ok)
	}
	if w, ok := g.Weight("B", "A"); !ok || w != 7 {
		t.Errorf("Weight(B, A) = %d, %t, want 7, true", w, ok)
	}
	if _, ok := g.Weight("C", "B"); ok {
		t.Errorf("Weight(C, B) found, want no edge")
	}

	// Re-adding overwrites the weight
	g.AddEdge("A", "B", 9)
	if w, _ := g.Weight("A", "B"); w != 9 {
		t.Errorf("Weight(A, B) after overwrite = %d, want 9", w)
	}

	edges := g.GetEdges()
	slices.SortFunc(edges, func(a, b [2]string) int {
		return slices.Compare(a[:], b[:])
	})
	wantEdges := [][2]string{{"A", "B"}, {"B", "A"}, {"B", "C"}, {"D", "C"}}
	if !reflect.DeepEqual(edges, wantEdges) {
		t.Errorf("GetEdges() = %v, want %v", edges, wantEdges)
	}

	incoming := g.GetIncomingNodesOf("C")
	slices.Sort(incoming)
	if want := []string{"B", "D"}; !reflect.DeepEqual(incoming, want) {
		t.Errorf("GetIncomingNodesOf(C) = %v, want %v", incoming, want)
	}

	g.RemoveEdge("B", "C")
	if g.HasEdge("B", "C") {
		t.Errorf("HasEdge(B, C) after RemoveEdge = true, want false")
	}
	if !g.HasEdge("D", "C") {
		t.Errorf("HasEdge(D, C) = false, want true")
	}
}

func TestWDGraphAddEdgeMissingNodePanics(t *testing.T) {
	defer func() {
		if recover() == nil {
			t.Errorf("AddEdge with missing node did not panic")
		}
	}()
	g := NewWDGraph[int, int]()
	g.AddNode("A", nil)
	g.AddEdge("A", "X", 1)
}

func TestWDGraphSetValue(t *testing.T) {
	g := NewWDGraph[string, int]()
	g.AddEdgeUpsert("A", "B", 1)
	g.SetValue("A", "x")
	g.SetValue("A", "y") // overwrites
	if g.Values["A"] != "y" {
		t.Errorf("Values[A] = %q, want %q", g.Values["A"], "y")
	}

	defer func() {
		if recover() == nil {
			t.Errorf("SetValue on missing node did not panic")
		}
	}()
	g.SetValue("X", "z")
}

func TestWDGraphValue(t *testing.T) {
	g := NewWDGraph[string, int]()
	val := "start"
	g.AddNode("A", &val)
	g.AddNode("B", nil) // value unknown

	if v, ok := g.Value("A"); !ok || v != "start" {
		t.Errorf("Value(A) = %q, %t, want %q, true", v, ok, "start")
	}
	if v, ok := g.Value("B"); ok {
		t.Errorf("Value(B) = %q, true, want no value", v)
	}
	if _, ok := g.Value("X"); ok {
		t.Errorf("Value(X) found, want no value for missing node")
	}

	g.SetValue("B", "later")
	if v, ok := g.Value("B"); !ok || v != "later" {
		t.Errorf("Value(B) after SetValue = %q, %t, want %q, true", v, ok, "later")
	}
}

func TestWDGraphAddNodeUpsert(t *testing.T) {
	g := NewWDGraph[string, int]()
	g.AddNodeUpsert("A", "x") // inserts
	g.AddEdgeUpsert("A", "B", 5)
	g.AddNodeUpsert("A", "y") // overwrites value, keeps edges
	g.AddNodeUpsert("B", "z") // node without value gets one

	if v, ok := g.Value("A"); !ok || v != "y" {
		t.Errorf("Value(A) = %q, %t, want %q, true", v, ok, "y")
	}
	if v, ok := g.Value("B"); !ok || v != "z" {
		t.Errorf("Value(B) = %q, %t, want %q, true", v, ok, "z")
	}
	if w, ok := g.Weight("A", "B"); !ok || w != 5 {
		t.Errorf("Weight(A, B) = %d, %t, want 5, true", w, ok)
	}
	if n := len(g.GetNodes()); n != 2 {
		t.Errorf("len(GetNodes()) = %d, want 2", n)
	}
}
