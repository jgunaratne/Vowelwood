import Foundation

public struct WordScore: Codable, Equatable, Sendable {
  public let word: String
  public let squares: [Square]
  public let points: Int
}

public struct PlayScore: Codable, Equatable, Sendable {
  /// The main word first, then the words it crosses.
  public let words: [WordScore]
  public let isBingo: Bool

  public var total: Int { words.reduce(isBingo ? Rules.bingoBonus : 0) { $0 + $1.points } }
}

public enum PlayError: Error, Equatable, Sendable {
  case notInLine
  case hasGap
  case mustCoverCenter
  case mustTouchTiles
  case needsTwoLetters
  case unknownWords([String])

  public var message: String {
    switch self {
    case .notInLine: "Keep tiles in one row or column"
    case .hasGap: "Fill the gap between tiles"
    case .mustCoverCenter: "The first word must cover the star"
    case .mustTouchTiles: "Connect to a tile on the board"
    case .needsTwoLetters: "Use at least two letters"
    case .unknownWords(let words):
      "\(words.formatted(.list(type: .and))) \(words.count == 1 ? "isn’t a word" : "aren’t words")"
    }
  }
}

public enum Rules {
  public static let rackSize = 7
  public static let bingoBonus = 50

  /// Checks a play and scores it. Pass nil for `isWord` to accept any spelling.
  public static func score(_ placements: [Placement], on board: Board, isWord: ((String) -> Bool)?)
    throws(PlayError)
    -> PlayScore
  {
    guard let first = placements.first else { throw .needsTwoLetters }
    let sameRow = placements.allSatisfy { $0.square.row == first.square.row }
    let sameColumn = placements.allSatisfy { $0.square.column == first.square.column }
    guard sameRow || sameColumn else { throw .notInLine }

    var full = board
    full.place(placements)
    let placed = Set(placements.map(\.square))

    // A single tile can make a word in either direction. Use the longer one.
    let isAcross: Bool
    if placements.count > 1 {
      isAcross = sameRow
    } else {
      isAcross =
        run(through: first.square, across: true, on: full).count
        >= run(through: first.square, across: false, on: full).count
    }

    let main = run(through: first.square, across: isAcross, on: full)
    guard placed.isSubset(of: main) else { throw .hasGap }
    if board.isEmpty {
      guard placed.contains(Board.center) else { throw .mustCoverCenter }
      guard main.count > 1 else { throw .needsTwoLetters }
    }

    let crosses = placements.sorted { $0.square.index < $1.square.index }
      .map { run(through: $0.square, across: !isAcross, on: full) }
      .filter { $0.count > 1 }
    guard board.isEmpty || main.count > placements.count || !crosses.isEmpty else {
      throw .mustTouchTiles
    }

    let runs = (main.count > 1 ? [main] : []) + crosses
    let scores = runs.map { score(run: $0, on: full, placed: placed) }
    if let isWord {
      let unknown = scores.map(\.word).filter { !isWord($0) }
      guard unknown.isEmpty else { throw .unknownWords(unknown) }
    }
    return PlayScore(words: scores, isBingo: placements.count == rackSize)
  }

  /// The unbroken line of tiles through a square.
  private static func run(through square: Square, across: Bool, on board: Board) -> [Square] {
    let rowStep = across ? 0 : 1
    let columnStep = across ? 1 : 0
    var row = square.row
    var column = square.column
    while board.tile(row: row - rowStep, column: column - columnStep) != nil {
      row -= rowStep
      column -= columnStep
    }
    var squares: [Square] = []
    while board.tile(row: row, column: column) != nil {
      squares.append(Square(row: row, column: column))
      row += rowStep
      column += columnStep
    }
    return squares
  }

  private static func score(run: [Square], on board: Board, placed: Set<Square>) -> WordScore {
    var word = ""
    var sum = 0
    var factor = 1
    for square in run {
      guard let tile = board[square] else { continue }
      word += tile.letter?.text ?? "?"
      // Premium squares only count on the turn they're covered.
      let premium = placed.contains(square) ? square.premium : nil
      sum += tile.points * (premium?.letterFactor ?? 1)
      factor *= premium?.wordFactor ?? 1
    }
    return WordScore(word: word, squares: run, points: sum * factor)
  }
}
