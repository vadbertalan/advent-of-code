public final class Node<T> {
	public var value: T
	public var children: [Node<T>] = []
	public var parent: Node<T>?

	public init(_ value: T) {
		self.value = value
	}

	@discardableResult
	public func addChild(_ value: T) -> Node<T> {
		let newNode = Node(value)
		children.append(newNode)
		newNode.parent = self
		return newNode
	}

	public func findAllPaths() -> [[T]] {
		if children.isEmpty {
			return [[value]]
		}

		var allPaths: [[T]] = []
		for childNode in children {
			for path in childNode.findAllPaths() {
				allPaths.append([value] + path)
			}
		}
		return allPaths
	}
}

public struct Tree<T> {
	public var root: Node<T>?

	public init(_ root: Node<T>? = nil) {
		self.root = root
	}

	public func findAllPaths() -> [[T]] {
		return root?.findAllPaths() ?? []
	}
}

public func getEdgeKey(_ node1: String, _ node2: String) -> EdgeKey {
	let (n1, n2) = orderStrings(node1, node2)
	return "\(n1)-\(n2)"
}

public func parseEdgeKey(_ edgeKey: EdgeKey) -> (node1: String, node2: String) {
	let (node1, node2) = splitIn2(edgeKey, "-")
	return (node1, node2)
}

func orderStrings(_ str1: String, _ str2: String) -> (String, String) {
	return str1 < str2 ? (str1, str2) : (str2, str1)
}
