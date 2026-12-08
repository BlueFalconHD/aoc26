enum LocationInstruction {
    case absolute(Point)
    case relative(offset: Point, from: EightCC)
    case between(a: EightCC, b: EightCC)

    // boring string parsing
    init?(rawValue: String) {
        let parts = rawValue.noWSNL.split(separator: " ")

        if parts[0] == "at" {
            guard let point = Point.fromOffsetString(parts[1]) else {
                return nil
            }
            self = .absolute(point)
        } else if parts[0] == "between" {
            guard let aId = EightCC(parts[1]), let bId = EightCC(parts[3]) else {
                return nil
            }

            self = .between(a: aId, b: bId)
        } else if parts[1] == "from" {
            guard let offset = Point.fromOffsetString(parts[0]), let fromId = EightCC(parts[2])
            else {
                return nil
            }

            self = .relative(offset: offset, from: fromId)
        } else {
            return nil
        }

    }

    func equation(
        target: EightCC
    ) -> LinearEquation<EightCC, SIMD2<Double>> {
        var row = LinearEquation<EightCC, SIMD2<Double>>()

        switch self {
        case .absolute(let point):
            row.add(target, 1)
            row.rhs = SIMD2(Double(point.x), Double(point.y))

        case .relative(let offset, let from):
            row.add(target, 1)
            row.add(from, -1)
            row.rhs = SIMD2(Double(offset.x), Double(offset.y))

        case .between(let a, let b):
            row.add(target, 2)
            row.add(a, -1)
            row.add(b, -1)
        }

        return row
    }
}

// string stuff
extension Point {
    static func fromOffsetString(_ string: any StringProtocol) -> Point? {
        let parts = string.split(separator: ",")
        guard parts.count == 2, let x = Int(String(parts[0])), let y = Int(String(parts[1])) else {
            return nil
        }
        return Point(x, y)
    }
}

private struct QuantumUncertaintyFinder {
    let insns: [(target: EightCC, insn: LocationInstruction)]

    init(input: String) throws {
        insns = try input.lines.map { line in
            let parts = line.split(separator: " is ")
            guard parts.count == 2,
                let id = EightCC(parts[0].noWSNL),
                let insn = LocationInstruction(rawValue: parts[1].noWSNL)
            else {
                throw AocError(description: "invalid line \(line.debugDescription)")
            }
            return (id, insn)
        }
    }

    func solve() throws -> [EightCC: Point] {
        let system = LinearSystem(
            equations: insns.map {
                $0.insn.equation(target: $0.target)
            })

        let known = try system.solve { $0.rawValue < $1.rawValue }

        return known.compactMapValues { value in
            let x = value.x.rounded()
            let y = value.y.rounded()
            guard let ix = Int(exactly: x), let iy = Int(exactly: y)
            else {
                return nil
            }
            return Point(ix, iy)
        }
    }
}

struct Day7Solution: AocSolution {
    static let day = 7
    static let name = "lava_flows"

    static func solve(input: String, emit: (SolutionResult) -> Void) throws {
        let finder = try QuantumUncertaintyFinder(input: input)
        let known = try finder.solve()

        for name in ["SHOVEL", "X"] {
            guard let point = known[EightCC(name)!] else {
                throw AocError(description: "could not find \(name)")
            }

            emit(.str(point.description))
        }
    }
}
