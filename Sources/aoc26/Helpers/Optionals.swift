extension Sequence {
    func mapOrNil<T>(_ transform: (Element) -> T?) -> [T]? {
        var result: [T] = []
        result.reserveCapacity(underestimatedCount)

        for element in self {
            guard let value = transform(element) else { return nil }
            result.append(value)
        }

        return result
    }
}
