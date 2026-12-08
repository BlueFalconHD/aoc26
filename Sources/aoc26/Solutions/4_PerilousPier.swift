import Foundation

struct Barcode {
    let colors: [ColorWithUnknown]

    init?(_ code: any StringProtocol) {
        guard let colors = code.mapOrNil(ColorWithUnknown.init(rawValue:))
        else { return nil }

        self.colors = colors
    }

    func fewest() -> Int {
        candidate: for repeatLen in 1...colors.count {
            var instructions = Array(
                repeating: ColorWithUnknown.unknown,
                count: repeatLen
            )

            for (i, color) in colors.enumerated() {
                guard color != .unknown else { continue }

                let index = i % repeatLen

                guard instructions[index] ==? color else {
                    continue candidate
                }

                instructions[index] = color
            }

            return repeatLen
        }

        return 0
    }
}

struct Day4Solution: AocSolution {
    static let day = 4
    static let name = "perilous_pier"

    static func solve(input: String, emit: (SolutionResult) -> Void) throws {
        let codes = try input.lines.map { line in
            guard let barcode = Barcode(line) else {
                throw AocError(description: "unknown color in \(line)")
            }
            return barcode
        }

        let insns = codes.reduce(0) { total, code in
            total + code.fewest()
        }

        emit(.int(insns))

        let mergedCode = Barcode(input.filter { !$0.isNewline })!
        emit(.int(mergedCode.fewest()))
    }
}



