import Foundation

enum SolutionResult: Equatable {
    case int(Int)
    case str(String)
}

struct SolutionError: Error, CustomStringConvertible {
    let description: String
}

protocol AocSolution: Sendable {
    static var day: Int { get }
    static var name: String { get }

    /// Solves a problem given input data
    /// Emits solution parts via the `emit` closure
    static func solve(input: Data, emit: (SolutionResult) -> Void) throws
}

extension AocSolution {
    static func solveAll(input: Data) throws -> [SolutionResult] {
        var results: [SolutionResult] = []
        try solve(input: input) { results.append($0) }
        return results
    }
}

enum Solutions {
    static let all: [any AocSolution.Type] = [
        Day1Solution.self
    ]

    static func find(_ query: String) -> (any AocSolution.Type)? {
        if let day = Int(query) {
            all.first { $0.day == day }
        } else {
            all.first { $0.name == query }
        }
    }
}
