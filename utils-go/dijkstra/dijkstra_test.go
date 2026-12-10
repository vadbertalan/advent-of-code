package dijkstra

import (
	"testing"
)

type graph map[string][]Edge[string]

func (g graph) neighbors(s string) []Edge[string] {
	return g[s]
}

func isNode(target string) func(string) bool {
	return func(s string) bool { return s == target }
}

func TestShortestPath(t *testing.T) {
	g := graph{
		"A": {{To: "B", Cost: 1}, {To: "C", Cost: 4}},
		"B": {{To: "C", Cost: 2}, {To: "D", Cost: 7}},
		"C": {{To: "D", Cost: 3}},
		"E": {{To: "A", Cost: 1}},
	}

	tests := []struct {
		name       string
		start, end string
		want       int
	}{
		{"cheaper path through more nodes", "A", "D", 6},
		{"start is end", "A", "A", 0},
		{"unreachable", "A", "E", -1},
		{"unknown start", "X", "A", -1},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got := ShortestPath(tt.start, isNode(tt.end), g.neighbors)
			if got != tt.want {
				t.Errorf("ShortestPath(%q, %q) = %d, want %d", tt.start, tt.end, got, tt.want)
			}
		})
	}
}

func TestShortestPathCycle(t *testing.T) {
	g := graph{
		"A": {{To: "B", Cost: 1}},
		"B": {{To: "A", Cost: 1}, {To: "C", Cost: 5}},
	}

	if got := ShortestPath("A", isNode("C"), g.neighbors); got != 6 {
		t.Errorf("got %d, want 6", got)
	}
	if got := ShortestPath("A", isNode("Z"), g.neighbors); got != -1 {
		t.Errorf("got %d, want -1", got)
	}
}
