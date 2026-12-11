struct Day8Solution: AocSolution {
    static let day = 8
    static let name = "word_pass"

    static func solve(input: String, emit: (SolutionResult) -> Void) throws {
        let values = try input.lines.map { line in
            guard let colon = line.firstIndex(of: ":") else {
                throw AocError(description: "invalid line \(line.debugDescription)")
            }
            return line[line.index(after: colon)...].noWSNL
        }

        guard values.count == 3,
            let startparsed = Int(values[1]), startparsed >= 1,
            let lengthparsed = Int(values[2]), lengthparsed >= 0
        else {
            throw AocError(description: "expected the config lines")
        }

        let seed = Array(values[0].utf8)
        let start = startparsed - 1
        let length = lengthparsed
        let end = start + length

        var letters = seed
        var step = 1

        while letters.count < end {
            let from = step - 1
            let to = from + step
            guard to <= letters.count else { throw AocError(description: "seed short") }
            letters.append(contentsOf: letters[from..<to].reversed())
            step += 1
        }

        // Part 1
        emit(.str(String(decoding: letters[start..<end], as: UTF8.self)))

        // Part 2
        let extended = ExtendedString(seed: seed)
        let farStart = start + 100_000_000_000_000
        let farLetters = try (0..<length).map { try extended[farStart + $0] }
        emit(.str(String(decoding: farLetters, as: UTF8.self)))
    }
}

private struct ExtendedString {
    let seed: [UInt8]

    subscript(index: Int) -> UInt8 {
        get throws {
            var index = index

            while index >= seed.count {
                guard seed.count >= 2 else { throw AocError(description: "seed short") }

                let (step, offset) = block(containing: index - seed.count)
                index = 2 * step - 2 - offset
            }

            return seed[index]
        }
    }

    /// Finds which step appended the letter, given its distance past the end of the seed.
    /// Returns that step and how far into the step's block the letter is.
    private func block(containing distance: Int) -> (step: Int, offset: Int) {
        var step = Int((1 + Double(1 + 8 * distance).squareRoot()) / 2)
        while step * (step - 1) / 2 > distance { step -= 1 }
        while (step + 1) * step / 2 <= distance { step += 1 }

        return (step, distance - step * (step - 1) / 2)
    }
}
