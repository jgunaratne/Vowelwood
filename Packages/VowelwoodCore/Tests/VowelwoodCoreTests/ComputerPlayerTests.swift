import Foundation
import Testing

@testable import VowelwoodCore

struct ComputerPlayerTests {
  /// The average final score over a few games between two equal computers.
  private func averageScore(_ level: Level) throws -> Double {
    let words = WordList.shared
    let computer = ComputerPlayer(level: level, words: words)
    let gameCount = 12
    var total = 0
    for _ in 0..<gameCount {
      var game = Game(setup: GameSetup())
      while !game.isOver {
        switch computer.action(
          on: game.board, rack: game.players[game.current].rack, bagCount: game.bag.count)
        {
        case .play(let plays): try game.play(plays[0], isWord: words.contains)
        case .swap(let tiles): try game.swap(tiles)
        case .pass: game.pass()
        }
      }
      total += game.players.reduce(0) { $0 + $1.score }
    }
    return Double(total) / Double(gameCount * 2)
  }

  /// Medium should feel like a casual player, and Easy like a beginner.
  @Test func levelsAreFarApart() throws {
    let easy = try averageScore(.easy)
    let medium = try averageScore(.medium)
    let hard = try averageScore(.hard)
    #expect((60...140).contains(easy))
    #expect((140...205).contains(medium))
    #expect(hard > 320)
  }
}
