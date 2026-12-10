// Calculate area of a polygon with Shoelace formulae https://en.wikipedia.org/wiki/Shoelace_formula
// See `Other formulas` section. Absolute value is needed because of the order of the vertices.
// Extra explanation: https://www.youtube.com/watch?v=bGWK76_e-LM&t=233s
public func calcAreaShoelace(_ vertexCoords: [Coord]) -> Double {
	let n = vertexCoords.count
	var area = 0.0
	for i in 0..<n {
		let next = vertexCoords[(i + 1) % n]
		let previous = vertexCoords[(i + n - 1) % n]
		area += Double(vertexCoords[i].row) * Double(next.col - previous.col)
	}
	return abs(area) / 2
}

// onSegment checks whether point p lies exactly on line segment (a,b).
private func onSegment(_ a: Coord, _ b: Coord, _ p: Coord) -> Bool {
	// Check if p is collinear with a->b using cross product
	let cross = (b.row - a.row) * (p.col - a.col) - (b.col - a.col) * (p.row - a.row)
	if cross != 0 {
		return false
	}

	// Check if p lies within bounding box of segment
	if p.row < min(a.row, b.row) || p.row > max(a.row, b.row) {
		return false
	}
	if p.col < min(a.col, b.col) || p.col > max(a.col, b.col) {
		return false
	}

	return true
}

// Ray Casting algorithm to determine if point is in polygon
// https://people.utm.my/shahabuddin/?p=6277#:~:text=The%20ray%20casting%20algorithm%20involves,point%20is%20outside%20the%20polygon.
public func pointInPolygon(_ poly: [Coord], _ p: Coord) -> Bool {
	let n = poly.count
	if n < 3 {
		return false
	}

	var inside = false

	for i in 0..<n {
		let a = poly[i]
		let b = poly[(i + 1) % n]

		// Check if point is exactly on the segment
		if onSegment(a, b, p) {
			return true
		}

		// Check if this edge crosses a horizontal ray to the right of p
		let intersects = (a.row > p.row) != (b.row > p.row)
		if intersects {
			let xIntersection = Double(a.col) + Double(p.row - a.row) * Double(b.col - a.col) / Double(b.row - a.row)

			if Double(p.col) < xIntersection {
				inside.toggle()
			}
		}
	}

	return inside
}
