import Testing
@testable import aoc26

@Test(arguments: [
    (
        """
        Seed: abcde
        Password start: 60
        Password length: 8
        """, "dceacbed"
    )
])
func test_day8_part1(input: String, expected: String) throws {
    let result = try Day8Solution.solveAll(input: input)
    #expect(result[0] == .str(expected))
}

@Test(arguments: [
    (
        """
        Seed: abcde
        Password start: 60
        Password length: 8
        """, "edebcaac"
    )
])
func test_day8_part2(input: String, expected: String) throws {
    let result = try Day8Solution.solveAll(input: input)
    #expect(result[1] == .str(expected))
}
