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

    struct List: ParsableCommand {
        static let configuration = CommandConfiguration(
            abstract: "List available solvers"
        )

        func run() throws {
            print("Day\tName")
            for solver in Solutions.all.sorted(by: { $0.day < $1.day }) {
                print("\(solver.day)\t\(solver.name)")
            }
        }
    }

    struct Solve: ParsableCommand {
        static let configuration = CommandConfiguration(
            abstract: "Run a solver"
        )

        @Argument(help: "Day number or solver name (see `list`)")
        var solver: String

        @Argument(help: "Path to the input file")
        var input: String

        func run() throws {
            guard let type = Solutions.find(solver) else {
                throw ValidationError("No solver matching '\(solver)'")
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
