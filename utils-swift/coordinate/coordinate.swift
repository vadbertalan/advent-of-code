public struct Coord: Hashable, CustomStringConvertible, Sendable {
	public var row, col: Int

	public init(row: Int, col: Int) {
		self.row = row
		self.col = col
	}

	public func toString() -> String {
		return "(\(row),\(col))"
	}

	public var description: String {
		return toString()
	}

	public func isEqual(_ c2: Coord) -> Bool {
		return self == c2
	}

	public func getNewCoord(_ dir: Direction) -> Coord {
		let offset = getOffsetForDir(dir)
		return Coord(row: row + offset.rowOffset, col: col + offset.colOffset)
	}

	public func manhattanDist(_ c2: Coord) -> Int {
		return abs(row - c2.row) + abs(col - c2.col)
	}
}

//   ____                    _ __  __
//  / ___|___   ___  _ __ __| |  \/  | __ _ _ __
// | |   / _ \ / _ \| '__/ _` | |\/| |/ _` | '_ \
// | |__| (_) | (_) | | | (_| | |  | | (_| | |_) |
//  \____\___/ \___/|_|  \__,_|_|  |_|\__,_| .__/
//                                         |_|

public struct CoordMap {
	private var coords: Set<Coord> = []

	public init() {}

	public var count: Int {
		return coords.count
	}

	public func containsRowCol(_ row: Int, _ col: Int) -> Bool {
		return coords.contains(Coord(row: row, col: col))
	}

	public func containsCoord(_ c: Coord) -> Bool {
		return coords.contains(c)
	}

	public mutating func add(_ c: Coord) {
		coords.insert(c)
	}

	public mutating func removeCoord(_ c: Coord) {
		coords.remove(c)
	}

	public func getAllCoordValues() -> [Coord] {
		return Array(coords)
	}

	public mutating func clear() {
		coords = []
	}

	public func copy() -> CoordMap {
		return self
	}
}

//   _______                  _ __  __
//  |__   __|                | |  \/  |
//     | |_ __ __ ___   _____| | \  / | __ _ _ __
//     | | '__/ _` \ \ / / _ \ | |\/| |/ _` | '_ \
//     | | | | (_| |\ V /  __/ | |  | | (_| | |_) |
//     |_|_|  \__,_| \_/ \___|_|_|  |_|\__,_| .__/
//                                          | |
//                                          |_|

private struct CoordDir: Hashable {
	let coord: Coord
	let dir: Direction
}

public struct TravelMap {
	private var visited: Set<CoordDir> = []

	public init() {}

	public var count: Int {
		return visited.count
	}

	public func containsRowColDir(_ row: Int, _ col: Int, _ dir: Direction) -> Bool {
		return containsCoordAndDir(Coord(row: row, col: col), dir)
	}

	public func containsCoordAndDir(_ c: Coord, _ dir: Direction) -> Bool {
		return visited.contains(CoordDir(coord: c, dir: dir))
	}

	public mutating func add(_ c: Coord, _ d: Direction) {
		visited.insert(CoordDir(coord: c, dir: d))
	}

	public mutating func removeCoordAndDir(_ c: Coord, _ d: Direction) {
		visited.remove(CoordDir(coord: c, dir: d))
	}

	public mutating func clear() {
		visited = []
	}
}

//   _______                  _ _____  _       _____          _   __  __
//  |__   __|                | |  __ \(_)     / ____|        | | |  \/  |
//     | |_ __ __ ___   _____| | |  | |_ _ __| |     ___  ___| |_| \  / | __ _ _ __
//     | | '__/ _` \ \ / / _ \ | |  | | | '__| |    / _ \/ __| __| |\/| |/ _` | '_ \
//     | | | | (_| |\ V /  __/ | |__| | | |  | |___| (_) \__ \ |_| |  | | (_| | |_) |
//     |_|_|  \__,_| \_/ \___|_|_____/|_|_|   \_____\___/|___/\__|_|  |_|\__,_| .__/
//                                                                            | |
//                                                                            |_|

public struct TravelDirCostMap {
	private var costs: [CoordDir: Int] = [:]

	public init() {}

	public var count: Int {
		return costs.count
	}

	public func containsRowColDirCost(_ row: Int, _ col: Int, _ dir: Direction) -> Bool {
		return containsCoordDirCost(Coord(row: row, col: col), dir)
	}

	public func containsCoordDirCost(_ c: Coord, _ dir: Direction) -> Bool {
		return costs[CoordDir(coord: c, dir: dir)] != nil
	}

	public mutating func add(_ c: Coord, _ d: Direction, _ cost: Int) {
		costs[CoordDir(coord: c, dir: d)] = cost
	}

	public mutating func removeCoordDirCost(_ c: Coord, _ d: Direction, _ cost: Int) {
		costs[CoordDir(coord: c, dir: d)] = nil
	}

	// Returns 0 if there is no cost for the coordinate and direction.
	public func get(_ c: Coord, _ d: Direction) -> Int {
		return costs[CoordDir(coord: c, dir: d)] ?? 0
	}

	public mutating func clear() {
		costs = [:]
	}
}

//  ____  _       ___   __  __          _
// |  _ \(_)_ __ / _ \ / _|/ _|___  ___| |_
// | | | | | '__| | | | |_| |_/ __|/ _ \ __|
// | |_| | | |  | |_| |  _|  _\__ \  __/ |_
// |____/|_|_|   \___/|_| |_| |___/\___|\__|

public struct DirOffset: Hashable, Sendable {
	public let dir: Direction
	public let rowOffset: Int
	public let colOffset: Int
}

private let upOffset = DirOffset(dir: .up, rowOffset: -1, colOffset: 0)
private let upRightOffset = DirOffset(dir: .upRight, rowOffset: -1, colOffset: 1)
private let rightOffset = DirOffset(dir: .right, rowOffset: 0, colOffset: 1)
private let rightDownOffset = DirOffset(dir: .rightDown, rowOffset: 1, colOffset: 1)
private let downOffset = DirOffset(dir: .down, rowOffset: 1, colOffset: 0)
private let downLeftOffset = DirOffset(dir: .downLeft, rowOffset: 1, colOffset: -1)
private let leftOffset = DirOffset(dir: .left, rowOffset: 0, colOffset: -1)
private let leftUpOffset = DirOffset(dir: .leftUp, rowOffset: -1, colOffset: -1)

private let allOffsets = [
	upOffset, upRightOffset, rightOffset, rightDownOffset, downOffset, downLeftOffset, leftOffset, leftUpOffset,
]
private let straightOffsets = [upOffset, rightOffset, downOffset, leftOffset]
private let diagonalOffsets = [upRightOffset, rightDownOffset, downLeftOffset, leftUpOffset]

public func getOffsetForDir(_ dir: Direction) -> DirOffset {
	switch dir {
	case .up: return upOffset
	case .upRight: return upRightOffset
	case .right: return rightOffset
	case .rightDown: return rightDownOffset
	case .down: return downOffset
	case .downLeft: return downLeftOffset
	case .left: return leftOffset
	case .leftUp: return leftUpOffset
	}
}

public func getOffsetsArray(_ diagonal: Bool) -> [DirOffset] {
	return diagonal ? allOffsets : straightOffsets
}

public func getOnlyDiagonalOffsets() -> [DirOffset] {
	return diagonalOffsets
}

public func getPerpendicularOffsets(_ dirOffset: DirOffset) -> [DirOffset] {
	if !diagonalOffsets.contains(dirOffset) {
		fatalError("Invalid direction, input must be diagonal direction \(dirOffset)")
	}

	if dirOffset.dir == .upRight || dirOffset.dir == .downLeft {
		return [leftUpOffset, rightDownOffset]
	}
	return [upRightOffset, downLeftOffset]
}

public func getCounterClockwise90DegreeNeighborOffset(_ dirOffset: DirOffset) -> DirOffset {
	return getOffsetForDir(getCounterClockwise90DegreeDirection(dirOffset.dir))
}

public func getClockwise90DegreeNeighborOffset(_ dirOffset: DirOffset) -> DirOffset {
	return getOffsetForDir(getClockwise90DegreeDirection(dirOffset.dir))
}

public func getClockwise90DegreeDirection(_ dir: Direction) -> Direction {
	return Direction(rawValue: (dir.rawValue + 2) % 8)!
}

public func getCounterClockwise90DegreeDirection(_ dir: Direction) -> Direction {
	return Direction(rawValue: (dir.rawValue + 6) % 8)!
}

public func parseCoordStr(_ str: String, _ separator: String) -> Coord {
	let (i, j) = splitIn2(str, separator)
	guard let row = Int(i), let col = Int(j) else {
		fatalError("Invalid input \(str)")
	}
	return Coord(row: row, col: col)
}
