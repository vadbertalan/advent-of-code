public struct Queue<T> {
	// Items before head are already popped
	private var items: [T] = []
	private var head = 0

	public init() {}

	public func isEmpty() -> Bool {
		return head == items.count
	}

	public func first() -> T {
		if isEmpty() {
			fatalError("Queue is empty")
		}
		return items[head]
	}

	public func firstSafe() -> T? {
		return isEmpty() ? nil : items[head]
	}

	public mutating func append(_ newItem: T) {
		items.append(newItem)
	}

	@discardableResult
	public mutating func pop() -> T {
		let ret = first()
		head += 1
		// Drop the popped items once they are the majority, so popping is O(1) on average
		if head >= 64 && head * 2 >= items.count {
			items.removeFirst(head)
			head = 0
		}
		return ret
	}

	@discardableResult
	public mutating func popSafe() -> T? {
		return isEmpty() ? nil : pop()
	}

	public func print() {
		for item in items[head...] {
			Swift.print(item, terminator: " ")
		}
		Swift.print()
	}
}
