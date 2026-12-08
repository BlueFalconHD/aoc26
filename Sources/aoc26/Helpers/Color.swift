import Foundation

infix operator ==?

enum ColorWithUnknown: Character, CustomStringConvertible, Equatable {
    case red = "r"
    case orange = "o"
    case yellow = "y"
    case green = "g"
    case blue = "b"
    case violet = "v"
    case unknown = "?"

    var description: String { String(self.rawValue) }

    static func ==? (a: ColorWithUnknown, b: ColorWithUnknown) -> Bool {
        return a == .unknown || b == .unknown || a == b
    }
}
