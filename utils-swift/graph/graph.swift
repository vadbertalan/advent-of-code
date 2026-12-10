public typealias EdgeKey = String

public class Graph<T> {
	public var neighbors: [String: [String]] = [:]
	public var values: [String: T] = [:]

	public init() {}

	public func println() {
		print(neighbors)
		print(values)
	}

	// Idempotent: does not insert same node twice
	public func addNode(_ node: String, _ value: T? = nil) {
		if neighbors[node] == nil {
			neighbors[node] = []
			if let value {
				values[node] = value
			}
		}
	}

	// Sets (or overwrites) the value of an existing node; fails if the node is missing.
	public func setValue(_ node: String, _ value: T) {
		checkNodeExists(node)
		values[node] = value
	}

	public func getNodes() -> [String] {
		return Array(neighbors.keys)
	}

	// Each edge appears once, even when stored in both directions.
	public func getEdges() -> [(String, String)] {
		var seen: Set<[String]> = []
		var edges: [(String, String)] = []
		for (node, neighborNodes) in neighbors {
			for neighborNode in neighborNodes where seen.insert([node, neighborNode].sorted()).inserted {
				edges.append((node, neighborNode))
			}
		}
		return edges
	}

	public func countComponents(_ startNode: String) -> (count: Int, components: [[String]]) {
		var startNode = startNode
		var visited: Set<String> = []
		var components: [[String]] = []

		var q = Queue<String>()

		while visited.count < neighbors.count {
			q.append(startNode)
			var currentComponent: [String] = []

			// Traverse current component of startNode
			while !q.isEmpty() {
				let node = q.pop()

				// Nodes can be inserted into the q many times, so
				// checking their visited status has to be done twice
				if !visited.insert(node).inserted {
					continue
				}

				currentComponent.append(node)

				for n in neighbors[node] ?? [] where !visited.contains(n) {
					q.append(n)
				}
			}

			components.append(currentComponent)

			// Get new start node
			if let newStartNode = neighbors.keys.first(where: { !visited.contains($0) }) {
				startNode = newStartNode
			}
		}

		return (components.count, components)
	}

	public func traverseBFS(_ startNode: String) -> (path: [String], edges: [EdgeKey], depthMap: [String: Int]) {
		var path: [String] = []
		var edges: [EdgeKey] = []
		var depthMap: [String: Int] = [:]

		var q = Queue<(to: String, from: String?, depth: Int)>()
		q.append((startNode, nil, 0))

		while !q.isEmpty() {
			let (toNode, fromNode, depth) = q.pop()

			// Nodes can be inserted into the q many times, so
			// checking their visited status has to be done twice
			if depthMap[toNode] != nil {
				continue
			}
			depthMap[toNode] = depth

			if let fromNode {
				edges.append(getEdgeKey(toNode, fromNode))
			}
			path.append(toNode)

			for newNode in neighbors[toNode] ?? [] where depthMap[newNode] == nil {
				q.append((newNode, toNode, depth + 1))
			}
		}
		return (path, edges, depthMap)
	}

	private func getAllPaths(_ from: String, _ to: String, _ seen: Set<String>) -> [[String]] {
		if from == to {
			return [[to]]
		}

		if seen.contains(from) {
			return []
		}

		// Sets are copied on write, so this does not modify the 'seen' set of other branches.
		var currentPathSeen = seen
		currentPathSeen.insert(from)

		var paths: [[String]] = []
		for nb in neighbors[from] ?? [] {
			for path in getAllPaths(nb, to, currentPathSeen) {
				paths.append([from] + path)
			}
		}
		return paths
	}

	public func getAllPaths(_ from: String, _ to: String) -> [[String]] {
		return getAllPaths(from, to, [])
	}

	fileprivate func checkNodeExists(_ node: String) {
		if neighbors[node] == nil {
			fatalError("Node \(node) does not exist in graph")
		}
	}

	// See dot.swift
	public func toDOT(_ opts: DOTOption...) -> String {
		return writeDOT(neighbors, directed: true, opts)
	}
}

// Directed graph
public final class DGraph<T>: Graph<T> {
	public func addEdge(_ node1: String, _ node2: String) {
		checkNodeExists(node1)
		checkNodeExists(node2)

		neighbors[node1]!.append(node2)
	}

	// Like addEdge, but does not fail if no node1 or node2 is found, inserts them instead.
	public func addEdgeUpsert(_ node1: String, _ node2: String) {
		addNode(node1)
		addNode(node2)

		addEdge(node1, node2)
	}

	public func removeEdge(_ edgeKey: EdgeKey) {
		let (node1, node2) = parseEdgeKey(edgeKey)
		neighbors[node1] = removeItemFromArray(neighbors[node1] ?? [], node2)
	}

	public func getIncomingNodesOf(_ node: String) -> [String] {
		return neighbors.filter { $0.value.contains(node) }.map { $0.key }
	}
}

// Undirected graph
public final class UGraph<T>: Graph<T> {
	public func addEdge(_ node1: String, _ node2: String) {
		checkNodeExists(node1)
		checkNodeExists(node2)

		neighbors[node1]!.append(node2)
		neighbors[node2]!.append(node1)
	}

	// Like addEdge, but does not fail if no node1 or node2 is found, inserts them instead.
	public func addEdgeUpsert(_ node1: String, _ node2: String) {
		addNode(node1)
		addNode(node2)

		addEdge(node1, node2)
	}

	public func hasEdge(_ node1: String, _ node2: String) -> Bool {
		return neighbors[node1]?.contains(node2) ?? false
	}

	public func removeEdge(_ edgeKey: EdgeKey) {
		let (node1, node2) = parseEdgeKey(edgeKey)
		neighbors[node1] = removeItemFromArray(neighbors[node1] ?? [], node2)
		neighbors[node2] = removeItemFromArray(neighbors[node2] ?? [], node1)
	}

	public func getIncomingNodesOf(_ node: String) -> [String] {
		return neighbors[node] ?? []
	}

	// See dot.swift
	public override func toDOT(_ opts: DOTOption...) -> String {
		return writeDOT(neighbors, directed: false, opts)
	}
}
