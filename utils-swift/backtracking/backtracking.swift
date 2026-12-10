// These functions enumerate arrangements of a list of values.
//
// Elements are distinguished by position, not value: duplicate values in the
// input produce duplicate results.

// permutations returns every ordering of all items (order matters).
// It returns n! lists, and a single empty list for empty input.
public func permutations<T>(_ items: [T]) -> [[T]] {
	return permutationWithCutCondition(items) { _ in false }
}

// combinations returns every selection of items where order does not matter,
// of every size from k to items.count. Each list keeps the relative order of the
// input. k <= 0 returns all 2^items.count lists, including the empty one;
// k > items.count returns none.
public func combinations<T>(_ items: [T], _ k: Int) -> [[T]] {
	return combinationsWithCutCondition(items, k) { _ in false }
}

// combinationsWithRepetition returns every selection of n items where each item
// may be picked any number of times and order does not matter. n may be smaller
// than, equal to or larger than items.count. For k items it returns C(k+n-1, n)
// lists. n == 0 gives a single empty list; empty items with n > 0 gives none.
// It crashes if n is negative.
public func combinationsWithRepetition<T>(_ items: [T], _ n: Int) -> [[T]] {
	precondition(n >= 0, "n cannot be negative")
	return boundedCombinationsWithRepetitionAndCutCondition(items, n, n) { _ in false }
}

// permutationsWithRepetition returns every way to fill n slots with items, where
// each item may be used any number of times and order matters. For k items it
// returns k^n lists. n == 0 gives a single empty list; empty items with n > 0
// gives none. It crashes if n is negative.
public func permutationsWithRepetition<T>(_ items: [T], _ n: Int) -> [[T]] {
	precondition(n >= 0, "n cannot be negative")
	return boundedPermutationsWithRepetitionAndCutCondition(items, n, n) { _ in false }
}

// permutationWithCutCondition is permutations with pruning. cut is called with
// the partial ordering each time an item is appended to it; returning true
// discards that partial ordering and everything that would extend it.
//
// cut is never called with an empty array, so empty input always gives a single
// empty list.
public func permutationWithCutCondition<T>(_ items: [T], _ cut: (_ partial: [T]) -> Bool) -> [[T]] {
	var result: [[T]] = []
	var current: [T] = []
	var used = [Bool](repeating: false, count: items.count)

	func backtrack() {
		if current.count == items.count {
			result.append(current)
			return
		}
		for i in items.indices where !used[i] {
			current.append(items[i])
			if !cut(current) {
				used[i] = true
				backtrack()
				used[i] = false
			}
			current.removeLast()
		}
	}
	backtrack()

	return result
}

// combinationsWithCutCondition is combinations with pruning. cut is called with
// the partial selection each time an item is appended to it; returning true
// discards that selection and everything that would extend it. k filters the
// results by minimum size, as in combinations.
//
// cut is never called with an empty array, so the empty selection is always
// included when k <= 0.
public func combinationsWithCutCondition<T>(_ items: [T], _ k: Int, _ cut: (_ partial: [T]) -> Bool) -> [[T]] {
	var result: [[T]] = []
	var current: [T] = []

	func backtrack(_ start: Int) {
		if current.count >= k {
			result.append(current)
		}
		for i in start..<items.count {
			current.append(items[i])
			if !cut(current) {
				backtrack(i + 1)
			}
			current.removeLast()
		}
	}
	backtrack(0)

	return result
}

// allCombinationsWithCutCondition is combinationsWithCutCondition without a
// minimum size: every selection that is not cut is returned, including the
// empty one.
public func allCombinationsWithCutCondition<T>(_ items: [T], _ cut: (_ partial: [T]) -> Bool) -> [[T]] {
	return combinationsWithCutCondition(items, 0, cut)
}

// boundedCombinationsWithCutCondition is combinationsWithCutCondition limited to
// selections of minSize to maxSize items, both inclusive. Selections longer than
// maxSize are never explored, so cut is not called for them. It returns no lists if
// maxSize is negative or smaller than minSize.
public func boundedCombinationsWithCutCondition<T>(
	_ items: [T], _ minSize: Int, _ maxSize: Int, _ cut: (_ partial: [T]) -> Bool
) -> [[T]] {
	if maxSize < 0 || maxSize < minSize {
		return []
	}
	return combinationsWithCutCondition(items, minSize) { partial in
		partial.count > maxSize || cut(partial)
	}
}

// boundedCombinationsWithRepetitionAndCutCondition is
// boundedCombinationsWithCutCondition where each item may be picked any number
// of times. Order still does not matter. maxSize is what ends the search, so
// maxSize may exceed items.count.
public func boundedCombinationsWithRepetitionAndCutCondition<T>(
	_ items: [T], _ minSize: Int, _ maxSize: Int, _ cut: (_ partial: [T]) -> Bool
) -> [[T]] {
	if maxSize < 0 || maxSize < minSize {
		return []
	}

	var result: [[T]] = []
	var current: [T] = []

	func backtrack(_ start: Int) {
		if current.count >= minSize {
			result.append(current)
		}
		if current.count == maxSize {
			return
		}
		for i in start..<items.count {
			current.append(items[i])
			if !cut(current) {
				backtrack(i)  // i, not i+1: the same item may be picked again
			}
			current.removeLast()
		}
	}
	backtrack(0)

	return result
}

// boundedPermutationsWithRepetitionAndCutCondition is
// boundedCombinationsWithRepetitionAndCutCondition where order matters, so
// [a b] and [b a] are both returned. For k items and no cuts it returns k^n
// lists for every size n from minSize to maxSize.
public func boundedPermutationsWithRepetitionAndCutCondition<T>(
	_ items: [T], _ minSize: Int, _ maxSize: Int, _ cut: (_ partial: [T]) -> Bool
) -> [[T]] {
	if maxSize < 0 || maxSize < minSize {
		return []
	}

	var result: [[T]] = []
	var current: [T] = []

	func backtrack() {
		if current.count >= minSize {
			result.append(current)
		}
		if current.count == maxSize {
			return
		}
		for item in items {
			current.append(item)
			if !cut(current) {
				backtrack()
			}
			current.removeLast()
		}
	}
	backtrack()

	return result
}
