public struct Stack<T> {
	private var items: [T] = []

	public init() {}

	public func isEmpty() -> Bool {
		return items.isEmpty
	}

	public func top() -> T {
		guard let last = items.last else {
			fatalError("Stack is empty")
		}
		return last
	}

	public func topSafe() -> T? {
		return items.last
	}

	public mutating func push(_ data: T) {
		items.append(data)
	}

	@discardableResult
	public mutating func pop() -> T {
		guard let last = items.popLast() else {
			fatalError("Stack is empty")
		}
		return last
	}

	@discardableResult
	public mutating func popSafe() -> T? {
		return items.popLast()
	}

	public func print() {
		for item in items {
			Swift.print(item, terminator: " ")
		}
		Swift.print()
	}
}
