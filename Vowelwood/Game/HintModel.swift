import Observation
import VowelwoodCore

/// Looks for plays to suggest, and steps through the best few.
@MainActor
@Observable
final class HintModel {
  enum State: Equatable {
    case none
    case searching
    case notFound
    case showing(Hint)
  }

  private(set) var state = State.none
  private var hints: [Hint] = []
  private var search: Task<Void, Never>?
  private let words: WordList

  init(words: WordList) {
    self.words = words
  }

  var current: Hint? {
    if case .showing(let hint) = state { hint } else { nil }
  }

  /// Shows the next suggestion, after looking for some if there are none yet.
  func showNext(on board: Board, rack: [Tile], isWord: ((String) -> Bool)?) {
    guard state != .searching else { return }
    if let current, let index = hints.firstIndex(of: current) {
      state = .showing(hints[(index + 1) % hints.count])
      return
    }

    state = .searching
    let words = words
    search = Task {
      let moves = await Task.detached(priority: .userInitiated) {
        HintFinder.moves(on: board, rack: rack, words: words)
      }.value
      guard !Task.isCancelled else { return }
      hints = HintFinder.hints(from: moves, on: board, isWord: isWord)
      state = hints.first.map { .showing($0) } ?? .notFound
    }
  }

  func clear() {
    search?.cancel()
    hints = []
    state = .none
  }
}
