import Foundation

/// A protocol that defines a type that can be initialized from a single character symbol.
/// This protocol is useful for creating grid cell types that can be represented by a single
/// character in a text-based grid representation.
///
/// Example:
/// ```
/// enum SomeCellType: Character, GridCell {
///    case empty = "."
///    case filled = "#"
/// }
/// ```
protocol GridCell {
    init?(symbol: Character)
}

extension GridCell where Self: RawRepresentable, RawValue == Character {
    init?(symbol: Character) { self.init(rawValue: symbol) }
}

/// A generic 2D grid data structure that holds values of type T. The grid is
/// represented as a flat array of cells, and provides methods for accessing and
/// manipulating the grid's contents.
///
/// The origin (0, 0) is at the top-left corner of the grid, with x increasing to the
/// right and y increasing downward.
struct Grid<T> {
    let width: Int
    let height: Int
    var cells: [T]

    init(width: Int, height: Int, defaultValue: T) {
        self.width = width
        self.height = height
        self.cells = Array(repeating: defaultValue, count: width * height)
    }

    subscript(x: Int, y: Int) -> T {
        get { cells[y * width + x] }
        set { cells[y * width + x] = newValue }
    }

}

extension Grid where T: GridCell {
    /// Initializes a grid by parsing a string representation of the grid.
    /// Each line in the string represents a row in the grid, and each character in the
    /// line represents a cell in that row. The grid is constructed by mapping each character
    /// to a cell of type T using the `GridCell` protocol.
    /// - Parameter text: A string representation of the grid, where each line corresponds to a row
    ///   and each character corresponds to a cell in that row.
    /// - Throws: An `AocError` if the grid is empty, if any row has a different number of columns than the first row,
    ///   or if any character cannot be mapped to a cell of type T.
    ///
    /// Example:
    /// ```
    /// let gridText = """
    /// .#.
    /// #..
    /// ..#
    /// """
    ///
    /// enum SomeCellType: Character, GridCell {
    ///    case empty = "."
    ///    case filled = "#"
    /// }
    ///
    /// let grid = try Grid<SomeCellType>(parsing: gridText)
    /// ```
    init(parsing text: some StringProtocol) throws {
        let rows = text.lines
        guard let first = rows.first else {
            throw AocError(description: "grid is empty")
        }

        var cells: [T] = []
        for (y, row) in rows.enumerated() {
            guard row.count == first.count else {
                throw AocError(
                    description: "row \(y + 1): expected \(first.count) columns, got \(row.count)")
            }
            for (x, symbol) in row.enumerated() {
                guard let cell = T(symbol: symbol) else {
                    throw AocError(
                        description:
                            "row \(y + 1), column \(x + 1): unknown symbol \(symbol.debugDescription)"
                    )
                }
                cells.append(cell)
            }
        }

        self.width = first.count
        self.height = rows.count
        self.cells = cells
    }
}

/// A single point within a 2D grid, represented by its x and y coordinates.
struct Point: Hashable, CustomStringConvertible {
    var x: Int, y: Int

    init(x: Int, y: Int) {
        self.x = x
        self.y = y
    }

    init(_ x: Int, _ y: Int) {
        self.init(x: x, y: y)
    }

    static func + (a: Point, b: Point) -> Point {
        Point(x: a.x + b.x, y: a.y + b.y)
    }

    func manhattan(to other: Point) -> Int {
        abs(x - other.x) + abs(y - other.y)
    }

    var description: String {
        "\(x),\(y)"
    }
}

enum Direction: CaseIterable {
    case up, down, left, right

    var offset: Point {
        switch self {
        case .up: Point(x: 0, y: -1)
        case .down: Point(x: 0, y: 1)
        case .left: Point(x: -1, y: 0)
        case .right: Point(x: 1, y: 0)
        }
    }

    var turnedLeft: Direction {
        switch self {
        case .up: .left
        case .down: .right
        case .left: .down
        case .right: .up
        }
    }

    var turnedRight: Direction {
        switch self {
        case .up: .right
        case .down: .left
        case .left: .up
        case .right: .down
        }
    }
}

extension Grid {
    func contains(_ p: Point) -> Bool {
        p.x >= 0 && p.x < width && p.y >= 0 && p.y < height
    }

    subscript(p: Point) -> T {
        get { self[p.x, p.y] }
        set { self[p.x, p.y] = newValue }
    }

    subscript(safe p: Point) -> T? {
        if contains(p) { self[p] } else { nil }
    }

    // Returns an array of all points in the grid, in row-major order (top to bottom, left to right).
    // - Returns: An array of all points in the grid.
    var points: [Point] {
        (0..<height).flatMap { y in
            (0..<width).map { x in Point(x: x, y: y) }
        }
    }

    // Returns the neighboring points of a given point in the grid, optionally including diagonal neighbors.
    // - Parameter p: The point for which to find neighbors.
    // - Parameter diagonals: A boolean indicating whether to include diagonal neighbors (default is false
    // - Returns: An array of neighboring points that are within the bounds of the grid.
    // - Note: The function filters out neighbors that are outside the grid boundaries.
    func neighbors(of p: Point, diagonals: Bool = false) -> [Point] {
        let offsets: [Point] =
            diagonals
            ? Direction.allCases.map(\.offset)
                + [Point(x: -1, y: -1), Point(x: 1, y: -1), Point(x: -1, y: 1), Point(x: 1, y: 1)]
            : Direction.allCases.map(\.offset)

        return offsets.map { p + $0 }.filter(contains)
    }
}

extension Grid where T: Equatable {
    /// Returns the first point in the grid that contains the specified cell value,
    /// or nil if not found
    func firstPoint(of cell: T) -> Point? {
        points.first { self[$0] == cell }
    }
}

extension Grid {
    /// Returns a new grid with the same dimensions, but with the values transformed
    /// by the given closure
    ///
    /// - Parameter transform: A closure that takes a value of type T and returns a value of type U
    /// - Returns: A new grid with the same dimensions
    ///
    /// Example:
    /// ```
    /// let originalGrid = Grid(width: 3, height: 3, defaultValue: 0)
    /// let newGrid = originalGrid.map { $0 + 1 }
    /// ```
    ///
    /// ```
    /// [000]        [111]
    /// [000]  --->  [111]
    /// [000]        [111]
    /// ```
    func map<U>(_ transform: (T) -> U) -> Grid<U> {
        // create a new grid with the same dimensions, but with the new type
        var newGrid = Grid<U>(width: width, height: height, defaultValue: transform(cells[0]))

        // for each point in the grid, apply the transform to the value at that point
        for p in points {
            newGrid[p] = transform(self[p])
        }

        // return the new grid with the transformed values
        return newGrid
    }

    /// Performs a flood fill algorithm starting from the specified point, and returns a set of all
    /// points that are connected to the starting point and satisfy the given predicate.
    ///
    /// - Parameter start: The starting point for the flood fill algorithm.
    /// - Parameter include: A closure that takes a value of type T and returns a Bool
    ///   indicating whether the point should be included in the result set.
    /// - Returns: A set of points that are connected to the starting point and satisfy the predicate.
    ///
    /// Example:
    /// ```
    /// let grid = Grid(width: 5, height: 5, defaultValue: 0)
    /// grid[Point(x: 2, y: 2)] = 1
    /// grid[Point(x: 2, y: 3)] = 1
    /// let filledPoints = grid.floodFill(from: Point(x: 2, y: 2)) { $0 == 1 }
    /// ```
    ///
    /// ```
    /// [00000]        [     ]
    /// [00000]        [     ]
    /// [00100]  --->  [  P  ]
    /// [00100]        [  P  ]
    /// [00000]        [     ]
    /// ```
    func floodFill(from start: Point, where include: (T) -> Bool) -> Set<Point> {
        // the grid must contain the specified point

        guard contains(start) && include(self[start]) else { return [] }

        var filled: Set<Point> = [start]
        var toCheck: [Point] = [start]

        while let p = toCheck.popLast() {

            // check all neighbors of p for grid cells
            // which pass the predicate, then add them to the list of
            // cells to check neighbors of
            for neighbor in neighbors(of: p) {
                if !filled.contains(neighbor) && include(self[neighbor]) {
                    filled.insert(neighbor)
                    toCheck.append(neighbor)
                }
            }
        }

        return filled
    }

    /// Returns a new grid that is rotated 90 degrees clockwise from the original grid.
    ///
    /// - Returns: A new grid that is rotated 90 degrees clockwise.
    ///
    /// Example:
    /// ```
    /// let originalGrid = Grid(width: 3, height: 2, defaultValue: 0)
    /// for y in 0..<2 {
    ///    for x in 0..<3 {
    ///       originalGrid[Point(x: x, y: y)] = x + y * 3 + 1
    ///    }
    /// }
    /// let rotatedGrid = originalGrid.rotatedClockwise()
    /// ```
    func rotatedClockwise() -> Grid<T> {
        // create a new grid with the width and height swapped, since
        // rotating swaps rows and columns
        var newGrid = Grid<T>(width: height, height: width, defaultValue: cells[0])

        // for each point in the grid, rotate it 90 degrees
        for p in points {
            let newPoint = Point(x: height - 1 - p.y, y: p.x)
            newGrid[newPoint] = self[p]
        }

        // return the new rotated grid
        return newGrid
    }

    // Returns a new grid that is the transpose of the original grid, where rows become
    // columns and columns become rows.
    //
    // - Returns: A new grid that is the transpose of the original grid.
    //
    // Example:
    // ```
    // let originalGrid = Grid(width: 3, height: 2, defaultValue: 0)
    // for y in 0..<2 {
    //   for x in 0..<3 {
    //     originalGrid[Point(x: x, y: y)] = x + y * 3 + 1
    //   }
    // }
    // let transposedGrid = originalGrid.transposed()
    func transposed() -> Grid<T> {
        // create a new grid with the width and height swapped, since
        // transposing swaps rows and columns
        var newGrid = Grid<T>(width: height, height: width, defaultValue: cells[0])

        // for each point in the original grid, swap the x and y coordinates
        // and assign the value to the new grid
        for p in points {
            let newPoint = Point(x: p.y, y: p.x)
            newGrid[newPoint] = self[p]
        }

        // return the new transposed grid
        return newGrid
    }
}

extension Grid {
    var center: Point { Point(x: width / 2, y: height / 2) }
}

extension Grid {
    func orientations(reflection: Bool = false) -> [Grid<T>] {
        var result: [Grid<T>] = []

        var current = self
        for _ in 0..<4 {
            result.append(current)
            current = current.rotatedClockwise()
        }

        if reflection {
            current = transposed()
            for _ in 0..<4 {
                result.append(current)
                current = current.rotatedClockwise()
            }
        }

        return result
    }

    func translated(_ offset: Point, fill: T) -> Grid<T> {
        var newGrid = Grid<T>(
            width: width,
            height: height,
            defaultValue: fill
        )
    
        for p in points {
            let destination = p + offset
            if newGrid.contains(destination) {
                newGrid[destination] = self[p]
            }
        }
    
        return newGrid
    }
}

extension Point {
    func midpoint(to other: Point) -> Point {
        Point(x: (x + other.x) / 2, y: (y + other.y) / 2)
    }

    static func - (a: Point, b: Point) -> Point {
        Point(x: a.x - b.x, y: a.y - b.y)
    }
}
