public struct Coord3: Hashable, Sendable {
	public var x, y, z: Int

	public init(x: Int, y: Int, z: Int) {
		self.x = x
		self.y = y
		self.z = z
	}

	public func isEqual(_ c2: Coord3) -> Bool {
		return self == c2
	}

	public func euclideanDist3(_ c2: Coord3) -> Double {
		let (dx, dy, dz) = (x - c2.x, y - c2.y, z - c2.z)
		return Double(dx * dx + dy * dy + dz * dz).squareRoot()
	}
}
