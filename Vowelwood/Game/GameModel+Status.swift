import Foundation
import VowelwoodCore

extension GameModel {
  struct Status: Equatable {
    enum Tone { case normal, good, problem }

    let text: String
    var tone = Tone.normal
  }

  /// The line of help next to a player's rack.
  func status(for player: Int) -> Status {
    if game.isOver { return Status(text: "Game over") }
    guard player == game.current else {
      if isThinking, let last = lastTurnText { return Status(text: "\(last). Computer is thinking…") }
      return Status(text: "Waiting for \(currentPlayer.name)")
    }
    if let swapSelection {
      return Status(text: swapSelection.isEmpty ? "Choose tiles to swap" : "These go back in the bag")
    }
    switch preview {
    case .valid(let score):
      let bingo = score.isBingo ? "Bingo! " : ""
      let words = score.words.map(\.word).joined(separator: " + ")
      return Status(text: "\(bingo)\(words) for \(score.total) points", tone: .good)
    case .invalid(let error):
      return Status(text: error.message, tone: .problem)
    case .none:
      switch hints.state {
      case .searching: return Status(text: "Looking for a word…")
      case .notFound: return Status(text: "No words found. Try swapping tiles.")
      case .showing(let hint):
        return Status(text: "Try \(hint.word) for \(hint.points). Tap it to place it.")
      case .none: break
      }
      if selectedTile != nil { return Status(text: "Now tap a square") }
      return Status(text: lastTurnText ?? "Tap or drag tiles to the board")
    }
  }

  private var lastTurnText: String? {
    game.turns.last.map { "\(game.players[$0.player].name) \(describe($0))" }
  }

  /// For example "played QUIZ for 48".
  func describe(_ turn: Turn) -> String {
    switch turn.action {
    case .played(let score, _): "played \(score.words.first?.word ?? "") for \(score.total)"
    case .swapped(let count): "swapped \(count) \(count == 1 ? "tile" : "tiles")"
    case .passed: "passed"
    }
  }
}
