import Testing
import Utils

private func never(_: [Int]) -> Bool {
	return false
}

private func always(_: [Int]) -> Bool {
	return true
}

@Suite struct BacktrackingTest {
	@Test func testPermutations() {
		#expect(permutations([Int]()) == [[]])
		#expect(permutations([1]) == [[1]])
		#expect(permutations([1, 2, 3]) == [[1, 2, 3], [1, 3, 2], [2, 1, 3], [2, 3, 1], [3, 1, 2], [3, 2, 1]])
		#expect(permutations([7, 7]) == [[7, 7], [7, 7]])
	}

	@Test func testCombinations() {
		#expect(combinations([String](), 0) == [[]])
		#expect(combinations(["a"], 0) == [[], ["a"]])
		#expect(combinations(["a", "b", "c"], 0) == [[], ["a"], ["a", "b"], ["a", "b", "c"], ["a", "c"], ["b"], ["b", "c"], ["c"]])
		#expect(combinations(["x", "x"], 0) == [[], ["x"], ["x", "x"], ["x"]])
	}

	@Test func testCombinationsMinSize() {
		let input = [1, 2, 3]
		#expect(combinations(input, -1) == combinations(input, 0))
		#expect(combinations(input, 1) == [[1], [1, 2], [1, 2, 3], [1, 3], [2], [2, 3], [3]])
		#expect(combinations(input, 2) == [[1, 2], [1, 2, 3], [1, 3], [2, 3]])
		#expect(combinations(input, 3) == [[1, 2, 3]])
		#expect(combinations(input, 4) == [])
	}

	@Test func testResultCounts() {
		let input = [1, 2, 3, 4, 5, 6]
		#expect(permutations(input).count == 720)
		#expect(combinations(input, 0).count == 64)
	}

	@Test func testCombinationsWithRepetition() {
		#expect(combinationsWithRepetition(["a", "b"], 0) == [[]])
		#expect(combinationsWithRepetition([String](), 2) == [])
		#expect(combinationsWithRepetition(["a", "b", "c"], 1) == [["a"], ["b"], ["c"]])
		#expect(combinationsWithRepetition(["a", "b"], 2) == [["a", "a"], ["a", "b"], ["b", "b"]])
		#expect(combinationsWithRepetition(["a", "b"], 3) == [["a", "a", "a"], ["a", "a", "b"], ["a", "b", "b"], ["b", "b", "b"]])
		#expect(combinationsWithRepetition(["a"], 4) == [["a", "a", "a", "a"]])
	}

	@Test func testPermutationsWithRepetition() {
		#expect(permutationsWithRepetition(["+", "*"], 0) == [[]])
		#expect(permutationsWithRepetition([String](), 2) == [])
		#expect(permutationsWithRepetition(["a", "b", "c"], 1) == [["a"], ["b"], ["c"]])
		#expect(permutationsWithRepetition(["+", "*"], 2) == [["+", "+"], ["+", "*"], ["*", "+"], ["*", "*"]])
		#expect(permutationsWithRepetition(["0", "1"], 3).map { $0.joined() } == ["000", "001", "010", "011", "100", "101", "110", "111"])
	}

	#if compiler(>=6.2)
		@Test func testNegativeN() async {
			await #expect(processExitsWith: .failure) { _ = combinationsWithRepetition([1], -1) }
			await #expect(processExitsWith: .failure) { _ = permutationsWithRepetition([1], -1) }
		}
	#endif

	@Test func testPermutationWithCutCondition() {
		#expect(permutationWithCutCondition([1, 2, 3], never) == permutations([1, 2, 3]))
		#expect(permutationWithCutCondition([1, 2, 3], always) == [])
		#expect(permutationWithCutCondition([], always) == [[]])
		#expect(permutationWithCutCondition([1, 2, 3]) { $0[0] != 2 } == [[2, 1, 3], [2, 3, 1]])
		#expect(permutationWithCutCondition([1, 2]) { $0.count == 2 && $0[1] == 1 } == [[1, 2]])
	}

	@Test func testPermutationWithCutConditionPrunesSubtree() {
		var visited: [[Int]] = []
		_ = permutationWithCutCondition([1, 2, 3]) { partial in
			visited.append(partial)
			return partial[0] != 3
		}
		#expect(visited == [[1], [2], [3], [3, 1], [3, 1, 2], [3, 2], [3, 2, 1]])
	}

	@Test func testCombinationsWithCutCondition() {
		let input = [1, 2, 3]
		let sumAbove3: ([Int]) -> Bool = { sum($0) > 3 }
		#expect(combinationsWithCutCondition(input, 0, never) == combinations(input, 0))
		#expect(combinationsWithCutCondition(input, 0, always) == [[]])
		#expect(combinationsWithCutCondition(input, 1, always) == [])
		#expect(combinationsWithCutCondition(input, 0, sumAbove3) == [[], [1], [1, 2], [2], [3]])
		#expect(combinationsWithCutCondition(input, 2, sumAbove3) == [[1, 2]])
	}

	@Test func testCombinationsWithCutConditionPrunesSubtree() {
		var visited: [[Int]] = []
		_ = combinationsWithCutCondition([1, 2, 3], 0) { partial in
			visited.append(partial)
			return partial[0] == 1
		}
		#expect(visited == [[1], [2], [2, 3], [3]])
	}

	@Test func testAllCombinationsWithCutCondition() {
		#expect(allCombinationsWithCutCondition([1, 2, 3]) { $0.last == 2 } == [[], [1], [1, 3], [3]])
	}

	@Test(
		arguments: [
			(0, 0, [[]]),
			(0, 1, [[], [1], [3]]),
			(1, 2, [[1], [1, 3], [3]]),
			(2, 9, [[1, 3]]),
			(2, 1, []),
			(-2, -1, []),
		] as [(Int, Int, [[Int]])])
	func testBoundedCombinationsWithCutCondition(minSize: Int, maxSize: Int, expected: [[Int]]) {
		let result = boundedCombinationsWithCutCondition([1, 2, 3], minSize, maxSize) { partial in
			#expect(partial.count <= maxSize)
			return partial.last == 2
		}
		#expect(result == expected)
	}

	@Test func testBoundedCombinationsWithRepetitionAndCutCondition() {
		#expect(boundedCombinationsWithRepetitionAndCutCondition([1, 2], 0, 2, never) == [[], [1], [1, 1], [1, 2], [2], [2, 2]])
		#expect(boundedCombinationsWithRepetitionAndCutCondition([1, 2], 3, 3, never) == [[1, 1, 1], [1, 1, 2], [1, 2, 2], [2, 2, 2]])
		#expect(boundedCombinationsWithRepetitionAndCutCondition([2, 3], 1, 9) { sum($0) > 5 } == [[2], [2, 2], [2, 3], [3]])
		#expect(boundedCombinationsWithRepetitionAndCutCondition([], 0, 3, never) == [[]])
		#expect(boundedCombinationsWithRepetitionAndCutCondition([1], 2, 1, never) == [])
		#expect(boundedCombinationsWithRepetitionAndCutCondition([1], -2, -1, never) == [])
	}

	@Test func testBoundedPermutationsWithRepetitionAndCutCondition() {
		#expect(boundedPermutationsWithRepetitionAndCutCondition([1, 2], 0, 2, never) == [[], [1], [1, 1], [1, 2], [2], [2, 1], [2, 2]])
		#expect(boundedPermutationsWithRepetitionAndCutCondition([1, 2], 3, 3, never) == permutationsWithRepetition([1, 2], 3))
		#expect(boundedPermutationsWithRepetitionAndCutCondition([2, 3], 1, 9) { sum($0) > 5 } == [[2], [2, 2], [2, 3], [3], [3, 2]])
		#expect(boundedPermutationsWithRepetitionAndCutCondition([], 0, 3, never) == [[]])
		#expect(boundedPermutationsWithRepetitionAndCutCondition([1], 2, 1, never) == [])
		#expect(boundedPermutationsWithRepetitionAndCutCondition([1], -2, -1, never) == [])
	}
}
