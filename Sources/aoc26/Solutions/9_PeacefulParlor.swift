enum Trace: Character, GridCell {
    case damaged = "."
    case vertical = "|"
    case horizontal = "-"
    case topleft = "F"
    case topright = "7"
    case bottomleft = "L"
    case bottomright = "J"
    case obstruction = "#"

    var connectsTo: [Direction] {
        switch (self) {
        case .damaged, .obstruction: return []
        case .vertical: return [.up, .down]
        case .horizontal: return [.left, .right]
        case .topleft: return [.down, .right]
        case .topright: return [.down, .left]
        case .bottomleft: return [.up, .right]
        case .bottomright: return [.up, .left]
        }
    }

    static func from(_ directions: Set<Direction>) -> [Trace]? {
        switch directions {
        case [.up, .down]: return [.vertical]
        case [.left, .right]: return [.horizontal]
        case [.down, .right]: return [.topleft]
        case [.down, .left]: return [.topright]
        case [.up, .right]: return [.bottomleft]
        case [.up, .left]: return [.bottomright]
        default: return nil
        }
    }
}

struct Day9Solution: AocSolution {
    static let day = 9
    static let name = "peaceful_parlor"

    static func solve(input: String, emit: (SolutionResult) -> Void) throws {
        let g = try Grid<Trace>(parsing: input)

        // Part 2
        emit(0)
    }
}
