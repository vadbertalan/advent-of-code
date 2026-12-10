import Foundation

// DOTOption tweaks the layout of toDOT output.
public struct DOTOption {
	fileprivate let apply: (inout DOTConfig) -> Void

	// pos pins node at (x, y), AoC style: x grows right, y grows down.
	// Any pinned node switches the layout engine to neato (via layout=neato in
	// the file, so plain `dot -Tsvg` still works). Unpinned nodes float.
	public static func pos(_ node: String, _ x: Int, _ y: Int) -> DOTOption {
		return DOTOption { $0.pos[node] = (x, y) }
	}

	// sameRank puts nodes on the same row (dot layout only).
	public static func sameRank(_ nodes: String...) -> DOTOption {
		return DOTOption { $0.ranks.append(nodes) }
	}

	// above keeps upper on a higher row than lower, via an invisible edge
	// (dot layout only).
	public static func above(_ upper: String, _ lower: String) -> DOTOption {
		return DOTOption { $0.above.append((upper, lower)) }
	}

	// rankDir sets the dot flow direction: "TB" (default), "LR", "BT" or "RL".
	public static func rankDir(_ dir: String) -> DOTOption {
		return DOTOption { $0.rankDir = dir }
	}
}

private struct DOTConfig {
	var rankDir = ""
	var ranks: [[String]] = []
	var above: [(String, String)] = []
	var pos: [String: (x: Int, y: Int)] = [:]
}

// Renders the graph in Graphviz DOT format. If directed, every entry in neighbors is
// an edge, otherwise each edge appears once, even when stored in both directions.
//
//	dot -Tsvg -o graph.svg graph.dot
func writeDOT(_ neighbors: [String: [String]], directed: Bool, _ opts: [DOTOption]) -> String {
	var cfg = DOTConfig()
	for opt in opts {
		opt.apply(&cfg)
	}

	let (kind, op) = directed ? ("digraph", "->") : ("graph", "--")

	var dot = "\(kind) {\n"
	if cfg.rankDir != "" {
		dot += "\trankdir=\(cfg.rankDir);\n"
	}
	if !cfg.pos.isEmpty {
		dot += "\tlayout=neato;\n"
	}
	for rank in cfg.ranks {
		dot += "\t{ rank=same;"
		for node in rank {
			dot += " \(dotQuote(node));"
		}
		dot += " }\n"
	}
	for (upper, lower) in cfg.above {
		dot += "\t\(dotQuote(upper)) \(op) \(dotQuote(lower)) [style=invis];\n"
	}

	var seen: Set<[String]> = []
	for node in neighbors.keys.sorted() {
		if let p = cfg.pos[node] {
			// Graphviz y grows up, so flip it; "!" pins the node.
			dot += "\t\(dotQuote(node)) [pos=\"\(p.x),\(-p.y)!\"];\n"
		} else {
			dot += "\t\(dotQuote(node));\n"
		}
		for neighbor in neighbors[node]! {
			var (a, b) = (node, neighbor)
			if !directed {
				(a, b) = orderStrings(node, neighbor)
				if !seen.insert([a, b]).inserted {
					continue
				}
			}
			dot += "\t\(dotQuote(a)) \(op) \(dotQuote(b));\n"
		}
	}
	dot += "}\n"
	return dot
}

private func dotQuote(_ id: String) -> String {
	return "\"" + id.replacingOccurrences(of: "\"", with: "\\\"") + "\""
}
