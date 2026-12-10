public struct Matrix<T: Equatable>: Equatable {
	public var values: [[T]]
	public var rowCount: Int
	public var columnCount: Int

	public init(values: [[T]] = [], rowCount: Int = 0, columnCount: Int = 0) {
		self.values = values
		self.rowCount = rowCount
		self.columnCount = columnCount
	}

	public func clone() -> Matrix<T> {
		return self
	}

	// Returns the text of the matrix, one line per row, each value left-padded to width.
	public func toString(width: Int = 0, _ format: (Int, Int, T) -> String = { _, _, value in "\(value)" }) -> String {
		var ret = ""
		for i in 0..<rowCount {
			for j in 0..<columnCount {
				let str = format(i, j, values[i][j])
				ret += String(repeating: " ", count: max(0, width - str.count)) + str
			}
			ret += "\n"
		}
		return ret
	}

	public func printWithSmallSpacing() {
		Swift.print(toString(width: 2), terminator: "")
	}

	public func printWithSpacing() {
		Swift.print(toString(width: 5), terminator: "")
	}

	public func print() {
		Swift.print(toString(), terminator: "")
	}

	public func println() {
		print()
		Swift.print()
	}

	public func printlnWithSpacing() {
		printWithSpacing()
		Swift.print()
	}

	public func printlnWithSmallSpacing() {
		printWithSmallSpacing()
		Swift.print()
	}

	public func printlnWithOverride(_ test: (_ i: Int, _ j: Int, _ value: T) -> Bool, _ override: String) {
		Swift.print(toString(width: 2) { i, j, value in test(i, j, value) ? override : "\(value)" }, terminator: "")
	}

	public func isValidCoord(_ c: Coord) -> Bool {
		return c.row >= 0 && c.row < rowCount && c.col >= 0 && c.col < columnCount
	}

	public func at(_ c: Coord) -> T {
		if !isValidCoord(c) {
			fatalError("Invalid matrix coordinate: (\(c.row), \(c.col))")
		}

		return values[c.row][c.col]
	}

	public mutating func set(_ c: Coord, _ value: T) {
		if !isValidCoord(c) {
			fatalError("Invalid matrix coordinate: (\(c.row), \(c.col))")
		}

		values[c.row][c.col] = value
	}

	public func count(_ value: T) -> Int {
		var count = 0
		for i in 0..<rowCount {
			for j in 0..<columnCount where values[i][j] == value {
				count += 1
			}
		}
		return count
	}

	// Clockwise iteration of the provided coordinate's neighbors, starting from 12 o'clock.
	// Returns all neighboring coordinates that passes the test or an empty array if none
	// passed the test.
	public func getValidNeighborCoords(
		_ c: Coord, _ test: (_ value: T, _ neighborCoord: Coord, _ dir: Direction) -> Bool, _ diagonal: Bool
	) -> [Coord] {
		var coords: [Coord] = []
		for offset in getOffsetsArray(diagonal) {
			let newCoord = Coord(row: c.row + offset.rowOffset, col: c.col + offset.colOffset)
			if isValidCoord(newCoord) && test(values[newCoord.row][newCoord.col], newCoord, offset.dir) {
				coords.append(newCoord)
			}
		}
		return coords
	}

	// Clockwise iteration of the provided coordinate's neighbors, starting from 12 o'clock.
	// Returns the first neighboring coordinate that passes the test or `nil`
	// if there is no valid neighbor.
	public func getFirstValidNeighbor(
		_ c: Coord, _ test: (_ value: T, _ neighborCoord: Coord, _ dir: Direction) -> Bool, _ diagonal: Bool
	) -> Coord? {
		return getValidNeighborCoords(c, test, diagonal).first
	}

	public func forEach(_ test: (_ i: Int, _ j: Int, _ value: T) -> Void) {
		for i in 0..<rowCount {
			for j in 0..<columnCount {
				test(i, j, values[i][j])
			}
		}
	}

	public func getAllCoordsWhich(_ test: (_ value: T) -> Bool) -> [Coord] {
		var coords: [Coord] = []
		for i in 0..<rowCount {
			for j in 0..<columnCount where test(values[i][j]) {
				coords.append(Coord(row: i, col: j))
			}
		}
		return coords
	}

	public typealias StepTest = (_ currentCoord: Coord, _ nextCoord: Coord, _ currentValue: T, _ nextValue: T) -> Bool

	public func isPathBetween(_ currentCoord: Coord, _ endCoord: Coord, _ test: StepTest) -> Bool {
		var seenCoordMap = CoordMap()
		return isPathBetweenInternal(currentCoord, endCoord, &seenCoordMap, test)
	}

	private func isPathBetweenInternal(
		_ currentCoord: Coord, _ endCoord: Coord, _ seenCoordMap: inout CoordMap, _ test: StepTest
	) -> Bool {
		if currentCoord == endCoord {
			return true
		}

		seenCoordMap.add(currentCoord)

		for dirOffset in getOffsetsArray(false) {
			let nextCoord = currentCoord.getNewCoord(dirOffset.dir)

			if !isValidCoord(nextCoord) {
				continue
			}

			if !seenCoordMap.containsCoord(nextCoord) && test(currentCoord, nextCoord, at(currentCoord), at(nextCoord)) {
				if isPathBetweenInternal(nextCoord, endCoord, &seenCoordMap, test) {
					return true
				}
			}
		}

		return false
	}

	public func countPathsBetween(_ currentCoord: Coord, _ endCoord: Coord, _ test: StepTest) -> Int {
		return countPathsBetweenInternal(currentCoord, endCoord, CoordMap(), test)
	}

	private func countPathsBetweenInternal(
		_ currentCoord: Coord, _ endCoord: Coord, _ seenCoordMap: CoordMap, _ test: StepTest
	) -> Int {
		if currentCoord == endCoord {
			return 1
		}

		var seenCoordMap = seenCoordMap
		seenCoordMap.add(currentCoord)

		var count = 0
		for dirOffset in getOffsetsArray(false) {
			let nextCoord = currentCoord.getNewCoord(dirOffset.dir)

			if !isValidCoord(nextCoord) {
				continue
			}

			if !seenCoordMap.containsCoord(nextCoord) && test(currentCoord, nextCoord, at(currentCoord), at(nextCoord)) {
				count += countPathsBetweenInternal(nextCoord, endCoord, seenCoordMap, test)
			}
		}

		return count
	}
}

public func parseStringMatrix(_ lines: [String]) -> Matrix<String> {
	if lines.isEmpty {
		return Matrix()
	}
	return Matrix(values: lines.map(strToArray), rowCount: lines.count, columnCount: lines[0].count)
}

public func parseStringMatrixAndGetStartingPoint(
	_ lines: [String], _ test: (_ value: String) -> Bool
) -> (m: Matrix<String>, coord: Coord?) {
	let m = parseStringMatrix(lines)
	var coord: Coord?
	for (row, rowValues) in m.values.enumerated() {
		for (col, value) in rowValues.enumerated() where test(value) {
			coord = Coord(row: row, col: col)
		}
	}
	return (m, coord)
}

public func parseDigitMatrix(_ lines: [String]) -> Matrix<Int> {
	if lines.isEmpty {
		return Matrix()
	}
	return Matrix(
		values: lines.map { line in line.utf8.map { Int($0) - Int(UInt8(ascii: "0")) } },
		rowCount: lines.count,
		columnCount: lines[0].count
	)
}
