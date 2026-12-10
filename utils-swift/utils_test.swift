import Foundation
import Testing
import Utils

@Suite struct UtilsTest {
	private func withTempFile(_ content: String, _ body: (String) -> Void) {
		let path = NSTemporaryDirectory() + "aoc-utils-test-" + UUID().uuidString
		writeToFile(path, content)
		defer { try? FileManager.default.removeItem(atPath: path) }
		body(path)
	}

	@Test(arguments: [
		("", []),
		("\n", [""]),
		("a", ["a"]),
		("a\nb\n", ["a", "b"]),
		("a\n\nb", ["a", "", "b"]),
		("a\n\n", ["a", ""]),
		("a\r\nb\r\n", ["a", "b"]),
		("  a \n", ["  a "]),
	])
	func testReadLines(content: String, expected: [String]) {
		withTempFile(content) { #expect(readLines($0) == expected) }
	}

	@Test func testAppendLineToFile() {
		withTempFile("a\n") { path in
			appendLineToFile(path, "b")
			#expect(readLines(path) == ["a", "b"])
		}
	}

	@Test func testFileInSameDir() {
		#expect(FileManager.default.fileExists(atPath: fileInSameDir("utils_test.swift")))
	}

	@Test func testWithBigStack() {
		func depth(_ n: Int) -> Int {
			return n == 0 ? 0 : 1 + depth(n - 1)
		}
		#expect(withBigStack { depth(1_000_000) } == 1_000_000)
	}

	@Test func testSplitIn2() {
		#expect(splitIn2("ab->cd", "->") == ("ab", "cd"))
	}

	@Test func testParsing() {
		#expect(convertToInts(["1", "-2"]) == [1, -2])
		#expect(parseInts("1, 2,x", ",") == [1, 0, 0])
		#expect(getIndices("a.b.", ".") == [1, 3])
	}

	@Test func testSolveMasodfoku() {
		#expect(solveMasodfoku(1, -3, 2) == (2, 1))
	}

	@Test func testGcdAndLcm() {
		#expect(gcd(12, 18) == 6)
		#expect(lcm(4, 6) == 12)
		#expect(lcmArr([2, 3, 4]) == 12)
	}

	@Test func testArrayHelpers() {
		#expect(allTrue([true, true]) && !allTrue([true, false]))
		#expect(equalArr([1, 2], [1, 2]) && !equalArr([1, 2], [2, 1]))
		#expect(filter([1, 2, 3]) { $0 > 1 } == [2, 3])
		#expect(every([1, 2]) { $0 > 0 } && !every([1, 2]) { $0 > 1 })
		#expect(contains([1, 2], 2) && !contains([1, 2], 3))
		#expect(find([5, 6, 7]) { $0 > 5 } == (6, 1))
		#expect(find([5]) { $0 > 5 } == (nil, -1))
		#expect(removeOnIndexOrderPreserved([1, 2, 3], 0) == [2, 3])
		#expect(removeOnIndex([1, 2, 3], 0) == [3, 2])
		#expect(removeOnIndex([1, 2, 3], 2) == [1, 2])
		#expect(removeItemFromArray([1, 2, 1], 1) == [1, 2])
		#expect(removeItemFromArray([1, 2], 3) == [1, 2])
		#expect(sum([1, 2, 3]) == 6)
		#expect(groupBy([1, 2, 3]) { $0 % 2 } == [1: [1, 3], 0: [2]])
		#expect(keys(["a": 1]) == ["a"] && values(["a": 1]) == [1])
	}

	@Test func testSome() {
		#expect(some([1, 2, 3, 4, 5]) { $0 > 3 })
		#expect(!some([1, 2, 3, 4, 5]) { $0 > 5 })
		#expect(some([1, 2, 3, 4, 5]) { $0 == 3 })
		#expect(!some([Int]()) { $0 > 0 })
	}

	@Test func testMap() {
		#expect(map([1, 2, 3]) { $0 * 2 } == [2, 4, 6])
		#expect(map([Int]()) { $0 * 2 } == [])
		#expect(map([1, 2]) { "\($0)" } == ["1", "2"])
	}

	@Test func testClones() {
		var arr = [1, 2, 3]
		let arrClone = cloneArray(arr)
		arr[0] = 9
		#expect(arrClone == [1, 2, 3])

		var matrix = [[1, 2], [3, 4]]
		let matrixClone = cloneMatrix(matrix)
		matrix[0][0] = 9
		#expect(matrixClone == [[1, 2], [3, 4]])

		var m = ["a": 1]
		let mapClone = shallowCopyMap(m)
		m["a"] = 9
		#expect(mapClone == ["a": 1])
	}

	@Test(arguments: [(0, 1), (1, 1), (2, 2), (3, 6), (4, 24), (5, 120), (10, 3_628_800)])
	func testFactorial(input: Int, expected: Int) {
		#expect(factorial(input) == expected)
	}

	@Test func testFilterDuplicates() {
		#expect(filterDuplicates([1, 2, 2, 3, 4, 4, 5]) == [1, 2, 3, 4, 5])
		#expect(filterDuplicates([1, 1, 1, 1, 1]) == [1])
		#expect(filterDuplicates([Int]()) == [])
		#expect(filterDuplicates(["a", "b", "b", "c", "d", "d", "e"]) == ["a", "b", "c", "d", "e"])
	}

	@Test(arguments: [
		("2147483647", 2_147_483_647),
		("-2147483648", -2_147_483_648),
		("00123", 123),
		("-0", 0),
		("1", 1),
	])
	func testAtoiEdgeCases(input: String, expected: Int) {
		#expect(atoi(input) == expected)
	}

	#if compiler(>=6.2)
		@Test func testAtoiPanic() async {
			await #expect(processExitsWith: .failure) { _ = atoi("abc") }
			await #expect(processExitsWith: .failure) { _ = atoi("12a34") }
			await #expect(processExitsWith: .failure) { _ = atoi("1.5") }
			await #expect(processExitsWith: .failure) { _ = atoi("") }
			await #expect(processExitsWith: .failure) { _ = atoi("  ") }
			await #expect(processExitsWith: .failure) { _ = atoi("1 2 3") }
		}
	#endif

	@Test func testRemoveItemFromArrayAll() {
		#expect(removeItemFromArrayAll([1, 2, 3, 2, 4], 2) == [1, 3, 4])
		#expect(removeItemFromArrayAll([1, 1, 1], 1) == [])
		#expect(removeItemFromArrayAll([1, 2, 3], 4) == [1, 2, 3])
		#expect(removeItemFromArrayAll([], 1) == [])
		#expect(removeItemFromArrayAll(["a", "b", "a", "c"], "a") == ["b", "c"])
	}

	@Test(arguments: [
		("abc", ["a", "b", "c"]),
		("a", ["a"]),
		("", []),
		("a b", ["a", " ", "b"]),
		("1,2", ["1", ",", "2"]),
		("áé€", ["á", "é", "€"]),
	])
	func testStrToArray(input: String, expected: [String]) {
		#expect(strToArray(input) == expected)
	}

	@Test(arguments: [
		(0, [0]),
		(7, [7]),
		(10, [1, 0]),
		(123, [1, 2, 3]),
		(1002, [1, 0, 0, 2]),
		(9_876_543_210, [9, 8, 7, 6, 5, 4, 3, 2, 1, 0]),
	])
	func testGetDigits(input: Int, expected: [Int]) {
		#expect(getDigits(input) == expected)
	}

	@Test func testMapToString() {
		#expect(mapToString([10: "a", 2: "b"]) == "2: b\n10: a\n")
		#expect(mapToString(["b": 1, "a": 2]) == "a: 2\nb: 1\n")
		#expect(mapToString([2.5: 1, 10: 2]) == "2.5: 1\n10.0: 2\n")
		#expect(mapToString([Coord(row: 1, col: 2): true, Coord(row: 0, col: 5): false]) == "(0,5): false\n(1,2): true\n")
		#expect(mapToString([Int: Int]()) == "")
	}
}
