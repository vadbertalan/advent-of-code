import Testing
import Utils

@Suite struct DotTest {
	@Test func testUGraphToDOT() {
		let g = UGraph<Int>()
		g.addEdgeUpsert("b", "a")
		g.addEdgeUpsert("a", "c")
		g.addNode("lonely")

		#expect(
			g.toDOT() == """
				graph {
				\t"a";
				\t"a" -- "b";
				\t"a" -- "c";
				\t"b";
				\t"c";
				\t"lonely";
				}

				""")
	}

	@Test func testDGraphToDOTKeepsBothDirections() {
		let g = DGraph<Int>()
		g.addEdgeUpsert("a", "b")
		g.addEdgeUpsert("b", "a")

		#expect(
			g.toDOT() == """
				digraph {
				\t"a";
				\t"a" -> "b";
				\t"b";
				\t"b" -> "a";
				}

				""")
	}

	@Test func testDOTOptions() {
		let g = UGraph<Int>()
		g.addEdgeUpsert("a", "b")

		#expect(
			g.toDOT(.rankDir("LR"), .pos("a", 1, 2), .sameRank("a", "b"), .above("b", "a")) == """
				graph {
				\trankdir=LR;
				\tlayout=neato;
				\t{ rank=same; "a"; "b"; }
				\t"b" -- "a" [style=invis];
				\t"a" [pos="1,-2!"];
				\t"a" -- "b";
				\t"b";
				}

				""")
	}

	@Test func testDOTQuotesIDs() {
		let g = DGraph<Int>()
		g.addEdgeUpsert("a\"b", "c-d")

		#expect(
			g.toDOT() == """
				digraph {
				\t"a\\"b";
				\t"a\\"b" -> "c-d";
				\t"c-d";
				}

				""")
	}
}
