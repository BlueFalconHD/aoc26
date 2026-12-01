import Foundation

struct ParseError: Error, CustomStringConvertible {
    let description: String
}

extension StringProtocol {
    var lines: [SubSequence] {
        split(whereSeparator: \.isNewline)
    }

    var paragraphs: [[Substring]] {
        String(self).split(separator: /\R\R/).map { $0.lines }
    }

    /// Splits and parses lines as integers
    func intLines() throws -> [Int] {
        try lines.enumerated().map { i, line in
            guard let n = Int(line.trimmingCharacters(in: .whitespaces)) else {
                throw ParseError(
                    description: "line \(i + 1): not an integer: \(String(line).debugDescription)")
            }
            return n
        }
    }
}

extension Sequence where Element: Hashable {
    func counts() -> [Element: Int] {
        reduce(into: [:]) { $0[$1, default: 0] += 1 }
    }
}

extension Sequence where Element == Int {
    func sum() -> Int { reduce(0, +) }
    func product() -> Int { reduce(1, *) }
}
