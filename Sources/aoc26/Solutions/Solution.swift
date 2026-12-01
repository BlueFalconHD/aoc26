import Foundation

enum SolutionResult: Equatable {
    case int(Int)
    case str(String)
    case fail(String)
}

protocol AocSolution {
    static var name: String { get }

    /// Solves a problem given input data
    /// Emits solution parts via the `emit` closure
    static func solve(input: Data, emit: (SolutionResult) -> Void)
}

extension AocSolution {
    static func solveAll(input: Data) -> [SolutionResult] {
        var results: [SolutionResult] = []
        solve(input: input) { results.append($0) }
        return results
    }
}
