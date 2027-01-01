import Foundation

public enum Premium: Sendable {
  case doubleLetter, tripleLetter, doubleWord, tripleWord

  public var letterFactor: Int {
    switch self {
    case .doubleLetter: 2
    case .tripleLetter: 3
    default: 1
    }
  }

  public var wordFactor: Int {
    switch self {
    case .doubleWord: 2
    case .tripleWord: 3
    default: 1
    }
  }

  public var label: String {
    switch self {
    case .doubleLetter: "DL"
    case .tripleLetter: "TL"
    case .doubleWord: "DW"
    case .tripleWord: "TW"
    }
  }

  public var name: String {
    switch self {
    case .doubleLetter: "double letter"
    case .tripleLetter: "triple letter"
    case .doubleWord: "double word"
    case .tripleWord: "triple word"
    }
  }
}

/// A square on the board, counted from the top left, row by row.
public struct Square: Hashable, Codable, Sendable {
  public let index: Int

  public init(index: Int) {
    self.index = index
  }

  public init(row: Int, column: Int) {
    index = row * Board.size + column
  }

  public var row: Int { index / Board.size }
  public var column: Int { index % Board.size }
  /// For example "H8".
  public var name: String { String(UnicodeScalar(UInt8(65 + column))) + "\(row + 1)" }
  public var premium: Premium? { Board.premiums[index] }
}

public struct Placement: Hashable, Codable, Sendable {
  public var square: Square
  public var tile: Tile

  public init(square: Square, tile: Tile) {
    self.square = square
    self.tile = tile
  }
}

public struct Board: Codable, Equatable, Sendable {
  public static let size = 15
  public static let center = Square(row: 7, column: 7)

  public static let premiums: [Premium?] = {
    let rows = [
      "T..d...T...d..T",
      ".D...t...t...D.",
      "..D...d.d...D..",
      "d..D...d...D..d",
      "....D.....D....",
      ".t...t...t...t.",
      "..d...d.d...d..",
      "T..d...D...d..T",
    ]
    let all = rows + rows.dropLast().reversed()
    return all.joined().map { character in
      switch character {
      case "T": .tripleWord
      case "D": .doubleWord
      case "t": .tripleLetter
      case "d": .doubleLetter
      default: nil
      }
    }
  }()

  public private(set) var tiles: [Tile?] = Array(repeating: nil, count: size * size)

  public var isEmpty: Bool { tiles.allSatisfy { $0 == nil } }

  public subscript(square: Square) -> Tile? { tiles[square.index] }

  /// The tile at a row and column, or nil if it's empty or off the board.
  public func tile(row: Int, column: Int) -> Tile? {
    guard (0..<Self.size).contains(row), (0..<Self.size).contains(column) else { return nil }
    return tiles[row * Self.size + column]
  }

  public mutating func place(_ placements: [Placement]) {
    for placement in placements {
      tiles[placement.square.index] = placement.tile
    }
  }
}
