import Testing
import Utils

private func makeGraph(_ neighbors: [String: [String]]) -> Graph<Int> {
	let g = Graph<Int>()
	g.neighbors = neighbors
	return g
}

@Suite struct GraphTest {
	@Test func testGetAllPaths() {
		let g = makeGraph(["A": ["B", "C"], "B": ["D"], "C": ["D", "E"], "D": ["F"], "E": ["F"], "F": []])
		#expect(g.getAllPaths("A", "D") == [["A", "B", "D"], ["A", "C", "D"]])
		#expect(g.getAllPaths("A", "F") == [["A", "B", "D", "F"], ["A", "C", "D", "F"], ["A", "C", "E", "F"]])
		#expect(g.getAllPaths("A", "A") == [["A"]])
		#expect(g.getAllPaths("F", "A") == [])
		#expect(g.getAllPaths("A", "B") == [["A", "B"]])
		// cycle
		#expect(makeGraph(["X": ["Y"], "Y": ["X", "Z"], "Z": []]).getAllPaths("X", "Z") == [["X", "Y", "Z"]])
		#expect(makeGraph([:]).getAllPaths("A", "B") == [])
	}

	@Test func testCountComponents() {
		let one = makeGraph(["a": ["b"], "b": ["a", "c"], "c": ["b"]]).countComponents("a")
		#expect(one.count == 1 && one.components.map { $0.sorted() } == [["a", "b", "c"]])

		let three = makeGraph(["a": ["b"], "b": ["a"], "c": ["d"], "d": ["c"], "e": []]).countComponents("a")
		#expect(three.count == 3 && three.components[0] == ["a", "b"])
		#expect(Set(three.components.map { Set($0) }) == [["a", "b"], ["c", "d"], ["e"]])

		#expect(makeGraph(["a": []]).countComponents("a") == (1, [["a"]]))
	}

	@Test func testTraverseBFS() {
		let g = UGraph<Int>()
		g.addEdgeUpsert("a", "b")
		g.addEdgeUpsert("a", "c")
		g.addEdgeUpsert("b", "c")  // c can be reached through b too, but that is the longer way
		g.addEdgeUpsert("c", "d")

		let (path, edges, depthMap) = g.traverseBFS("a")
		#expect(path == ["a", "b", "c", "d"])
		#expect(edges == ["a-b", "a-c", "c-d"])
		#expect(depthMap == ["a": 0, "b": 1, "c": 1, "d": 2])
	}

	@Test func testAddNodeIsIdempotent() {
		let g = DGraph<Int>()
		g.addNode("a", 1)
		g.addNode("b", nil)
		g.addEdge("a", "b")
		g.addNode("a", 2)
		#expect(g.values == ["a": 1] && g.neighbors == ["a": ["b"], "b": []])
		#expect(g.getNodes().sorted() == ["a", "b"])
	}

	@Test func testDGraph() {
		let g = DGraph<Int>()
		g.addEdgeUpsert("a", "c")
		g.addEdgeUpsert("b", "c")
		#expect(g.neighbors == ["a": ["c"], "b": ["c"], "c": []])
		#expect(g.getIncomingNodesOf("c").sorted() == ["a", "b"])
		#expect(g.getEdges().map { "\($0)\($1)" }.sorted() == ["ac", "bc"])
		g.removeEdge("a-c")
		#expect(g.neighbors == ["a": [], "b": ["c"], "c": []])
	}

	@Test func testUGraph() {
		let g = UGraph<Int>()
		g.addEdgeUpsert("a", "b")
		#expect(g.neighbors == ["a": ["b"], "b": ["a"]])
		#expect(g.hasEdge("a", "b") && g.hasEdge("b", "a") && !g.hasEdge("a", "x"))
		#expect(g.getIncomingNodesOf("a") == ["b"])
		#expect(g.getEdges().count == 1)
		g.removeEdge(getEdgeKey("b", "a"))
		#expect(g.neighbors == ["a": [], "b": []])
	}

	#if compiler(>=6.2)
		@Test func testAddEdgeOfMissingNode() async {
			await #expect(processExitsWith: .failure) { DGraph<Int>().addEdge("a", "b") }
			await #expect(processExitsWith: .failure) { UGraph<Int>().addEdge("a", "b") }
		}
	#endif

	@Test func testTree() {
		let root = Node(1)
		let child = root.addChild(2)
		child.addChild(3)
		child.addChild(4)
		root.addChild(5)
		#expect(Tree(root).findAllPaths() == [[1, 2, 3], [1, 2, 4], [1, 5]])
		#expect(child.parent === root)
		#expect(Tree<Int>().findAllPaths() == [])
	}

	@Test func testSetValue() {
		let g = DGraph<Int>()
		g.addNode("A")
		g.setValue("A", 3)
		g.setValue("A", 4)  // overwrites
		#expect(g.values["A"] == 4)
	}
}
