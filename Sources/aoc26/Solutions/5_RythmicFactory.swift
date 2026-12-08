import Foundation

enum Button: Hashable {
    case append(Int)
    case multiply(Int)
    case divide(Int)
    case replace(Int, Int)
    case octal
    case backspace

    func apply(to number: Int) -> Int {
        switch self {
        case .append(let digit):
            return number * 10 + digit
        case .multiply(let factor):
            return number * factor
        case .divide(let divisor):
            return number / divisor
        case .replace(let from, let to):
            let str = String(number)
            let replaced = str.replacingOccurrences(of: String(from), with: String(to))
            return Int(replaced) ?? number
        case .octal:
            let str = String(number, radix: 8)
            return Int(str) ?? number
        case .backspace:
            let str = String(number)
            guard !str.isEmpty else { return 0 }
            let newStr = String(str.dropLast())
            return Int(newStr) ?? 0
        }
    }

    // not imcluding in ss bc this is boring
    init?(rawValue: any StringProtocol) {
        let str = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)

        if str == "[oct]" {
            self = .octal
        } else if str == "[bksp]" {
            self = .backspace
        } else if let digit = Int(str.dropFirst().dropLast()) {
            self = .append(digit)
        } else if str.hasPrefix("[*"), let factor = Int(str.dropFirst(2).dropLast()) {
            self = .multiply(factor)
        } else if str.hasPrefix("[/"), let divisor = Int(str.dropFirst(2).dropLast()) {
            self = .divide(divisor)
        } else if str.hasPrefix("["), str.contains("->"),
            let fromStr = str.split(separator: "->").first?.dropFirst(),
            let toStr = str.split(separator: "->").last?.dropLast(),
            let from = Int(fromStr), let to = Int(toStr)
        {
            self = .replace(from, to)
        } else {
            return nil
        }
    }
}

struct Day5Solution: AocSolution {
    static let day = 5
    static let name = "rythmic_factory"

    static func solve(input: String, emit: (SolutionResult) -> Void) throws {
        let buttons: [Button] = try input.trimmingCharacters(in: .whitespacesAndNewlines).split(
            separator: " "
        ).map { line in
            guard let button = Button(rawValue: line) else {
                throw AocError(description: "unknown button \(line.debugDescription)")
            }
            return button
        }

        let microwave = ImplicitGraph<Int> { number in
            buttons.map { $0.apply(to: number) }
        }

        let fourDigitMicrowave = ImplicitGraph<Int> { number in
            microwave.neighbors(of: number)
                .filter { (0...9999).contains($0) }
        }

        let reachable = microwave.reachable(from: 0, maxDepth: 3).filter { (1...9999).contains($0) }

        emit(.int(reachable.sum()))
        emit(.int(fourDigitMicrowave.reachable(from: 0).sum()))
    }
}


