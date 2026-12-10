import Testing
import Utils

@Suite struct SetTest {
	@Test func testAddHasRemove() {
		var s = Set<Int>()
		#expect(s.size() == 0)
		s.add(1)
		s.add(1)
		s.add(2)
		#expect(s.has(1) && s.has(2) && !s.has(3))
		#expect(s.size() == 2)
		s.remove(1)
		s.remove(3)
		#expect(!s.has(1) && s.size() == 1)
		s.clear()
		#expect(s.size() == 0 && !s.has(2))
	}

	@Test func testFromArray() {
		#expect(Set(["a", "b", "c", "a"]).size() == 3)
	}

	@Test func testGetValues() {
		#expect(Set([3, 1, 2]).getValues().sorted() == [1, 2, 3])
		#expect(Set<Int>().getValues() == [])
	}

	@Test func testAddMulti() {
		var s = Set<Int>()
		s.addMulti(1, 2, 3, 1)
		#expect(s == [1, 2, 3])
	}

	@Test func testFilter() {
		let s = Set([1, 2, 3, 4, 5])
		#expect(s.filter { $0 % 2 == 0 } == Set([2, 4]))
		#expect(s.filter { _ in false }.size() == 0)
	}

	@Test func testUnionIntersectDifference() {
		let s1 = Set([1, 2, 3, 4])
		let s2 = Set([3, 4, 5, 6])
		#expect(s1.union(s2) == [1, 2, 3, 4, 5, 6])
		#expect(s1.intersect(s2) == [3, 4])
		#expect(s1.intersect([7, 8]) == [])
		#expect(s1.difference(s2) == [1, 2])
		#expect(s1.difference(s1) == [])
	}

	@Test func testCopy() {
		let s = Set([1, 2, 3])
		var copied = s.copy()
		copied.add(4)
		#expect(s == [1, 2, 3] && copied == [1, 2, 3, 4])
	}
}
