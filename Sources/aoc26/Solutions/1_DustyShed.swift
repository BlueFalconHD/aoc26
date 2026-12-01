import Foundation

struct Day1Solution: AocSolution {
    static let name = "dusty_shed"

    static func solve(input: Data, emit: (SolutionResult) -> Void) {
        guard let string = String(data: input, encoding: .utf8) else {
            return emit(.fail("input is not valid UTF-8"))
        }

        let data = string.split(separator: "\n").map { Int($0) ?? 0 }
        let counts = Dictionary(data.map { ($0, 1) }, uniquingKeysWith: +).sorted {
            $0.value > $1.value
        }

        let top = counts.prefix(3).map { $0.key }
        let multiplied = top.reduce(1, *)

        emit(.int(multiplied))

        // part 2
        let counts_low = counts.sorted { $0.value < $1.value }
        let bottom = counts_low.prefix(3).map { $0.key }
        let multiplied_low = bottom.reduce(1, *)

        emit(.int(multiplied_low))
    }
}
