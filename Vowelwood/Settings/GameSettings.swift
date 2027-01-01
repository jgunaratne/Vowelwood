import Foundation
import Observation

/// The player's choices, kept in user defaults.
@MainActor
@Observable
final class GameSettings {
  private enum Key {
    static let sounds = "sounds"
    static let hints = "hints"
    static let dictionary = "dictionary"
    static let hidesWaitingRack = "hidesWaitingRack"
    static let turnsBoard = "turnsBoard"
  }

  var playsSounds: Bool { didSet { defaults.set(playsSounds, forKey: Key.sounds) } }
  var showsHintButton: Bool { didSet { defaults.set(showsHintButton, forKey: Key.hints) } }
  var dictionary: DictionaryChoice {
    didSet { defaults.set(dictionary.rawValue, forKey: Key.dictionary) }
  }
  /// Face to face: turns the other player's tiles over while they wait.
  var hidesWaitingRack: Bool {
    didSet { defaults.set(hidesWaitingRack, forKey: Key.hidesWaitingRack) }
  }
  /// Face to face: turns the board toward whoever plays next.
  var turnsBoard: Bool { didSet { defaults.set(turnsBoard, forKey: Key.turnsBoard) } }

  @ObservationIgnored private let defaults: UserDefaults

  init(defaults: UserDefaults = .standard) {
    defaults.register(defaults: [Key.sounds: true, Key.hints: true])
    self.defaults = defaults
    playsSounds = defaults.bool(forKey: Key.sounds)
    showsHintButton = defaults.bool(forKey: Key.hints)
    dictionary = defaults.string(forKey: Key.dictionary).flatMap(DictionaryChoice.init) ?? .builtIn
    hidesWaitingRack = defaults.bool(forKey: Key.hidesWaitingRack)
    turnsBoard = defaults.bool(forKey: Key.turnsBoard)
  }
}
