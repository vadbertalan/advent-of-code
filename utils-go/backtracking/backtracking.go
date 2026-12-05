// Package backtracking enumerates arrangements of a list of values.
//
// Elements are distinguished by position, not value: duplicate values in the
// input produce duplicate results.
package backtracking

import (
	"slices"
)

// Permutations returns every ordering of all items (order matters).
// It returns n! lists, and a single empty list for empty input.
// The input is not modified.
func Permutations[T any](items []T) [][]T {
	var result [][]T
	current := make([]T, 0, len(items))
	used := make([]bool, len(items))

	var backtrack func()
	backtrack = func() {
		if len(current) == len(items) {
			result = append(result, slices.Clone(current))
			return
		}
		for i, item := range items {
			if used[i] {
				continue
			}
			used[i] = true
			current = append(current, item)
			backtrack()
			current = current[:len(current)-1]
			used[i] = false
		}
	}
	backtrack()

	return result
}

// Combinations returns every selection of items where order does not matter,
// of every size from k to len(items). Each list keeps the relative order of the
// input. k <= 0 returns all 2^len(items) lists, including the empty one;
// k > len(items) returns none. The input is not modified.
func Combinations[T any](items []T, k int) [][]T {
	var result [][]T
	current := make([]T, 0, len(items))

	var backtrack func(start int)
	backtrack = func(start int) {
		if len(current) >= k {
			result = append(result, slices.Clone(current))
		}
		for i := start; i < len(items); i++ {
			current = append(current, items[i])
			backtrack(i + 1)
			current = current[:len(current)-1]
		}
	}
	backtrack(0)

	return result
}

// CombinationsWithRepetition returns every selection of n items where each item
// may be picked any number of times and order does not matter. n may be smaller
// than, equal to or larger than len(items). For k items it returns C(k+n-1, n)
// lists. n == 0 gives a single empty list; empty items with n > 0 gives none.
// It panics if n is negative. The input is not modified.
func CombinationsWithRepetition[T any](items []T, n int) [][]T {
	var result [][]T
	current := make([]T, 0, n)

	var backtrack func(start int)
	backtrack = func(start int) {
		if len(current) == n {
			result = append(result, slices.Clone(current))
			return
		}
		for i := start; i < len(items); i++ {
			current = append(current, items[i])
			backtrack(i) // i, not i+1: the same item may be picked again
			current = current[:len(current)-1]
		}
	}
	backtrack(0)

	return result
}

// PermutationsWithRepetition returns every way to fill n slots with items, where
// each item may be used any number of times and order matters. For k items it
// returns k^n lists. n == 0 gives a single empty list; empty items with n > 0
// gives none. It panics if n is negative. The input is not modified.
func PermutationsWithRepetition[T any](items []T, n int) [][]T {
	var result [][]T
	current := make([]T, 0, n)

	var backtrack func()
	backtrack = func() {
		if len(current) == n {
			result = append(result, slices.Clone(current))
			return
		}
		for _, item := range items {
			current = append(current, item)
			backtrack()
			current = current[:len(current)-1]
		}
	}
	backtrack()

	return result
}

// PermutationWithCutCondition is Permutations with pruning. cut is called with
// the partial ordering each time an item is appended to it; returning true
// discards that partial ordering and everything that would extend it.
//
// The slice passed to cut is reused between calls: cut must not modify it or
// keep a reference to it. cut is never called with an empty slice, so empty
// input always gives a single empty list. If everything is cut, it returns nil.
func PermutationWithCutCondition[T any](items []T, cut func(partial []T) bool) [][]T {
	var result [][]T
	current := make([]T, 0, len(items))
	used := make([]bool, len(items))

	var backtrack func()
	backtrack = func() {
		if len(current) == len(items) {
			result = append(result, slices.Clone(current))
			return
		}
		for i, item := range items {
			if used[i] {
				continue
			}
			current = append(current, item)
			if !cut(current) {
				used[i] = true
				backtrack()
				used[i] = false
			}
			current = current[:len(current)-1]
		}
	}
	backtrack()

	return result
}

// CombinationsWithCutCondition is Combinations with pruning. cut is called with
// the partial selection each time an item is appended to it; returning true
// discards that selection and everything that would extend it. k filters the
// results by minimum size, as in Combinations.
//
// The slice passed to cut is reused between calls: cut must not modify it or
// keep a reference to it. cut is never called with an empty slice, so the empty
// selection is always included when k <= 0.
func CombinationsWithCutCondition[T any](items []T, k int, cut func(partial []T) bool) [][]T {
	var result [][]T
	current := make([]T, 0, len(items))

	var backtrack func(start int)
	backtrack = func(start int) {
		if len(current) >= k {
			result = append(result, slices.Clone(current))
		}
		for i := start; i < len(items); i++ {
			current = append(current, items[i])
			if !cut(current) {
				backtrack(i + 1)
			}
			current = current[:len(current)-1]
		}
	}
	backtrack(0)

	return result
}

// AllCombinationsWithCutCondition is CombinationsWithCutCondition without a
// minimum size: every selection that is not cut is returned, including the
// empty one.
func AllCombinationsWithCutCondition[T any](items []T, cut func(partial []T) bool) [][]T {
	return CombinationsWithCutCondition(items, 0, cut)
}

// BoundedCombinationsWithCutCondition is CombinationsWithCutCondition limited to
// selections of minSize to maxSize items, both inclusive. Selections longer than
// maxSize are never explored, so cut is not called for them. It returns nil if
// maxSize is negative or smaller than minSize.
func BoundedCombinationsWithCutCondition[T any](items []T, minSize, maxSize int, cut func(partial []T) bool) [][]T {
	if maxSize < 0 || maxSize < minSize {
		return nil
	}
	return CombinationsWithCutCondition(items, minSize, func(partial []T) bool {
		return len(partial) > maxSize || cut(partial)
	})
}

// BoundedCombinationsWithRepetitionAndCutCondition is
// BoundedCombinationsWithCutCondition where each item may be picked any number
// of times. Order still does not matter. maxSize is what ends the search, so
// maxSize may exceed len(items).
func BoundedCombinationsWithRepetitionAndCutCondition[T any](items []T, minSize, maxSize int, cut func(partial []T) bool) [][]T {
	if maxSize < 0 || maxSize < minSize {
		return nil
	}

	var result [][]T
	var current []T

	var backtrack func(start int)
	backtrack = func(start int) {
		if len(current) >= minSize {
			// append to a non-nil slice so the empty selection is [] and not nil
			result = append(result, append([]T{}, current...))
		}
		if len(current) == maxSize {
			return
		}
		for i := start; i < len(items); i++ {
			current = append(current, items[i])
			if !cut(current) {
				backtrack(i) // i, not i+1: the same item may be picked again
			}
			current = current[:len(current)-1]
		}
	}
	backtrack(0)

	return result
}

// BoundedPermutationsWithRepetitionAndCutCondition is
// BoundedCombinationsWithRepetitionAndCutCondition where order matters, so
// [a b] and [b a] are both returned. For k items and no cuts it returns k^n
// lists for every size n from minSize to maxSize.
func BoundedPermutationsWithRepetitionAndCutCondition[T any](items []T, minSize, maxSize int, cut func(partial []T) bool) [][]T {
	if maxSize < 0 || maxSize < minSize {
		return nil
	}

	var result [][]T
	var current []T

	var backtrack func()
	backtrack = func() {
		if len(current) >= minSize {
			// append to a non-nil slice so the empty selection is [] and not nil
			result = append(result, append([]T{}, current...))
		}
		if len(current) == maxSize {
			return
		}
		for _, item := range items {
			current = append(current, item)
			if !cut(current) {
				backtrack()
			}
			current = current[:len(current)-1]
		}
	}
	backtrack()

	return result
}
