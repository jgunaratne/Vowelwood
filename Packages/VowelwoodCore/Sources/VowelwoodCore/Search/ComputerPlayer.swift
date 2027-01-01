import Foundation

public enum Level: String, Codable, CaseIterable, Identifiable, Sendable {
  case easy, medium, hard

  public var id: Self { self }
  public var name: String { rawValue.capitalized }

  public var summary: String {
    switch self {
    case .easy: "Short, simple words. Good for learning."
    case .medium: "Everyday words, and scores like a casual player."
    case .hard: "The whole dictionary, and the best play it can find."
    }
  }
}

public enum ComputerAction: Sendable {
  /// Plays to try, favorite first. The chosen dictionary may refuse some.
  case play([[Placement]])
  case swap(Set<Int>)
  case pass
}

public struct ComputerPlayer: Sendable {
  public let level: Level
  public let words: WordList

  public init(level: Level, words: WordList) {
    self.level = level
    self.words = words
  }

  public func action(on board: Board, rack: [Tile], bagCount: Int) -> ComputerAction {
    let finder = MoveFinder(words: words, vocabulary: vocabulary)
    let moves = finder.moves(on: board, rack: rack)
    if !moves.isEmpty {
      return .play(ranked(moves, rack: rack, bagCount: bagCount).map(\.placements))
    }
    if bagCount >= Rules.rackSize {
      return .swap(Set(rack.filter { !$0.isBlank }.map(\.id)))
    }
    return .pass
  }

  private var vocabulary: WordList.Vocabulary {
    switch level {
    case .easy: .basic
    case .medium: .everyday
    case .hard: .full
    }
  }

  private func ranked(_ moves: [Move], rack: [Tile], bagCount: Int) -> [Move] {
    switch level {
    case .easy:
      return ranked(moves, near: .random(in: 3...7), maxTiles: 4)
    case .medium:
      return ranked(moves, near: .random(in: 7...13), maxTiles: 5)
    case .hard:
      return moves.map { (move: $0, value: value($0, rack, bagCount)) }
        .sorted { $0.value > $1.value }
        .map(\.move)
    }
  }

  /// Plays like a person: aims for an ordinary score, whatever else is possible.
  private func ranked(_ moves: [Move], near target: Int, maxTiles: Int) -> [Move] {
    let short = moves.filter { $0.placements.count <= maxTiles }
    return (short.isEmpty ? moves : short).shuffled()
      .sorted { abs($0.score - target) < abs($1.score - target) }
  }

  /// The score plus what the tiles left over are worth next turn.
  private func value(_ move: Move, _ rack: [Tile], _ bagCount: Int) -> Double {
    guard bagCount > 0 else { return Double(move.score) }
    let used = Set(move.placements.map(\.tile.id))
    let kept = rack.filter { !used.contains($0.id) }
    var value = Double(move.score)
    var seen: Set<Letter> = []
    for tile in kept {
      guard let letter = tile.letter, !tile.isBlank else {
        value += 20
        continue
      }
      if !seen.insert(letter).inserted { value -= 3 }
      if letter.text == "S" { value += 7 }
      if letter.text == "Q" { value -= 6 }
    }
    let vowels = kept.filter { "AEIOU".contains($0.letter?.text ?? "-") }.count
    return value - Double(abs(vowels * 2 - kept.count))
  }
}
