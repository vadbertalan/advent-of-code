// Priority queue, same as github.com/rameshputalapattu/heapq in Go. The item for which less is
// true against all the others is popped first.
//
//	var pq = PQ<Edge> { a, b in a.cost < b.cost }
//	var pq = PQ(edges) { a, b in a.cost < b.cost }
//	var pq = PQ([5, 3, 8])
public struct PQ<T> {
	private var queue: [T]
	private let less: (T, T) -> Bool

	public init(_ less: @escaping (T, T) -> Bool) {
		self.init([], less)
	}

	public init(_ items: [T], _ less: @escaping (T, T) -> Bool) {
		self.queue = items
		self.less = less
		for i in stride(from: items.count / 2 - 1, through: 0, by: -1) {
			down(i, items.count)
		}
	}

	public func len() -> Int {
		return queue.count
	}

	public func isEmpty() -> Bool {
		return queue.isEmpty
	}

	public func printAll() {
		print(queue)
	}

	public mutating func push(_ item: T) {
		queue.append(item)
		up(queue.count - 1)
	}

	@discardableResult
	public mutating func pop() -> T {
		return remove(0)
	}

	// Removes and returns the element at index i from the heap.
	@discardableResult
	public mutating func remove(_ i: Int) -> T {
		let n = queue.count - 1
		if n < 0 {
			fatalError("PQ is empty")
		}
		if n != i {
			queue.swapAt(i, n)
			if !down(i, n) {
				up(i)
			}
		}
		return queue.removeLast()
	}

	public mutating func fix(_ i: Int) {
		if !down(i, queue.count) {
			up(i)
		}
	}

	private mutating func up(_ from: Int) {
		var j = from
		while j > 0 {
			let i = (j - 1) / 2  // parent
			if !less(queue[j], queue[i]) {
				break
			}
			queue.swapAt(i, j)
			j = i
		}
	}

	@discardableResult
	private mutating func down(_ from: Int, _ n: Int) -> Bool {
		var i = from
		while true {
			let left = 2 * i + 1
			if left >= n {
				break
			}
			var j = left
			let right = left + 1
			if right < n && less(queue[right], queue[left]) {
				j = right
			}
			if !less(queue[j], queue[i]) {
				break
			}
			queue.swapAt(i, j)
			i = j
		}
		return i > from
	}
}

extension PQ where T: Comparable {
	public init() {
		self.init([], <)
	}

	public init(_ items: [T]) {
		self.init(items, <)
	}
}
