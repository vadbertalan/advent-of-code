import Testing
import Utils

private func makeMatrix<T>(_ values: [[T]]) -> Matrix<T> {
	return Matrix(values: values, rowCount: values.count, columnCount: values.first?.count ?? 0)
}

private let ring = makeMatrix([[1, 1, 1], [1, 0, 1], [1, 1, 1]])
private let blocked = makeMatrix([[1, 0, 1], [0, 0, 0], [1, 1, 1]])
private let ones = makeMatrix([[1, 1, 1], [1, 1, 1], [1, 1, 1]])
private let slope = makeMatrix([[1, 2, 3], [2, 3, 4], [3, 4, 5]])
private let brokenSlope = makeMatrix([[1, 2, 3], [2, 3, 5], [3, 4, 6]])
private let digits = makeMatrix([[1, 2, 3], [4, 5, 6], [7, 8, 9]])

private let start = Coord(row: 0, col: 0)
private let middle = Coord(row: 1, col: 1)
private let end = Coord(row: 2, col: 2)

private func isOne(_: Coord, _: Coord, _: Int, nextValue: Int) -> Bool {
	return nextValue == 1
}

private func isOneUp(_: Coord, _: Coord, currentValue: Int, nextValue: Int) -> Bool {
	return nextValue - currentValue == 1
}

@Suite struct MatrixTest {
	@Test func testCountPathsBetween() {
		#expect(ring.countPathsBetween(start, end, isOne) == 2)
		#expect(blocked.countPathsBetween(start, end, isOne) == 0)
		#expect(ones.countPathsBetween(start, end, isOne) == 12)
		#expect(slope.countPathsBetween(start, end, isOneUp) == 6)
	}

	@Test func testIsPathBetween() {
		#expect(ring.isPathBetween(start, end, isOne))
		#expect(!blocked.isPathBetween(start, end, isOne))
		#expect(ones.isPathBetween(start, end, isOne))
		#expect(slope.isPathBetween(start, end, isOneUp))
		#expect(!brokenSlope.isPathBetween(start, end, isOneUp))
	}

	@Test func testGetAllCoordsWhich() {
		#expect(ones.getAllCoordsWhich { $0 == 1 }.count == 9)
		#expect(digits.getAllCoordsWhich { $0 == 0 } == [])
		#expect(digits.getAllCoordsWhich { $0 % 2 == 0 } == [Coord(row: 0, col: 1), Coord(row: 1, col: 0), Coord(row: 1, col: 2), Coord(row: 2, col: 1)])
		#expect(digits.getAllCoordsWhich { $0 == 5 } == [middle])
	}

	@Test func testParseStringMatrix() {
		#expect(parseStringMatrix([]) == Matrix())
		#expect(parseStringMatrix(["abc"]) == makeMatrix([["a", "b", "c"]]))
		#expect(parseStringMatrix(["abc", "def"]) == makeMatrix([["a", "b", "c"], ["d", "e", "f"]]))
		#expect(parseStringMatrix(["abc", "de", "fghi"]) == makeMatrix([["a", "b", "c"], ["d", "e"], ["f", "g", "h", "i"]]))
	}

	@Test func testParseDigitMatrix() {
		#expect(parseDigitMatrix([]) == Matrix())
		#expect(parseDigitMatrix(["123"]) == makeMatrix([[1, 2, 3]]))
		#expect(parseDigitMatrix(["123", "456", "789"]) == digits)
		#expect(parseDigitMatrix(["123", "45", "6789"]) == makeMatrix([[1, 2, 3], [4, 5], [6, 7, 8, 9]]))
	}

	@Test func testParseStringMatrixAndGetStartingPoint() {
		let isS: (String) -> Bool = { $0 == "S" }
		#expect(parseStringMatrixAndGetStartingPoint([], isS) == (Matrix(), nil))
		#expect(parseStringMatrixAndGetStartingPoint(["abcS"], isS) == (parseStringMatrix(["abcS"]), Coord(row: 0, col: 3)))
		#expect(parseStringMatrixAndGetStartingPoint(["abc", "def", "gSh"], isS).coord == Coord(row: 2, col: 1))
		#expect(parseStringMatrixAndGetStartingPoint(["abc", "deS", "fghi"], isS).coord == Coord(row: 1, col: 2))
		#expect(parseStringMatrixAndGetStartingPoint(["abc", "def", "ghi"], isS).coord == nil)
	}

	@Test func testGetFirstValidNeighbor() {
		#expect(digits.getFirstValidNeighbor(middle, { value, _, _ in value == 6 }, false) == Coord(row: 1, col: 2))
		#expect(digits.getFirstValidNeighbor(middle, { value, _, _ in value == 10 }, false) == nil)
		#expect(digits.getFirstValidNeighbor(middle, { value, _, _ in value == 9 }, true) == end)
		#expect(digits.getFirstValidNeighbor(start, { value, _, _ in value == 2 }, false) == Coord(row: 0, col: 1))
	}

	@Test func testGetValidNeighborCoords() {
		let clockwise = [Coord(row: 0, col: 1), Coord(row: 1, col: 2), Coord(row: 2, col: 1), Coord(row: 1, col: 0)]
		#expect(digits.getValidNeighborCoords(middle, { value, _, _ in value % 2 == 0 }, false) == clockwise)
		#expect(digits.getValidNeighborCoords(middle, { value, _, _ in value % 2 == 0 }, true) == clockwise)
		#expect(digits.getValidNeighborCoords(middle, { value, _, _ in value == 10 }, false) == [])
		#expect(digits.getValidNeighborCoords(start, { value, _, _ in value % 2 == 0 }, false) == [Coord(row: 0, col: 1), Coord(row: 1, col: 0)])
		#expect(digits.getValidNeighborCoords(start, { _, _, _ in true }, true) == [Coord(row: 0, col: 1), middle, Coord(row: 1, col: 0)])
		#expect(digits.getValidNeighborCoords(middle, { _, _, dir in dir == .leftUp }, true) == [start])
	}

	@Test func testCount() {
		#expect(ring.count(1) == 8)
		#expect(blocked.count(0) == 4)
		#expect(digits.count(10) == 0)
	}

	@Test func testForEach() {
		var seen: [[Int]] = []
		makeMatrix([[7, 8]]).forEach { i, j, value in seen.append([i, j, value]) }
		#expect(seen == [[0, 0, 7], [0, 1, 8]])
	}

	@Test func testSetAndAt() {
		var m = digits
		m.set(middle, 10)
		m.set(start, 11)
		#expect(m == makeMatrix([[11, 2, 3], [4, 10, 6], [7, 8, 9]]))
		#expect(m.at(middle) == 10 && m.at(end) == 9)
	}

	#if compiler(>=6.2)
		@Test func testSetAndAtOutOfBounds() async {
			await #expect(processExitsWith: .failure) { _ = parseDigitMatrix(["12", "34"]).at(Coord(row: 2, col: 2)) }
			await #expect(processExitsWith: .failure) { _ = parseDigitMatrix(["12", "34"]).at(Coord(row: -1, col: -1)) }
			await #expect(processExitsWith: .failure) {
				var m = parseDigitMatrix(["12", "34"])
				m.set(Coord(row: 2, col: 2), 10)
			}
		}
	#endif

	@Test func testIsValidCoord() {
		#expect(digits.isValidCoord(middle) && digits.isValidCoord(start))
		#expect(!digits.isValidCoord(Coord(row: 3, col: 3)) && !digits.isValidCoord(Coord(row: -1, col: -1)))
	}

	@Test func testClone() {
		var m = digits
		let clone = m.clone()
		m.values[0][0] = -1
		#expect(clone == digits && clone != m)
	}

	@Test func testToString() {
		#expect(digits.toString() == "123\n456\n789\n")
		#expect(digits.toString(width: 2) == " 1 2 3\n 4 5 6\n 7 8 9\n")
		#expect(digits.toString(width: 5) == "    1    2    3\n    4    5    6\n    7    8    9\n")
		#expect(makeMatrix([[1, 2], [3, 4], [5, 6]]).toString() == "12\n34\n56\n")
		#expect(Matrix<Int>().toString() == "")
		#expect(digits.toString(width: 2) { _, _, value in value % 2 == 0 ? "E" : "\(value)" } == " 1 E 3\n E 5 E\n 7 E 9\n")
	}
}
