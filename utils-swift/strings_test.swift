import Testing
import Utils

@Suite struct StringsTest {
	@Test func testIndexing() {
		#expect("abc"[0] == "a")
		#expect("abc"[2] == "c")
	}

	@Test func testSlicing() {
		let s = "[1->2]"
		#expect(s[1..<(s.count - 1)] == "1->2")
		#expect(s[1...2] == "1-")
		#expect(s[4...] == "2]")
		#expect(s[s.count...] == "")
		#expect(s[..<2] == "[1")
		#expect(s[...2] == "[1-")
		#expect(s[2..<2] == "")
	}

	#if compiler(>=6.2)
		@Test func testOutOfRange() async {
			await #expect(processExitsWith: .failure) { _ = "abc"[3] }
			await #expect(processExitsWith: .failure) { _ = "abc"[-1] }
			await #expect(processExitsWith: .failure) { _ = "abc"[4...] }
		}
	#endif
}
