enum SolutionResult: Equatable, CustomStringConvertible,
    ExpressibleByIntegerLiteral, ExpressibleByStringLiteral
{
    case int(Int)
    case str(String)

    init(integerLiteral value: Int) { self = .int(value) }
    init(stringLiteral value: String) { self = .str(value) }

    var description: String {
        switch self {
        case .int(let value): String(value)
        case .str(let value): value
        }
    }
}

struct AocError: Error, CustomStringConvertible {
    let description: String
}

protocol AocSolution: Sendable {
    static var day: Int { get }
    static var name: String { get }

    /// Solves a problem given the puzzle input text
    /// Emits solution parts via the `emit` closure
    static func solve(input: String, emit: (SolutionResult) -> Void) throws
}

extension AocSolution {
    static func solveAll(input: String) throws -> [SolutionResult] {
        var results: [SolutionResult] = []
        try solve(input: input) { results.append($0) }
        return results
    }
}

enum Solutions {
    static let all: [any AocSolution.Type] = [
        Day1Solution.self,
        Day2Solution.self,
        Day3Solution.self,
        Day4Solution.self,
        Day5Solution.self,
        Day6Solution.self,
        Day7Solution.self,
        Day8Solution.self
    ]

    static func find(_ query: String) -> (any AocSolution.Type)? {
        if let day = Int(query) {
            all.first { $0.day == day }
        } else {
            all.first { $0.name == query }
        }
    }
}
