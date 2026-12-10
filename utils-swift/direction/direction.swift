public enum Direction: Int, CaseIterable, Sendable {
	case up  // 0
	case upRight  // 1
	case right  // 2
	case rightDown  // 3
	case down  // 4
	case downLeft  // 5
	case left  // 6
	case leftUp  // 7

	// Returns the direction pointing the other way (180° turn).
	public func opposite() -> Direction {
		switch self {
		case .up: return .down
		case .upRight: return .downLeft
		case .right: return .left
		case .rightDown: return .leftUp
		case .down: return .up
		case .downLeft: return .upRight
		case .left: return .right
		case .leftUp: return .rightDown
		}
	}
}
