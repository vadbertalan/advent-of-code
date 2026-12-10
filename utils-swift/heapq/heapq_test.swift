import Testing
import Utils

@Suite struct HeapqTest {
	private func popAll<T>(_ pq: PQ<T>) -> [T] {
		var pq = pq
		var ret: [T] = []
		while !pq.isEmpty() {
			ret.append(pq.pop())
		}
		return ret
	}

	@Test func testPopsInOrder() {
		let items = (0..<500).map { _ in Int.random(in: 0..<100) }

		var pushed = PQ<Int> { a, b in a > b }
		for item in items {
			pushed.push(item)
		}
		#expect(pushed.len() == 500)
		#expect(popAll(pushed) == items.sorted(by: >))

		#expect(popAll(PQ(items) { a, b in a > b }) == items.sorted(by: >))
		#expect(popAll(PQ(items)) == items.sorted())
	}

	@Test func testRemove() {
		var pq = PQ([5, 3, 8, 1])
		let removed = pq.remove(2)
		#expect(popAll(pq) == [1, 3, 5, 8].filter { $0 != removed })
	}
}
