import Testing
import Utils

@Suite struct Coordinate3Test {
	@Test func testEuclideanDist3() {
		let origin = Coord3(x: 0, y: 0, z: 0)
		#expect(origin.euclideanDist3(origin) == 0)
		#expect(Coord3(x: 1, y: 0, z: 0).euclideanDist3(origin) == 1)
		#expect(Coord3(x: 0, y: 2, z: 0).euclideanDist3(origin) == 2)
		#expect(Coord3(x: 0, y: 0, z: 3).euclideanDist3(origin) == 3)
		#expect(abs(Coord3(x: 1, y: 2, z: 2).euclideanDist3(Coord3(x: 4, y: 6, z: 5)) - 34.0.squareRoot()) < 1e-9)
		#expect(abs(Coord3(x: -1, y: -2, z: -3).euclideanDist3(Coord3(x: 1, y: 2, z: 3)) - 56.0.squareRoot()) < 1e-9)
	}

	@Test func testIsEqual() {
		#expect(Coord3(x: 1, y: 2, z: 3).isEqual(Coord3(x: 1, y: 2, z: 3)))
		#expect(!Coord3(x: 1, y: 2, z: 3).isEqual(Coord3(x: 3, y: 2, z: 1)))
	}
}
