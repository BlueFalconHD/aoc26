struct Day1Solution: AocSolution {
    static let day = 1
    static let name = "dusty_shed"

    static func solve(input: String, emit: (SolutionResult) -> Void) throws {
        let numbers: [Int] = try input.intLines()

        let byFrequency = numbers.counts()
            .sorted { $0.value > $1.value }
            .map(\.key)

        emit(.int(byFrequency.prefix(3).product()))  // part 1
        emit(.int(byFrequency.suffix(3).product()))  // part 2
    }
}
