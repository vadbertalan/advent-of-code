// Package dijkstra finds shortest paths over any state space with
// non-negative edge costs. A state can be anything comparable: a coordinate,
// a (coordinate, direction) pair, a node name, ...
package dijkstra

import (
	"github.com/rameshputalapattu/heapq"
)

// Edge is a step from the current state to To, costing Cost (must be >= 0).
type Edge[S comparable] struct {
	To   S
	Cost int
}

type item[S comparable] struct {
	state S
	dist  int
}

// ShortestPath returns the lowest total cost from start to the first state
// for which isEnd returns true, or -1 if no such state is reachable.
// neighbors lists the edges leaving a state.
func ShortestPath[S comparable](start S, isEnd func(S) bool, neighbors func(S) []Edge[S]) int {
	pq := heapq.NewPQWithItems([]item[S]{}, func(a, b item[S]) bool {
		return a.dist < b.dist
	})
	pq.Push(item[S]{state: start, dist: 0})

	seen := map[S]bool{}

	for pq.Len() > 0 {
		current := pq.Pop()

		if isEnd(current.state) {
			return current.dist
		}

		if seen[current.state] {
			continue
		}
		seen[current.state] = true

		for _, edge := range neighbors(current.state) {
			if !seen[edge.To] {
				pq.Push(item[S]{state: edge.To, dist: current.dist + edge.Cost})
			}
		}
	}

	return -1
}
