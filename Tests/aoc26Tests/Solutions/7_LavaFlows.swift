import Testing
@testable import aoc26

@Test(arguments: [
    (
        """
        A is at 10606,13707
        B is +17,-161 from A
        C is -91,+60 from D
        E is at 10379,13888
        G is +0,-0 from H
        SHOVEL is between F and C
        F is at 9960,13817
        D is between E and B
        """, "10185,13797"
    )
])
func test_day7_part1(input: String, expected: String) throws {
    let result = try Day7Solution.solveAll(input: input)
    #expect(result[0] == .str(expected))
}
