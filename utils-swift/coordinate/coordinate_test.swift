import Testing
import Utils

@Suite struct CoordinateTest {
	@Test func testCoord() {
		let c = Coord(row: 1, col: 2)
		#expect(c.toString() == "(1,2)" && "\(c)" == "(1,2)")
		#expect(c.isEqual(Coord(row: 1, col: 2)) && !c.isEqual(Coord(row: 2, col: 1)))
		#expect(c.manhattanDist(Coord(row: -1, col: 5)) == 5)
	}

	@Test func testGetNewCoord() {
		let expected: [Direction: (Int, Int)] = [
			.up: (-1, 0), .upRight: (-1, 1), .right: (0, 1), .rightDown: (1, 1),
			.down: (1, 0), .downLeft: (1, -1), .left: (0, -1), .leftUp: (-1, -1),
		]
		for dir in Direction.allCases {
			let (row, col) = expected[dir]!
			#expect(Coord(row: 5, col: 5).getNewCoord(dir) == Coord(row: 5 + row, col: 5 + col))
			// There and back
			#expect(Coord(row: 5, col: 5).getNewCoord(dir).getNewCoord(dir.opposite()) == Coord(row: 5, col: 5))
		}
	}

	@Test(arguments: [
		("3-4", "-", Coord(row: 3, col: 4)),
		("10,20", ",", Coord(row: 10, col: 20)),
		("-5|15", "|", Coord(row: -5, col: 15)),
		("0:0", ":", Coord(row: 0, col: 0)),
	])
	func testParseCoordStr(input: String, separator: String, expected: Coord) {
		#expect(parseCoordStr(input, separator) == expected)
	}

	#if compiler(>=6.2)
		@Test func testParseCoordStrInvalidInput() async {
			await #expect(processExitsWith: .failure) { _ = parseCoordStr("invalid-input", "-") }
		}
	#endif

	@Test func testTurning() {
		let clockwise: [Direction] = [.up, .right, .down, .left]
		let clockwiseDiagonal: [Direction] = [.upRight, .rightDown, .downLeft, .leftUp]
		for dirs in [clockwise, clockwiseDiagonal] {
			for (i, dir) in dirs.enumerated() {
				let next = dirs[(i + 1) % 4]
				#expect(getClockwise90DegreeDirection(dir) == next)
				#expect(getCounterClockwise90DegreeDirection(next) == dir)
				#expect(getClockwise90DegreeNeighborOffset(getOffsetForDir(dir)) == getOffsetForDir(next))
				#expect(getCounterClockwise90DegreeNeighborOffset(getOffsetForDir(next)) == getOffsetForDir(dir))
			}
		}
	}

	@Test func testOffsets() {
		#expect(getOffsetsArray(true).map(\.dir) == Direction.allCases)
		#expect(getOffsetsArray(false).map(\.dir) == [.up, .right, .down, .left])
		#expect(getOnlyDiagonalOffsets().map(\.dir) == [.upRight, .rightDown, .downLeft, .leftUp])
		#expect(getPerpendicularOffsets(getOffsetForDir(.upRight)).map(\.dir) == [.leftUp, .rightDown])
		#expect(getPerpendicularOffsets(getOffsetForDir(.leftUp)).map(\.dir) == [.upRight, .downLeft])
	}

	@Test func testCoordMap() {
		var cm = CoordMap()
		cm.add(Coord(row: -1, col: 2))
		let copied = cm.copy()
		#expect(cm.containsCoord(Coord(row: -1, col: 2)) && cm.containsRowCol(-1, 2) && !cm.containsRowCol(2, -1))
		#expect(cm.getAllCoordValues() == [Coord(row: -1, col: 2)])
		cm.removeCoord(Coord(row: -1, col: 2))
		#expect(cm.count == 0 && copied.count == 1)
		cm.add(Coord(row: 3, col: 4))
		cm.clear()
		#expect(cm.count == 0)
	}

	@Test func testTravelMap() {
		let c = Coord(row: 1, col: 2)
		var tm = TravelMap()
		tm.add(c, .up)
		#expect(tm.containsCoordAndDir(c, .up) && tm.containsRowColDir(1, 2, .up) && !tm.containsCoordAndDir(c, .down))
		tm.removeCoordAndDir(c, .up)
		#expect(tm.count == 0)
		tm.add(c, .left)
		tm.clear()
		#expect(tm.count == 0)
	}

	@Test func testTravelDirCostMap() {
		let c = Coord(row: 1, col: 2)
		var tdcm = TravelDirCostMap()
		tdcm.add(c, .up, 10)
		#expect(tdcm.containsCoordDirCost(c, .up) && tdcm.containsRowColDirCost(1, 2, .up) && !tdcm.containsCoordDirCost(c, .down))
		#expect(tdcm.get(c, .up) == 10)
		#expect(tdcm.get(Coord(row: 3, col: 4), .right) == 0)
		tdcm.removeCoordDirCost(c, .up, 10)
		#expect(tdcm.count == 0)
		tdcm.add(c, .left, 1)
		tdcm.clear()
		#expect(tdcm.count == 0)
	}
}
