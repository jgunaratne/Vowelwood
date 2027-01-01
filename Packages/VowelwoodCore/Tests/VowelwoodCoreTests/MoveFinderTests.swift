import Foundation
import Testing

@testable import VowelwoodCore

struct MoveFinderTests {
  private let words = WordList.shared

  /// Plays whole games with the finder and checks each move with the rules.
  @Test func movesAreLegalAndScoredLikeTheRules() throws {
    let finder = MoveFinder(words: words, vocabulary: .full)
    var board = Board()
    var tiles = Tile.fullSet.filter { !$0.isBlank }.shuffled()
    for _ in 0..<12 {
      let rack = Array(tiles.suffix(7))
      let moves = finder.moves(on: board, rack: rack)
      for move in moves {
        let score = try Rules.score(move.placements, on: board, isWord: words.contains)
        #expect(score.total == move.score)
      }
      guard let best = moves.max(by: { $0.score < $1.score }) else { break }
      board.place(best.placements)
      let used = Set(best.placements.map(\.tile.id))
      tiles.removeAll { used.contains($0.id) }
    }
    #expect(!board.isEmpty)
  }

  @Test func findsEverySingleTilePlay() {
    var board = Board()
    board.place(place("CAT", at: "G8"))
    let found = Set(
      MoveFinder(words: words, vocabulary: .full).moves(on: board, rack: rack("S"))
        .map { $0.placements[0].square })
    let expected = (0..<225).map(Square.init(index:)).filter { square in
      guard board[square] == nil else { return false }
      let tile = Tile(id: 0, isBlank: false, letter: Letter("S"))
      return (try? Rules.score([Placement(square: square, tile: tile)], on: board, isWord: words.contains))
        != nil
    }
    #expect(found == Set(expected))
    #expect(!found.isEmpty)
  }

  @Test func usesBlanks() {
    let moves = MoveFinder(words: words, vocabulary: .everyday).moves(on: Board(), rack: rack("QU?Z"))
    #expect(moves.contains { $0.placements.compactMap { $0.tile.letter?.text }.joined() == "QUIZ" })
  }

  @Test(arguments: Level.allCases)
  func computerFinishesGames(level: Level) throws {
    var setup = GameSetup()
    setup.mode = .passAndPlay
    var game = Game(setup: setup)
    let computer = ComputerPlayer(level: level, words: words)
    for _ in 0..<200 where !game.isOver {
      switch computer.action(
        on: game.board, rack: game.players[game.current].rack, bagCount: game.bag.count)
      {
      case .play(let plays): try game.play(plays[0], isWord: words.contains)
      case .swap(let ids): try game.swap(ids)
      case .pass: game.pass()
      }
      let count =
        game.bag.count + game.board.tiles.compactMap { $0 }.count
        + game.players.reduce(0) { $0 + $1.rack.count }
      #expect(count == 100)
    }
    #expect(game.isOver)
  }
}
