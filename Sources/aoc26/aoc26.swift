// The Swift Programming Language
// https://docs.swift.org/swift-book
//
// Swift Argument Parser
// https://swiftpackageindex.com/apple/swift-argument-parser/documentation

import Foundation
import ArgumentParser

let ANSI_GREEN = "\u{001B}[0;32m"
let ANSI_RED = "\u{001B}[0;31m"
let ANSI_RESET = "\u{001B}[0;0m"

@main
struct aoc26: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Advent of Code 2026 solutions",
        subcommands: [List.self, Solve.self]
    )

    static let solvers: [any AocSolution.Type] = [
        Day1Solution.self
    ]

    struct List: ParsableCommand {
        static let configuration = CommandConfiguration(
            abstract: "List available solvers"
        )

        func run() throws {
            for solver in aoc26.solvers {
                print(solver.name)
            }
        }
    }

    struct Solve: ParsableCommand {
        static let configuration = CommandConfiguration(
            abstract: "Run a solver"
        )

        @Argument(help: "Name of the solver")
        var solver: String

        @Argument(help: "Path to the input file")
        var input: String

        func run() throws {
            let type: any AocSolution.Type

            if let index = Int(solver) {
                guard aoc26.solvers.indices.contains(index - 1) else {
                    throw ValidationError("Invalid solver index: \(index)")
                }

                type = aoc26.solvers[index - 1]
            } else {
                guard
                    let match = aoc26.solvers.first(where: {
                        $0.name == solver
                    })
                else {
                    throw ValidationError("Unknown solver: \(solver)")
                }

                type = match
            }

            let data = try Data(
                contentsOf: URL(fileURLWithPath: input)
            )

            var part = 0

            do {
                try type.solve(input: data) { result in
                    part += 1

                    switch result {
                    case .int(let value):
                        print("Part \(part): \(ANSI_GREEN)\(value)\(ANSI_RESET)")
                    case .str(let value):
                        print("Part \(part): \(ANSI_GREEN)\(value)\(ANSI_RESET)")
                    }
                }
            } catch {
                print("Part \(part + 1): \(ANSI_RED)Error: \(error)\(ANSI_RESET)")
                throw ExitCode.failure
            }

            if part == 0 {
                print("\(ANSI_RED)Solver emitted no results\(ANSI_RESET)")
            }
        }
    }
}
