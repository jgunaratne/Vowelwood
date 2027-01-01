import Foundation
import Observation
import SwiftUI
import VowelwoodCore

/// What the table shows and what players can do on it.
@MainActor
@Observable
final class GameModel {
  enum Preview: Equatable {
    case none
    case valid(PlayScore)
    case invalid(PlayError)
  }

  /// A question that appears on the table, facing the player it's for.
  enum Prompt: Equatable {
    case chooseLetter(tileID: Int, square: Square)
    case confirmPass
    case handOver
  }

  enum Sheet: String, Identifiable {
    case newGame, tiles, history, rules, settings, results

    var id: Self { self }
  }

  private(set) var game: Game
  /// Tiles on the board that haven't been played yet.
  private(set) var pending: [Placement] = []
  /// Tiles put down next to the board.
  private(set) var loose: [LooseTile] = []
  private(set) var preview = Preview.none
  private(set) var selectedTile: Int?
  /// The tiles picked to swap, or nil when not swapping.
  private(set) var swapSelection: Set<Int>?
  private(set) var isThinking = false
  private(set) var prompt: Prompt?
  var sheet: Sheet?
  /// The board is turned to face the other side of the table.
  var isBoardTurned = false
  var isActive = true

  let hints: HintModel
  let feedback: Feedback

  private let settings: GameSettings
  private let store: GameStore?
  private let words: WordList
  private let appleDictionary: AppleDictionary
  /// A short wait makes it easier to see that the turn changed.
  private let computerPause: Duration
  private var computerTask: Task<Void, Never>?

  /// Continues `game`, or else the saved one, or else asks what to play.
  init(
    settings: GameSettings, store: GameStore? = nil, game: Game? = nil,
    suggestedSetup: GameSetup = GameSetup(), words: WordList = .shared,
    computerPause: Duration = .seconds(1.2)
  ) {
    self.settings = settings
    self.store = store
    self.words = words
    self.computerPause = computerPause
    hints = HintModel(words: words)
    feedback = Feedback(settings: settings)
    appleDictionary = AppleDictionary(words: words)
    let unfinished = game ?? store?.load()
    self.game = unfinished ?? Game(setup: suggestedSetup)
    if unfinished == nil {
      sheet = .newGame
    } else {
      beginTurn()
    }
  }

  // MARK: - Who sits where

  var setup: GameSetup { game.setup }
  var usesTabletop: Bool { setup.usesTabletop }
  var currentPlayer: Player { game.players[game.current] }

  /// The player whose rack is at the bottom of the screen.
  var bottomPlayer: Int {
    if usesTabletop { return 0 }
    return game.players.firstIndex(where: \.isComputer) == nil ? game.current : 0
  }

  /// The player at the top of the screen reads everything upside down.
  func isAcross(_ player: Int) -> Bool { usesTabletop && player == 1 }

  /// True if a player's tiles are upside down on the screen: across the table, or when everyone plays from
  /// one rack and the board is turned.
  func tilesFaceAway(from player: Int) -> Bool {
    usesTabletop ? isAcross(player) : isBoardTurned
  }

  var promptIsAcross: Bool { isAcross(game.current) }

  func canAct(_ player: Int) -> Bool {
    player == game.current && !game.isOver && !currentPlayer.isComputer && prompt != .handOver
  }

  /// Players can sort their own tiles while they wait, if they can reach them.
  func canArrange(_ player: Int) -> Bool {
    canAct(player) || (usesTabletop && !game.isOver && prompt == nil)
  }

  /// The player's rack without the tiles they've put on the board or the table.
  func rack(of player: Int) -> [Tile] {
    let placed = Set(pending.map(\.tile.id) + loose.map(\.id))
    return game.players[player].rack.filter { !placed.contains($0.id) }
  }

  // MARK: - Tiles

  func pendingTile(at square: Square) -> Tile? {
    pending.first { $0.square == square }?.tile
  }

  func isFree(_ square: Square) -> Bool {
    game.board[square] == nil && pendingTile(at: square) == nil
  }

  func tapRackTile(_ id: Int, of player: Int) {
    guard canAct(player), prompt == nil else { return }
    if swapSelection != nil {
      swapSelection?.formSymmetricDifference([id])
    } else {
      selectedTile = selectedTile == id ? nil : id
    }
    feedback.play(.lift)
  }

  func tapSquare(_ square: Square) {
    guard canAct(game.current), prompt == nil, swapSelection == nil else { return }
    if pendingTile(at: square) != nil {
      recall(at: square)
    } else if let selectedTile, isFree(square) {
      place(selectedTile, on: square)
    } else if let hint = hints.current, hint.placements.contains(where: { $0.square == square }) {
      place(hint)
    }
  }

  /// Puts a tile from the rack, or one that's already on the board, on a square.
  func place(_ id: Int, on square: Square) {
    guard canAct(game.current), isFree(square) else { return }
    selectedTile = nil
    if let index = pending.firstIndex(where: { $0.tile.id == id }) {
      pending[index].square = square
    } else if let tile = currentPlayer.rack.first(where: { $0.id == id }) {
      if tile.isBlank {
        prompt = .chooseLetter(tileID: id, square: square)
        return
      }
      pending.append(Placement(square: square, tile: tile))
    }
    loose.removeAll { $0.id == id }
    feedback.play(.place)
    updatePreview()
  }

  func chooseLetter(_ letter: Letter) {
    guard case .chooseLetter(let id, let square) = prompt,
      var tile = currentPlayer.rack.first(where: { $0.id == id })
    else { return }
    tile.letter = letter
    loose.removeAll { $0.id == id }
    pending.append(Placement(square: square, tile: tile))
    prompt = nil
    feedback.play(.place)
    updatePreview()
  }

  func recall(at square: Square) {
    pending.removeAll { $0.square == square }
    feedback.play(.lift)
    updatePreview()
  }

  func recallAll() {
    guard hasTilesOut else { return }
    pending = []
    loose.removeAll { $0.player == game.current }
    feedback.play(.lift)
    updatePreview()
  }

  /// True if the current player has tiles on the board or the table to take back.
  var hasTilesOut: Bool {
    !pending.isEmpty || loose.contains { $0.player == game.current }
  }

  /// Leaves a tile on the table, wherever there's room.
  func putDown(_ id: Int, at position: UnitPoint, of player: Int) {
    guard canArrange(player), let tile = game.players[player].rack.first(where: { $0.id == id }) else {
      return
    }
    takeUp(id)
    loose.append(LooseTile(tile: tile, player: player, position: position))
    feedback.play(.place)
  }

  private func takeUp(_ id: Int) {
    loose.removeAll { $0.id == id }
    if let index = pending.firstIndex(where: { $0.tile.id == id }) {
      pending.remove(at: index)
      updatePreview()
    }
  }

  /// Returns a tile to the rack or moves it within the rack.
  func dropInRack(_ id: Int, before target: Int?, of player: Int) {
    takeUp(id)
    game.moveTile(id, before: target, in: player)
    feedback.play(.lift)
    save()
  }

  func shuffleRack(of player: Int) {
    game.shuffleRack(of: player)
    feedback.play(.lift)
    save()
  }

  // MARK: - Hints

  /// Suggests a play. Asking again shows the next suggestion.
  func showHint() {
    guard canAct(game.current), prompt == nil, swapSelection == nil else { return }
    recallAll()
    selectedTile = nil
    hints.showNext(on: game.board, rack: currentPlayer.rack, isWord: wordCheck)
  }

  private func place(_ hint: Hint) {
    recallAll()
    pending = hint.placements
    hints.clear()
    feedback.play(.place)
    updatePreview()
  }

  // MARK: - Turns

  var canPlay: Bool {
    if case .valid = preview { canAct(game.current) && prompt == nil } else { false }
  }

  func play() {
    guard canPlay else { return }
    do {
      try game.play(pending, isWord: wordCheck)
      feedback.play(.play)
      finishTurn()
    } catch {
      preview = .invalid(error)
      feedback.play(.error)
    }
  }

  func startSwap() {
    recallAll()
    selectedTile = nil
    hints.clear()
    swapSelection = []
  }

  func cancelSwap() {
    swapSelection = nil
  }

  func confirmSwap() {
    guard let swapSelection, !swapSelection.isEmpty else { return }
    try? game.swap(swapSelection)
    feedback.play(.play)
    finishTurn()
  }

  func askToPass() {
    selectedTile = nil
    prompt = .confirmPass
  }

  func confirmPass() {
    recallAll()
    game.pass()
    finishTurn()
  }

  /// Closes a question without doing anything.
  func dismissPrompt() {
    prompt = nil
  }

  func startGame(_ setup: GameSetup) {
    computerTask?.cancel()
    isThinking = false
    isBoardTurned = false
    sheet = nil
    game = Game(setup: setup)
    loose = []
    clearTable()
    save()
  }

  func rematch() {
    startGame(setup)
  }

  /// Runs the clock for as long as the table is on screen.
  func runClock() async {
    while !Task.isCancelled {
      try? await Task.sleep(for: .seconds(1))
      if isActive, sheet == nil, prompt != .handOver, !currentPlayer.isComputer { game.tick() }
    }
  }

  func save() {
    store?.save(game)
  }

  private func clearTable() {
    pending = []
    preview = .none
    selectedTile = nil
    swapSelection = nil
    prompt = nil
    hints.clear()
  }

  /// Checks the tiles on the board again with the other dictionary.
  func dictionaryChanged() {
    hints.clear()
    updatePreview()
  }

  /// Decides what counts as a word in this game, or nil if anything does.
  private var wordCheck: ((String) -> Bool)? {
    guard setup.isStrict else { return nil }
    return { [self] word in
      switch settings.dictionary {
      case .builtIn: words.contains(word)
      case .apple: appleDictionary.contains(word)
      }
    }
  }

  private func finishTurn() {
    loose.removeAll { $0.player == game.turns.last?.player }
    clearTable()
    save()
    beginTurn()
  }

  private func beginTurn() {
    if game.isOver {
      sheet = .results
      feedback.play(.finish)
      return
    }
    if currentPlayer.isComputer {
      playComputerTurn()
      return
    }
    if usesTabletop {
      if settings.turnsBoard {
        isBoardTurned = game.current == 1
      }
    } else if setup.mode == .passAndPlay {
      prompt = .handOver
    }
  }

  private func playComputerTurn() {
    guard let level = currentPlayer.level else { return }
    isThinking = true
    let computer = ComputerPlayer(level: level, words: words)
    let board = game.board
    let rack = currentPlayer.rack
    let bagCount = game.bag.count
    computerTask?.cancel()
    computerTask = Task {
      let search = Task.detached(priority: .userInitiated) {
        computer.action(on: board, rack: rack, bagCount: bagCount)
      }
      try? await Task.sleep(for: computerPause)
      let action = await search.value
      guard !Task.isCancelled else { return }
      isThinking = false
      perform(action)
      finishTurn()
    }
  }

  private func perform(_ action: ComputerAction) {
    switch action {
    case .play(let plays):
      let played = plays.contains { (try? game.play($0, isWord: wordCheck)) != nil }
      if !played { game.pass() }
      feedback.play(.place)
    case .swap(let ids):
      if (try? game.swap(ids)) == nil { game.pass() }
    case .pass:
      game.pass()
    }
  }

  private func updatePreview() {
    guard !pending.isEmpty else {
      preview = .none
      return
    }
    do {
      preview = .valid(try Rules.score(pending, on: game.board, isWord: wordCheck))
    } catch {
      preview = .invalid(error)
    }
  }
}
