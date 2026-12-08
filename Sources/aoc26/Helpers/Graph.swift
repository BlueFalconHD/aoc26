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

    /// Returns a mapping of Nodes to their minimum distance from a given starting node
    func distances(
        from start: Node,
        maxDepth: Int = .max
    ) -> [Node: Int] {
        var distances: [Node: Int] = [start: 0]
        var frontier: Set<Node> = [start]

        for depth in 1...maxDepth {
            guard !frontier.isEmpty else { break }

            frontier = Set(frontier.flatMap(neighbors(of:)))
                .subtracting(distances.keys)

            for node in frontier {
                distances[node] = depth
            }
        }

        return distances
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

    mutating func addEdge(
        from: Node,
        to: Node,
        bidirectional: Bool = false
    ) {
        adjacency[from, default: []].insert(to)

        if bidirectional {
            adjacency[to, default: []].insert(from)
        }
    }

    func neighbors(of node: Node) -> [Node] {
        Array(adjacency[node, default: []])
    }

    var nodes: Set<Node> {
        Set(adjacency.keys)
    }
}

extension Grid where T: Hashable {
    /// Returns nil if the graph cannot be represented as a complete
    /// undirected rectangular grid.
    init?(graph: ExplicitGraph<T>) {
        let nodes = graph.nodes

        let corners = nodes.filter { graph.adjacency[$0]?.count == 2 }
        guard corners.count == 4, let origin = corners.first else {
            return nil
        }

        let d0 = graph.distances(from: origin)
        guard d0.count == nodes.count else { return nil }

        // The closest other corner must be an adjacent corner.
        guard
            let adjacent = corners.subtracting([origin])
                .min(by: { d0[$0, default: .max] < d0[$1, default: .max] }),
            let span = d0[adjacent], span > 0
        else {
            return nil
        }

        let width = span + 1
        guard nodes.count.isMultiple(of: width) else { return nil }

        let height = nodes.count / width
        guard height >= 2 else { return nil }

        let d1 = graph.distances(from: adjacent)
        guard d1.count == nodes.count else { return nil }

        var grid = Grid(width: width, height: height, defaultValue: origin)
        var occupied: Set<Point> = []

        // Recover each node's coordinates from its distances.
        for node in nodes {
            guard let a = d0[node], let b = d1[node] else {
                return nil
            }

            let twiceX = a - b + span
            guard twiceX.isMultiple(of: 2) else { return nil }

            let x = twiceX / 2
            let p = Point(x: x, y: a - x)

            guard grid.contains(p), occupied.insert(p).inserted else {
                return nil
            }

            grid[p] = node
        }

        // Verify that graph edges exactly match grid adjacency.
        for p in grid.points {
            let expected = Set(grid.neighbors(of: p).map { grid[$0] })

            guard graph.adjacency[grid[p]] == expected else {
                return nil
            }
        }

        self = grid
    }
}
