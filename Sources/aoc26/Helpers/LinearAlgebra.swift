struct LinearEquation<Variable: Hashable, Value: SIMD> where Value.Scalar == Double {
    var coefficients: [Variable: Double] = [:]
    var rhs: Value = .zero

    mutating func add(_ variable: Variable, _ coefficient: Double) {
        coefficients[variable, default: 0] += coefficient
        if coefficients[variable] == 0 {
            coefficients.removeValue(forKey: variable)
        }
    }

    fileprivate mutating func normalize(by divisor: Double) {
        coefficients = coefficients.mapValues { $0 / divisor }
        rhs /= Value(repeating: divisor)
    }

    fileprivate mutating func subtract(_ other: Self, scaledBy factor: Double, tolerance: Double) {
        for (variable, coefficient) in other.coefficients {
            let value = coefficients[variable, default: 0] - factor * coefficient
            if abs(value) <= tolerance {
                coefficients.removeValue(forKey: variable)
            } else {
                coefficients[variable] = value
            }
        }
        rhs -= other.rhs * Value(repeating: factor)
    }
}

/// Solves a sparse linear system using Gaussian elimination.
struct LinearSystem<Variable: Hashable, Value: SIMD> where Value.Scalar == Double {
    typealias Equation = LinearEquation<Variable, Value>

    let equations: [Equation]

    enum SolveError: Error {
        case inconsistent
    }

    func solve(
        orderedBy precedes: (Variable, Variable) -> Bool,
        tolerance: Double = 1e-9
    ) throws -> [Variable: Value] {
        var pivots: [Variable: Equation] = [:]

        for equation in equations {
            var row = equation
            row.coefficients = row.coefficients.filter { abs($0.value) > tolerance }

            while let variable = row.coefficients.keys.min(by: precedes) {
                let factor = row.coefficients[variable]!

                if let existing = pivots[variable] {
                    row.subtract(existing, scaledBy: factor, tolerance: tolerance)
                    row.coefficients.removeValue(forKey: variable)
                } else {
                    row.normalize(by: factor)
                    row.coefficients[variable] = 1
                    pivots[variable] = row
                    break
                }
            }

            if row.coefficients.isEmpty,
                (0..<Value.scalarCount).contains(where: { abs(row.rhs[$0]) > tolerance })
            {
                throw SolveError.inconsistent
            }
        }

        let order = pivots.keys.sorted(by: precedes)

        for i in order.indices.reversed() {
            let variable = order[i]
            let row = pivots[variable]!

            for earlier in order[..<i] {
                guard let factor = pivots[earlier]!.coefficients[variable] else {
                    continue
                }
                pivots[earlier]!.subtract(row, scaledBy: factor, tolerance: tolerance)
                pivots[earlier]!.coefficients.removeValue(forKey: variable)
            }
        }

        return pivots.compactMapValues { row in
            row.coefficients.count == 1 ? row.rhs : nil
        }
    }
}
