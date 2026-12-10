import Testing
import Utils

@Suite struct CollectionsTest {
	@Test func testQueue() {
		var q = Queue<Int>()
		#expect(q.isEmpty() && q.firstSafe() == nil && q.popSafe() == nil)
		q.append(1)
		q.append(2)
		#expect(q.first() == 1 && q.firstSafe() == 1)
		#expect(q.pop() == 1 && q.popSafe() == 2 && q.isEmpty())
	}

	@Test func testQueueKeepsOrder() {
		var q = Queue<Int>()
		var popped: [Int] = []
		for i in 0..<1000 {
			q.append(i)
			if i % 3 != 0 {
				popped.append(q.pop())
			}
		}
		while !q.isEmpty() {
			popped.append(q.pop())
		}
		#expect(popped == Array(0..<1000))
	}

	@Test func testStack() {
		var s = Stack<Int>()
		#expect(s.isEmpty() && s.topSafe() == nil && s.popSafe() == nil)
		s.push(1)
		s.push(2)
		#expect(s.top() == 2 && s.topSafe() == 2)
		#expect(s.pop() == 2 && s.popSafe() == 1 && s.isEmpty())
	}

	// Does the same random operations on a deque and on an array, they have to match
	@Test func testDeque() {
		var d = Deque<Int>()
		var arr: [Int] = []
		var rng = SystemRandomNumberGenerator()
		for i in 0..<5000 {
			switch Int.random(in: 0..<4, using: &rng) {
			case 0:
				d.appendLeft(i)
				arr.insert(i, at: 0)
			case 1:
				d.appendRight(i)
				arr.append(i)
			case 2 where !arr.isEmpty:
				#expect(d.peekLeft() == arr.first)
				#expect(d.popLeft() == arr.removeFirst())
			case 3 where !arr.isEmpty:
				#expect(d.peekRight() == arr.last)
				#expect(d.popRight() == arr.removeLast())
			default:
				break
			}
			#expect(d.size() == arr.count && d.isEmpty() == arr.isEmpty)
		}
	}
}
