protocol Graph {
    associatedtype Node: Hashable

    func neighbors(of node: Node) -> [Node]
}

extension Graph {
    /// Returns the set of nodes reachable from a given starting node, up to a specified maximum depth
    func reachable(
        from start: Node,
        maxDepth: Int = .max
    ) -> Set<Node> {
        var visited: Set<Node> = [start]
        var frontier: Set<Node> = [start]

        for _ in 0..<maxDepth {
            guard !frontier.isEmpty else { break }

            frontier = Set(frontier.flatMap(neighbors(of:)))
                .subtracting(visited)

            visited.formUnion(frontier)
        }

        return visited
    }
}

/// A graph where the nodes are generated on-the-fly by a closure
struct ImplicitGraph<Node: Hashable>: Graph {
    let adjacency: (Node) -> [Node]

    func neighbors(of node: Node) -> [Node] {
        adjacency(node)
    }
}

/// A graph where the nodes are explicitly defined and the edges are represented as an adjacency list
struct ExplicitGraph<Node: Hashable>: Graph {
    private(set) var adjacency: [Node: Set<Node>] = [:]

    mutating func addEdge(from: Node, to: Node) {
        adjacency[from, default: []].insert(to)
        adjacency[to, default: []] = adjacency[to, default: []]
    }

    mutating func addEdge(from: Node, to: Node, bidirectional: Bool = false) {
        addEdge(from: from, to: to)
        if bidirectional {
            addEdge(from: to, to: from)
        }
    }

    func neighbors(of node: Node) -> [Node] {
        Array(adjacency[node, default: []])
    }
}
