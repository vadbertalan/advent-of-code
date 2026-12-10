public struct Deque<T> {
	// Two stacks growing away from each other: left is stored reversed, so both ends are array ends
	private var left: [T] = []
	private var right: [T] = []

	public init() {}

	public func isEmpty() -> Bool {
		return left.isEmpty && right.isEmpty
	}

	public func size() -> Int {
		return left.count + right.count
	}

	public func peekLeft() -> T {
		guard let val = left.last ?? right.first else {
			fatalError("Deque is empty, cannot peek left")
		}
		return val
	}

	public func peekRight() -> T {
		guard let val = right.last ?? left.first else {
			fatalError("Deque is empty, cannot peek right")
		}
		return val
	}

	@discardableResult
	public mutating func popLeft() -> T {
		if left.isEmpty {
			// Move over the left half of the items
			let half = (right.count + 1) / 2
			left = right[..<half].reversed()
			right.removeFirst(half)
		}
		guard let val = left.popLast() else {
			fatalError("Deque is empty, cannot pop left")
		}
		return val
	}

	@discardableResult
	public mutating func popRight() -> T {
		if right.isEmpty {
			// Move over the right half of the items
			let half = (left.count + 1) / 2
			right = left[..<half].reversed()
			left.removeFirst(half)
		}
		guard let val = right.popLast() else {
			fatalError("Deque is empty, cannot pop right")
		}
		return val
	}

	public mutating func appendLeft(_ val: T) {
		left.append(val)
	}

	public mutating func appendRight(_ val: T) {
		right.append(val)
	}
}
