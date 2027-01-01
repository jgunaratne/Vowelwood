import Foundation
import SwiftUI
import Testing
import VowelwoodCore

@testable import Vowelwood

@MainActor
struct GameModelTests {
  private let settings: GameSettings

  init() throws {
    settings = GameSettings(defaults: try #require(UserDefaults(suiteName: UUID().uuidString)))
    settings.playsSounds = false
  }

  /// A game where the first rack is `letters`; "?" is a blank.
  private func makeModel(_ letters: String, configure: (inout GameSetup) -> Void = { _ in }) -> GameModel {
    var setup = GameSetup()
    configure(&setup)
    var rest = Tile.fullSet
    let rack = letters.compactMap { character in
      rest.firstIndex { $0.letter == Letter(character) }.map { rest.remove(at: $0) }
    }
    let model = GameModel(
      settings: settings, game: Game(setup: setup, bag: rest + rack.reversed()), computerPause: .zero)
    model.dismissPrompt()
    return model
  }

  private func place(_ word: String, on model: GameModel, row: Int = 7, column: Int = 7) throws {
    for (offset, character) in word.enumerated() {
      let tile = try #require(model.rack(of: model.game.current).first { $0.letter == Letter(character) })
      model.place(tile.id, on: Square(row: row, column: column + offset))
    }
  }

  private func wait(until condition: () -> Bool) async throws {
    for _ in 0..<500 where !condition() {
      try await Task.sleep(for: .milliseconds(20))
    }
    #expect(condition())
  }

  @Test func playingAWordScoresAndEndsTheTurn() throws {
    let model = makeModel("PAWEJUO")
    try place("PAW", on: model)
    #expect(model.canPlay)
    model.play()
    #expect(model.game.players[0].score == 16)
    #expect(model.game.current == 1)
    #expect(model.pending.isEmpty)
  }

  @Test func unknownWordsCannotBePlayed() throws {
    let model = makeModel("PAWEJUO")
    try place("WJ", on: model)
    #expect(model.preview == .invalid(.unknownWords(["WJ"])))
    model.play()
    #expect(model.game.current == 0)
  }

  @Test func anythingGoesWithoutTheStrictRule() throws {
    let model = makeModel("PAWEJUO") { $0.isStrict = false }
    try place("WJ", on: model)
    #expect(model.canPlay)
  }

  @Test func tappingAPlacedTileTakesItBack() throws {
    let model = makeModel("PAWEJUO")
    try place("PA", on: model)
    model.tapSquare(Board.center)
    #expect(model.pending.count == 1)
    #expect(model.rack(of: 0).count == 6)
  }

  @Test func blanksAskForALetter() throws {
    let model = makeModel("?AWEJUO")
    let firstBlank = model.rack(of: 0).first(where: \.isBlank)
    let blank = try #require(firstBlank)
    model.place(blank.id, on: Board.center)
    #expect(model.prompt == .chooseLetter(tileID: blank.id, square: Board.center))
    model.chooseLetter(try #require(Letter("Z")))
    #expect(model.pendingTile(at: Board.center)?.letter == Letter("Z"))
  }

  @Test func passingTheDeviceHidesTiles() {
    let model = makeModel("PAWEJUO") { $0.playerCount = 3 }
    model.confirmPass()
    #expect(model.prompt == .handOver)
    #expect(!model.canAct(1))
    model.dismissPrompt()
    #expect(model.canAct(1))
  }

  @Test func computerAnswers() async throws {
    let model = makeModel("PAWEJUO") { $0.mode = .computer }
    try place("PAW", on: model)
    model.play()
    #expect(model.isThinking)
    try await wait { model.game.current == 0 }
    #expect(model.game.turns.count == 2)
  }

  @Test func hintStepsThroughWordsAndPlacesOne() async throws {
    let model = makeModel("PAWEJUO")
    model.showHint()
    try await wait { model.hints.current != nil }
    let first = try #require(model.hints.current)
    model.showHint()
    let second = try #require(model.hints.current)
    #expect(first.word != second.word)

    model.tapSquare(second.placements[0].square)
    #expect(model.pending == second.placements)
    #expect(model.canPlay)
    #expect(model.hints.state == .none)
  }

  @Test func changingTheDictionaryChecksAgain() throws {
    // QI is in the game's own list, but Apple's spell checker doesn't know it.
    let model = makeModel("QIWEJUO")
    try place("QI", on: model)
    #expect(model.canPlay)
    settings.dictionary = .apple
    model.dictionaryChanged()
    #expect(!model.canPlay)
  }

  @Test func tilesCanRestOnTheTable() throws {
    let model = makeModel("PAWEJUO")
    let tile = model.rack(of: 0)[0]
    model.putDown(tile.id, at: UnitPoint(x: 0.5, y: 0.2), of: 0)
    #expect(model.rack(of: 0).count == 6)
    #expect(model.loose.map(\.id) == [tile.id])

    model.place(tile.id, on: Board.center)
    #expect(model.loose.isEmpty)
    #expect(model.pending.count == 1)

    model.putDown(tile.id, at: .center, of: 0)
    #expect(model.pending.isEmpty)
    model.recallAll()
    #expect(model.rack(of: 0).count == 7)
  }

  @Test func waitingPlayerKeepsTilesOnTheTable() {
    let model = makeModel("PAWEJUO")
    model.putDown(model.rack(of: 1)[0].id, at: .top, of: 1)
    model.putDown(model.rack(of: 0)[0].id, at: .bottom, of: 0)
    model.confirmPass()
    #expect(model.loose.map(\.player) == [1])
  }

  @Test func newPlayersChooseWhatToPlay() {
    #expect(GameModel(settings: settings).sheet == .newGame)
    #expect(GameSetup.suggested(for: .phone).mode == .computer)
    #expect(!GameSetup.suggested(for: .phone).isTabletop)
    #expect(GameSetup.suggested(for: .pad).isTabletop)
  }

  @Test func tilesTurnWithTheBoard() {
    let oneRack = makeModel("PAWEJUO") { $0.mode = .computer }
    #expect(!oneRack.tilesFaceAway(from: 0))
    oneRack.isBoardTurned = true
    #expect(oneRack.tilesFaceAway(from: 0))

    // Across a table, each rack keeps facing its own player.
    let tabletop = makeModel("PAWEJUO")
    tabletop.isBoardTurned = true
    #expect(!tabletop.tilesFaceAway(from: 0))
    #expect(tabletop.tilesFaceAway(from: 1))
  }
}
