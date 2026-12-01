import Foundation

struct Day1Solution: AocSolution {
    static let day = 1
    static let name = "dusty_shed"

    static func solve(input: Data, emit: (SolutionResult) -> Void) throws {
        guard let text = String(data: input, encoding: .utf8) else {
            throw SolutionError(description: "Input data is not valid UTF-8")
        }

        let numbers: [Int] = try text.intLines()

        let byFrequency = numbers.counts()
            .sorted { $0.value > $1.value }
            .map(\.key)

        emit(.int(byFrequency.prefix(3).product()))  // part 1
        emit(.int(byFrequency.suffix(3).product()))  // part 2
    }
}
