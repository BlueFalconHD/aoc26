import Testing
@testable import aoc26

@Test(arguments: [
    ("roygbv", 11),
    ("vbgyor", 30),
    ("vvvvvv", 35),
])
func test_day2_part1(input: String, expected: Int) throws {
    let result = try Day2Solution.solveAll(input: input)
    #expect(result[0] == .int(expected))
}

@Test(arguments: [
    ("rybryb", 32),
    ("vrvbvg", 33),
    ("groovyyoyo", 55),
    ("roygbvroygbvroygbv", 103),
])
func test_day2_part2(input: String, expected: Int) throws {
    let result = try Day2Solution.solveAll(input: input)
    #expect(result[1] == .int(expected))
}
