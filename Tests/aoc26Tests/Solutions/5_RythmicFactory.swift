import Testing
@testable import aoc26

@Test(arguments: [
    ("[9] [*9] [/2] [1->9] [oct] [bksp]", 4268)
])
func test_day5_part1(input: String, expected: Int) throws {
    let result = try Day5Solution.solveAll(input: input)
    #expect(result[0] == .int(expected))
}
