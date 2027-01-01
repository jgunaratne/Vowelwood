import Foundation

/// A play the game suggests, shown as see-through tiles.
public struct Hint: Equatable, Sendable {
  public let placements: [Placement]
  public let word: String
  public let points: Int
}

public enum HintFinder {
  /// How many different words the button steps through.
  private static let count = 3

  /// Every play, best first: everyday words, or any word if there are none.
  public static func moves(on board: Board, rack: [Tile], words: WordList) -> [Move] {
    for vocabulary in [WordList.Vocabulary.everyday, .full] {
      let moves = MoveFinder(words: words, vocabulary: vocabulary).moves(on: board, rack: rack)
      if !moves.isEmpty { return moves.sorted { $0.score > $1.score } }
    }
    return []
  }

  /// The best few plays that the chosen dictionary accepts, each with a different word.
  public static func hints(from moves: [Move], on board: Board, isWord: ((String) -> Bool)?) -> [Hint] {
    var hints: [Hint] = []
    for move in moves {
      guard let score = try? Rules.score(move.placements, on: board, isWord: isWord),
        let word = score.words.first?.word, !hints.contains(where: { $0.word == word })
      else { continue }
      hints.append(Hint(placements: move.placements, word: word, points: score.total))
      if hints.count == count { break }
    }
    return hints
  }
}
