import Foundation

public struct Move: Sendable {
  public let placements: [Placement]
  public let score: Int
}

/// Finds every legal play for a rack.
///
/// Each row (and each column, by turning the board) is searched from its "anchors": empty squares next to a
/// tile. Words grow left from the anchor and then right, following the word graph, so only real words are
/// ever tried.
public struct MoveFinder {
  private static let size = Board.size
  private static let anyLetter: UInt32 = (1 << 26) - 1

  private struct Cell {
    /// 255 when empty.
    var letter: UInt8 = 255
    var points = 0
    /// Letters that also make a word in the other direction.
    var allowed = MoveFinder.anyLetter
    /// Points of the tiles in the other direction, or nil if there are none.
    var crossPoints: Int?
    var letterFactor = 1
    var wordFactor = 1
    var isAnchor = false

    var isEmpty: Bool { letter == 255 }
  }

  private struct Step {
    var letter: UInt8
    var isBlank: Bool
  }

  public let words: WordList
  public let vocabulary: WordList.Vocabulary

  public init(words: WordList, vocabulary: WordList.Vocabulary) {
    self.words = words
    self.vocabulary = vocabulary
  }

  public func moves(on board: Board, rack: [Tile]) -> [Move] {
    var moves: [Move] = []
    for isAcross in [true, false] {
      let grid = makeGrid(board, isAcross: isAcross)
      for line in 0..<Self.size {
        var search = LineSearch(finder: self, cells: grid[line], rack: rack)
        search.run()
        moves += search.found.map { found in
          Move(
            placements: placements(found, line: line, isAcross: isAcross, rack: rack),
            score: found.score)
        }
      }
    }
    return moves
  }

  private func makeGrid(_ board: Board, isAcross: Bool) -> [[Cell]] {
    func tile(_ line: Int, _ position: Int) -> Tile? {
      isAcross ? board.tile(row: line, column: position) : board.tile(row: position, column: line)
    }

    var grid = Array(repeating: Array(repeating: Cell(), count: Self.size), count: Self.size)
    for line in 0..<Self.size {
      for position in 0..<Self.size {
        var cell = Cell()
        if let tile = tile(line, position) {
          cell.letter = tile.letter?.rawValue ?? 255
          cell.points = tile.points
          grid[line][position] = cell
          continue
        }

        let square =
          isAcross ? Square(row: line, column: position) : Square(row: position, column: line)
        cell.letterFactor = square.premium?.letterFactor ?? 1
        cell.wordFactor = square.premium?.wordFactor ?? 1

        var before: [Tile] = []
        var other = line - 1
        while let tile = tile(other, position) {
          before.insert(tile, at: 0)
          other -= 1
        }
        var after: [Tile] = []
        other = line + 1
        while let tile = tile(other, position) {
          after.append(tile)
          other += 1
        }
        if !before.isEmpty || !after.isEmpty {
          cell.crossPoints = (before + after).reduce(0) { $0 + $1.points }
          cell.allowed = allowedLetters(
            before: before.compactMap { $0.letter?.rawValue },
            after: after.compactMap { $0.letter?.rawValue })
        }
        cell.isAnchor =
          cell.crossPoints != nil || tile(line, position - 1) != nil
          || tile(line, position + 1) != nil || (board.isEmpty && square == Board.center)
        grid[line][position] = cell
      }
    }
    return grid
  }

  private func allowedLetters(before: [UInt8], after: [UInt8]) -> UInt32 {
    var group = words.root
    if !before.isEmpty {
      guard let edge = words.lastEdge(spelling: before) else { return 0 }
      group = edge.next
    }
    var allowed: UInt32 = 0
    words.forEachEdge(at: group) { edge in
      var last: WordList.Edge? = edge
      for letter in after {
        last = last.flatMap { words.edge(at: $0.next, letter: letter) }
      }
      if let last, words.allows(last, in: vocabulary) {
        allowed |= 1 << UInt32(edge.letter)
      }
    }
    return allowed
  }

  private func placements(_ found: LineSearch.Found, line: Int, isAcross: Bool, rack: [Tile])
    -> [Placement]
  {
    var rack = rack
    return found.steps.map { position, step in
      let index = rack.firstIndex {
        step.isBlank ? $0.isBlank : (!$0.isBlank && $0.letter?.rawValue == step.letter)
      }
      // The search only uses tiles that are in the rack.
      var tile = rack.remove(at: index!)
      tile.letter = Letter(rawValue: step.letter)
      let square =
        isAcross ? Square(row: line, column: position) : Square(row: position, column: line)
      return Placement(square: square, tile: tile)
    }
  }

  /// The search of one row or column.
  private struct LineSearch {
    struct Found {
      let steps: [(position: Int, step: Step)]
      let score: Int
    }

    let finder: MoveFinder
    let cells: [Cell]
    var counts = [Int](repeating: 0, count: 26)
    var blanks = 0
    var word: [Step] = []
    var found: [Found] = []

    init(finder: MoveFinder, cells: [Cell], rack: [Tile]) {
      self.finder = finder
      self.cells = cells
      for tile in rack {
        if tile.isBlank {
          blanks += 1
        } else if let letter = tile.letter {
          counts[Int(letter.rawValue)] += 1
        }
      }
    }

    mutating func run() {
      let root = finder.words.root
      for anchor in cells.indices where cells[anchor].isAnchor {
        word = []
        if anchor > 0, !cells[anchor - 1].isEmpty {
          // The word has to start with the tiles already to the left.
          var start = anchor - 1
          while start > 0, !cells[start - 1].isEmpty { start -= 1 }
          let prefix = cells[start..<anchor].map(\.letter)
          guard let edge = finder.words.lastEdge(spelling: prefix) else { continue }
          word = prefix.map { Step(letter: $0, isBlank: false) }
          extendRight(group: edge.next, last: edge, position: anchor, anchor: anchor)
        } else {
          // Stop before the previous anchor, which covers words that reach it.
          var limit = 0
          while anchor - limit > 0, cells[anchor - limit - 1].isEmpty,
            !cells[anchor - limit - 1].isAnchor
          {
            limit += 1
          }
          extendLeft(group: root, last: nil, limit: limit, anchor: anchor)
        }
      }
    }

    private mutating func extendLeft(group: Int, last: WordList.Edge?, limit: Int, anchor: Int) {
      extendRight(group: group, last: last, position: anchor, anchor: anchor)
      guard limit > 0 else { return }
      for edge in edges(at: group) {
        use(edge.letter) { search in
          search.extendLeft(group: edge.next, last: edge, limit: limit - 1, anchor: anchor)
        }
      }
    }

    private mutating func extendRight(
      group: Int, last: WordList.Edge?, position: Int, anchor: Int
    ) {
      let isFree = position == cells.count || cells[position].isEmpty
      if isFree, position > anchor, let last, finder.words.allows(last, in: finder.vocabulary) {
        record(end: position)
      }
      guard position < cells.count else { return }

      if isFree {
        for edge in edges(at: group)
        where cells[position].allowed & (1 << UInt32(edge.letter)) != 0 {
          use(edge.letter) { search in
            search.extendRight(group: edge.next, last: edge, position: position + 1, anchor: anchor)
          }
        }
      } else if let edge = finder.words.edge(at: group, letter: cells[position].letter) {
        word.append(Step(letter: edge.letter, isBlank: false))
        extendRight(group: edge.next, last: edge, position: position + 1, anchor: anchor)
        word.removeLast()
      }
    }

    private func edges(at group: Int) -> [WordList.Edge] {
      var edges: [WordList.Edge] = []
      finder.words.forEachEdge(at: group) { edges.append($0) }
      return edges
    }

    /// Tries a letter from the rack, then a blank standing in for it.
    private mutating func use(_ letter: UInt8, _ body: (inout LineSearch) -> Void) {
      if counts[Int(letter)] > 0 {
        counts[Int(letter)] -= 1
        word.append(Step(letter: letter, isBlank: false))
        body(&self)
        word.removeLast()
        counts[Int(letter)] += 1
      }
      if blanks > 0 {
        blanks -= 1
        word.append(Step(letter: letter, isBlank: true))
        body(&self)
        word.removeLast()
        blanks += 1
      }
    }

    private mutating func record(end: Int) {
      let start = end - word.count
      var steps: [(position: Int, step: Step)] = []
      var sum = 0
      var factor = 1
      var crosses = 0
      for (offset, step) in word.enumerated() {
        let cell = cells[start + offset]
        guard cell.isEmpty else {
          sum += cell.points
          continue
        }
        steps.append((start + offset, step))
        let points = step.isBlank ? 0 : Letter(rawValue: step.letter).points * cell.letterFactor
        sum += points
        factor *= cell.wordFactor
        if let crossPoints = cell.crossPoints {
          crosses += (crossPoints + points) * cell.wordFactor
        }
      }
      guard word.count > 1 else { return }
      let bonus = steps.count == Rules.rackSize ? Rules.bingoBonus : 0
      found.append(Found(steps: steps, score: sum * factor + crosses + bonus))
    }
  }
}
