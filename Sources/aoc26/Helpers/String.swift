struct EightCC: Hashable {
    let rawValue: UInt64

    @inline(__always)
    init?<S: StringProtocol>(_ string: S) {
        var value: UInt64 = 0
        var count = 0

        for byte in string.utf8 {
            guard count < 8, byte > 0, byte < 128 else {
                return nil
            }

            value = (value << 8) | UInt64(byte)
            count += 1
        }

        guard count > 0 else { return nil }
        rawValue = value
    }
}
