import Foundation

extension StringProtocol {
    /// Splits the string into lines, using newline characters as separators
    var lines: [SubSequence] {
        split(whereSeparator: \.isNewline)
    }

    /// Splits the string into paragraphs, using two or more consecutive newline characters as separators
    var paragraphs: [Substring] {
        String(self).split(separator: /\R\R/)
    }

    /// Splits and parses lines as integers
    func intLines() throws -> [Int] {
        try lines.enumerated().map { i, line in
            guard let n = Int(line.trimmingCharacters(in: .whitespaces)) else {
                throw AocError(
                    description: "line \(i + 1): not an integer: \(String(line).debugDescription)")
            }
            return n
        }
    }

    var noWSNL: String { self.trimmingCharacters(in: .whitespacesAndNewlines) }
}

extension Sequence where Element: Hashable {
    /// Counts the occurrences of each element in the sequence and returns a dictionary mapping each unique element to its count
    func counts() -> [Element: Int] {
        reduce(into: [:]) { $0[$1, default: 0] += 1 }
    }
}

extension Sequence where Element == Int {
    /// Returns the sum of all elements in the sequence
    func sum() -> Int { reduce(0, +) }

    /// Returns the product of all elements in the sequence
    func product() -> Int { reduce(1, *) }
}
