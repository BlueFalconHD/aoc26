import Testing
@testable import aoc26

@Test(arguments: [
    (
        """
            7-8
            6-9,8
            1-4,6
            5-7,6,2
            9-2,4
            3-1
            8-3
        """, 6
    )
])
func test_day6_part1(input: String, expected: Int) throws {
    let result = try Day6Solution.solveAll(input: input)
    #expect(result[0] == .int(expected))
}
