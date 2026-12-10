import Testing
import Utils

@Suite struct FormulaeTest {
	private static let square = [Coord(row: 0, col: 0), Coord(row: 0, col: 10), Coord(row: 10, col: 10), Coord(row: 10, col: 0)]
	private static let triangle = [Coord(row: 0, col: 0), Coord(row: 10, col: 5), Coord(row: 0, col: 10)]

	@Test func testCalcAreaShoelace() {
		#expect(calcAreaShoelace(Self.square) == 100)
		#expect(calcAreaShoelace(Self.square.reversed()) == 100)
		#expect(calcAreaShoelace(Self.triangle) == 50)
	}

	@Test func testPointInPolygonSquare() {
		#expect(pointInPolygon(Self.square, Coord(row: 5, col: 5)))
		#expect(!pointInPolygon(Self.square, Coord(row: 15, col: 15)))
		// on the edges
		#expect(pointInPolygon(Self.square, Coord(row: 5, col: 0)))
		#expect(pointInPolygon(Self.square, Coord(row: 10, col: 5)))
		#expect(pointInPolygon(Self.square, Coord(row: 5, col: 10)))
		#expect(pointInPolygon(Self.square, Coord(row: 0, col: 5)))
		for vertex in Self.square {
			#expect(pointInPolygon(Self.square, vertex))
		}
	}

	@Test func testPointInPolygonTriangle() {
		#expect(pointInPolygon(Self.triangle, Coord(row: 3, col: 5)))
		#expect(pointInPolygon(Self.triangle, Coord(row: 0, col: 0)))
		#expect(pointInPolygon(Self.triangle, Coord(row: 10, col: 5)))
	}

	@Test func testPointInPolygonLessThan3Vertices() {
		#expect(!pointInPolygon([Coord(row: 0, col: 0), Coord(row: 1, col: 1)], Coord(row: 0, col: 0)))
	}
}
