struct Day6Solution: AocSolution {
    static let day = 6
    static let name = "obscured_airfield"

    static func solve(input: String, emit: (SolutionResult) -> Void) throws {
        var graph = ExplicitGraph<Int>()

        for line in input.lines {
            let parts = line.split(separator: "-")
            guard parts.count == 2 else {
                throw AocError(description: "invalid line \(line.debugDescription)")
            }

            let from = Int(parts[0].noWSNL)!
            let toParts = parts[1].noWSNL.split(separator: ",").map { Int($0)! }

            for to in toParts {
                graph.addEdge(from: from, to: to, bidirectional: true)
            }
        }

        guard let grid = Grid<Int>(graph: graph) else {
            throw AocError(description: "could not find center of graph/convert graph to grid")
        }

        emit(.int(grid[grid.center]))

        let anchors: [(id: Int, point: Point)] = [
            (1, Point(47, 30)),
            (2, Point(29, 59)),
            (3, Point(56, 35)),
        ]

        for orientation in grid.orientations(reflection: true) {
            guard let origin = orientation.firstPoint(of: 1) else {
                continue
            }

            let offset = Point(
                anchors[0].point.x - origin.x,
                anchors[0].point.y - origin.y
            )

            guard
                anchors.allSatisfy({ anchor in
                    guard let p = orientation.firstPoint(of: anchor.id) else {
                        return false
                    }
                    return p + offset == anchor.point
                })
            else {
                continue
            }

            guard let target = orientation.firstPoint(of: 2026) else {
                throw AocError(description: "could not find 2026 in grid")
            }

            emit(.str((target + offset).description))
            return
        }

        throw AocError(description: "could not orient grid")
    }
}

