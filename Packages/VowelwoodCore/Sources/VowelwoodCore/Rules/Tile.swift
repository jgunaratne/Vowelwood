import Foundation

/// A letter from A (0) to Z (25).
public struct Letter: RawRepresentable, Hashable, Codable, Sendable {
  public let rawValue: UInt8

  public static let all = (0..<26).map { Letter(rawValue: UInt8($0)) }
  private static let values = [
    1, 3, 3, 2, 1, 4, 2, 4, 1, 8, 5, 1, 3, 1, 1, 3, 10, 1, 1, 1, 1, 4, 4, 8, 4, 10,
  ]
  private static let counts = [
    9, 2, 2, 4, 12, 2, 3, 2, 9, 1, 1, 4, 2, 6, 8, 2, 1, 6, 4, 6, 4, 2, 2, 1, 2, 1,
  ]

  public init(rawValue: UInt8) {
    self.rawValue = rawValue
  }

  public init?(_ character: Character) {
    guard let ascii = character.uppercased().utf8.first, (65...90).contains(ascii) else {
      return nil
    }
    rawValue = ascii - 65
  }

  public var text: String { String(UnicodeScalar(rawValue + 65)) }
  public var points: Int { Self.values[Int(rawValue)] }
  /// How many tiles of this letter a full set has.
  public var count: Int { Self.counts[Int(rawValue)] }
}

public struct Tile: Identifiable, Hashable, Codable, Sendable {
  public let id: Int
  public let isBlank: Bool
  /// Nil for a blank that isn't on the board yet.
  public var letter: Letter?

  public init(id: Int, isBlank: Bool, letter: Letter? = nil) {
    self.id = id
    self.isBlank = isBlank
    self.letter = letter
  }

  public var points: Int { isBlank ? 0 : (letter?.points ?? 0) }

  /// The 100 tiles of a full set: 98 letters and 2 blanks.
  public static let fullSet: [Tile] = {
    var letters: [Letter?] = Letter.all.flatMap { Array(repeating: $0, count: $0.count) }
    letters += [nil, nil]
    return letters.enumerated().map { Tile(id: $0.offset, isBlank: $0.element == nil, letter: $0.element) }
  }()
}
