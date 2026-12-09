package graph

import (
	"fmt"
)

// Weighted directed graph: N is the node value type, E the edge value (weight) type.
// At most one edge per (from, to) pair; adding it again overwrites the weight.
type WDGraph[N, E any] struct {
	Neighbors map[string]map[string]E
	Values    map[string]N
}

func NewWDGraph[N, E any]() *WDGraph[N, E] {
	return &WDGraph[N, E]{
		Neighbors: make(map[string]map[string]E),
		Values:    make(map[string]N),
	}
}

// Idempotent: does not insert same node twice.
// value may be nil: the node is created without a value; set it later with SetValue.
func (g *WDGraph[N, E]) AddNode(node string, value *N) {
	_, ok := g.Neighbors[node]
	if !ok {
		g.Neighbors[node] = map[string]E{}
		if value != nil {
			g.Values[node] = *value
		}
	}
}

// Like AddNode, but always sets value: inserts node if missing, else overwrites its value (edges kept).
func (g *WDGraph[N, E]) AddNodeUpsert(node string, value N) {
	g.AddNode(node, nil)
	g.Values[node] = value
}

// Sets (or overwrites) the value of an existing node; panics if the node is missing.
func (g *WDGraph[N, E]) SetValue(node string, value N) {
	_, ok := g.Neighbors[node]
	if !ok {
		panic(fmt.Sprintf("Node %s does not exist in graph", node))
	}
	g.Values[node] = value
}

// Value of node; ok is false if the node has no value set (or does not exist).
func (g *WDGraph[N, E]) Value(node string) (value N, ok bool) {
	value, ok = g.Values[node]
	return
}

func (g *WDGraph[N, E]) GetNodes() []string {
	nodes := []string{}
	for node := range g.Neighbors {
		nodes = append(nodes, node)
	}
	return nodes
}

func (g *WDGraph[N, E]) AddEdge(from, to string, weight E) {
	_, ok := g.Neighbors[from]
	if !ok {
		panic(fmt.Sprintf("Node %s does not exist in graph", from))
	}

	_, ok = g.Neighbors[to]
	if !ok {
		panic(fmt.Sprintf("Node %s does not exist in graph", to))
	}

	g.Neighbors[from][to] = weight
}

// Like AddEdge, but does not fail if from or to is not found, inserts them instead.
func (g *WDGraph[N, E]) AddEdgeUpsert(from, to string, weight E) {
	g.AddNode(from, nil)
	g.AddNode(to, nil)
	g.Neighbors[from][to] = weight
}

func (g *WDGraph[N, E]) RemoveEdge(from, to string) {
	delete(g.Neighbors[from], to)
}

func (g *WDGraph[N, E]) HasEdge(from, to string) bool {
	_, ok := g.Neighbors[from][to]
	return ok
}

// Weight of the from -> to edge; ok is false if there is no such edge.
func (g *WDGraph[N, E]) Weight(from, to string) (weight E, ok bool) {
	weight, ok = g.Neighbors[from][to]
	return weight, ok
}

// Number of outgoing neighbors of node (out-degree); 0 if node does not exist.
func (g *WDGraph[N, E]) NeighborCount(node string) int {
	return len(g.Neighbors[node])
}

// Outgoing neighbors of node, in no particular order; nil if node has none or does not exist.
func (g *WDGraph[N, E]) GetNeighbors(node string) (neighbors []string) {
	for to := range g.Neighbors[node] {
		neighbors = append(neighbors, to)
	}
	return neighbors
}

func (g *WDGraph[N, E]) GetEdges() (edges [][2]string) {
	for from, tos := range g.Neighbors {
		for to := range tos {
			edges = append(edges, [2]string{from, to})
		}
	}
	return edges
}

func (g *WDGraph[N, E]) GetIncomingNodesOf(node string) (incomingNodes []string) {
	for from, tos := range g.Neighbors {
		if _, ok := tos[node]; ok {
			incomingNodes = append(incomingNodes, from)
		}
	}
	return incomingNodes
}
