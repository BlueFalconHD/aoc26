import Testing
@testable import aoc26

@Test(arguments: [
    ("#...#\n.....\n.....\n.....\n#...#", 1),
    (".#..#\n.....\n.....\n.#..#", 1),
    (".....\n.....\n.....\n.##..\n.##..\n.....", 1),
    ("#.###\n.##.#\n##.##\n.#.#.\n.##.#", 1),
    ("#..#\n.##.\n.##.\n#..#", 2),
    ("#...#\n.....\n..#.#\n.....\n#.#.#", 2),
    ("#...#..\n.......\n..#...#\n.......\n#...#..\n.......\n..#...#", 2),
    (".##..\n.##.#\n.....\n#.##.\n..##.", 2),
    ("#.#.#\n.....\n#.#.#\n.....\n#.#.#", 5),
    ("#####\n#####\n#####\n#####\n#####", 30),
])
func test_day3_part1(input: String, expected: Int) throws {
    let result = try Day3Solution.solveAll(input: input)
    #expect(result[0] == .int(expected))
}

@Test(arguments: [
    ("#...#\n.....\n.....\n.....\n#...#", 1),
    (".#...\n....#\n.....\n#....\n...#.", 1),
    ("..#..\n.....\n#...#\n.....\n..#..", 1),
    ("....#..\n.......\n#......\n.......\n......#\n.......\n..#....", 1),
    ("#..#..#\n.......\n.......\n#..#..#\n.......\n.......\n#..#..#", 6),
    ("..#....\n....#..\n.#....#\n...#...\n#....#.\n..#....\n....#..", 6),
    ("#.###\n.##.#\n##.##\n.#.#.\n.##.#", 5),
    (Array(repeating: "#######", count: 7).joined(separator: "\n"), 196),
    (".", 0),
    ("#", 0),
])
func test_day3_part2(input: String, expected: Int) throws {
    let result = try Day3Solution.solveAll(input: input)
    #expect(result.dropFirst().first == .int(expected))
}
