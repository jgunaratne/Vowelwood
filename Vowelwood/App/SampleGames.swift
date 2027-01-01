#if DEBUG
  import Foundation
  import VowelwoodCore

  /// Fixed games for UI tests and screenshots, picked with launch arguments:
  /// `-sample tabletop|computer|three|blank -turns 12 -sheet newGame`.
  enum SampleGames {
    @MainActor
    static func modelFromLaunchArguments(settings: GameSettings) -> GameModel? {
      let defaults = UserDefaults.standard
      guard let name = defaults.string(forKey: "sample") else { return nil }
      var setup = GameSetup()
      if name == "computer" { setup.mode = .computer }
      if name == "three" { setup.playerCount = 3 }
      let model = GameModel(
        settings: settings,
        game: makeGame(setup, hasBlank: name == "blank", turns: defaults.integer(forKey: "turns")))
      model.dismissPrompt()
      if let sheet = defaults.string(forKey: "sheet") { model.sheet = .init(rawValue: sheet) }
      return model
    }

    /// The same tiles every time, played by the hard computer.
    private static func makeGame(_ setup: GameSetup, hasBlank: Bool, turns: Int) -> Game {
      let racks = hasBlank ? "?WJUOPATYEAXEI" : "EWJUOPATYEAXEI"
      var rest = Tile.fullSet
      let first = racks.compactMap { character in
        rest.firstIndex { $0.letter == Letter(character) }.map { rest.remove(at: $0) }
      }
      // A fixed shuffle: 37 and the number of tiles left share no factor.
      let mixed = rest.indices.map { rest[($0 * 37 + 11) % rest.count] }
      var game = Game(setup: setup, bag: mixed + first.reversed())
      let computer = ComputerPlayer(level: .hard, words: .shared)
      for _ in 0..<turns where !game.isOver {
        let rack = game.players[game.current].rack
        if case .play(let plays) = computer.action(
          on: game.board, rack: rack, bagCount: game.bag.count)
        {
          _ = try? game.play(plays[0], isWord: WordList.shared.contains)
        } else {
          game.pass()
        }
      }
      return game
    }
  }
#endif
