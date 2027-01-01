import Foundation
import Testing

@testable import VowelwoodCore

struct GameTests {
  private let words = WordList.shared

  @Test func goingOutTakesTheOthersTiles() throws {
    var game = Game(setup: GameSetup(), bag: bag("DANCINGQQQQQQQ"))
    #expect(game.bag.isEmpty)
    let tiles = game.players[0].rack.sorted { $0.id < $1.id }
    let placements = tiles.enumerated().map {
      Placement(square: Square(row: 7, column: 3 + $0.offset), tile: $0.element)
    }
    let score = try game.play(placements, isWord: words.contains)
    #expect(game.isOver)
    #expect(game.players[0].score == score.total + 70)
    #expect(game.players[1].score == -70)
    #expect(game.winners == [0])
  }

  @Test func passingTwiceEachEndsTheGame() {
    var game = Game(setup: GameSetup())
    for _ in 0..<3 { game.pass() }
    #expect(!game.isOver)
    game.pass()
    #expect(game.isOver)
  }

  @Test func swappingKeepsSevenTiles() throws {
    var game = Game(setup: GameSetup())
    let old = game.players[0].rack
    try game.swap(Set(old.prefix(3).map(\.id)))
    #expect(game.players[0].rack.count == 7)
    #expect(game.bag.count == 86)
    #expect(game.current == 1)
  }

  @Test func overtimeCostsPoints() {
    var setup = GameSetup()
    setup.clockMinutes = 10
    var game = Game(setup: setup, bag: bag("AAAAAAAEEEEEEE"))
    for _ in 0..<661 { game.tick() }
    for _ in 0..<4 { game.pass() }
    #expect(game.players[0].score == -7 - 20)
    #expect(game.players[1].score == -7)
  }

  @Test func savesAndLoads() throws {
    var game = Game(setup: GameSetup())
    game.pass()
    let copy = try JSONDecoder().decode(Game.self, from: JSONEncoder().encode(game))
    #expect(copy == game)
  }

  @Test func movesTilesInTheRack() {
    var game = Game(setup: GameSetup())
    let ids = game.players[0].rack.map(\.id)
    game.moveTile(ids[0], before: nil, in: 0)
    #expect(game.players[0].rack.map(\.id) == Array(ids.dropFirst()) + [ids[0]])
    game.moveTile(ids[0], before: ids[1], in: 0)
    #expect(game.players[0].rack.map(\.id) == ids)
  }
}
