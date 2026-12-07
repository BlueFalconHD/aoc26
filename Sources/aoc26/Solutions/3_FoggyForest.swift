private enum ForestCell: Character, GridCell {
    case empty = "."
    case tree = "#"
}

struct Day3Solution: AocSolution {
    static let day = 3
    static let name = "foggy_forest"

    static func solve(input: String, emit: (SolutionResult) -> Void) throws {
        let forest = try Grid<ForestCell>(parsing: input)
        let trees = forest.points.filter { forest[$0] == .tree }

        var axisAlignedCount = 0
        var totalCount = 0

        for (index, start) in trees.enumerated() {
            for end in trees.dropFirst(index + 1) {
                let dx = end.x - start.x
                guard dx > 0 else { continue }

                let dy = end.y - start.y
                let inward = Point(x: -dy, y: dx)
                guard forest[safe: start + inward] == .tree,
                    forest[safe: end + inward] == .tree
                else { continue }

                totalCount += 1
                if dy == 0 { axisAlignedCount += 1 }
            }
        }

        emit(.int(axisAlignedCount))
        emit(.int(totalCount))
    }
}


