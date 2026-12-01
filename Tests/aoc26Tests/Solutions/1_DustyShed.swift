import Testing
import Foundation
@testable import aoc26

@Test func test_day1() async throws {
    let tdata = """
        57
        57
        55
        57
        76
        78
        57
        45
        43
        78
        43
        76
        43
        78
        57
        45
        57
        76
        43
        43
        76
        """

    let data = tdata.data(using: .utf8)!
    let results = try Day1Solution.solveAll(input: data)

    #expect(results == [.int(186276), .int(193050)])
}
