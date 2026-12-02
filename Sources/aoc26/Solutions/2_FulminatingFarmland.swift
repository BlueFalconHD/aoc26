import Foundation

enum Waypoint: Int {
    case red, orange, yellow, green, blue, violet

    init?(char: Character) {
        guard let i = Array("roygbv").firstIndex(of: char) else { return nil }
        self.init(rawValue: i)
    }

    func distance(to next: Waypoint) -> Int {
        let diff = next.rawValue - rawValue
        return diff > 0 ? diff : diff + 6
    }

    var rank: Int { self == .red ? 6 : rawValue }
}

struct Day2Solution: AocSolution {
    static let day = 2
    static let name = "fulminating_farmland"

    static func solve(input: String, emit: (SolutionResult) -> Void) throws {
        let program = try input.trimmingCharacters(in: .whitespacesAndNewlines).map { char in
            guard let waypoint = Waypoint(char: char) else {
                throw AocError(description: "unknown waypoint \(char.debugDescription)")
            }
            return waypoint
        }

        emit(.int(travel(program)))  // part 1
        emit(.int(travel(program.sorted { $0.rank > $1.rank })))  // part 2
    }

    private static func travel(_ path: [Waypoint]) -> Int {
        zip([.red] + path, path).map { $0.distance(to: $1) }.sum()
    }
}


