import Foundation

public struct GameSetup: Codable, Equatable, Sendable {
  public enum Mode: String, Codable, Sendable {
    case passAndPlay, computer
  }

  public static let clockChoices = [0, 10, 15, 25]

  public var mode = Mode.passAndPlay
  public var playerCount = 2
  public var names = ["", "", "", ""]
  public var level = Level.medium
  /// Minutes per player. 0 means no clock.
  public var clockMinutes = 0
  public var isTabletop = true
  public var isStrict = true

  public init() {}

  /// Players sit across from each other, with one rack upside down.
  public var usesTabletop: Bool { isTabletop && mode == .passAndPlay && playerCount == 2 }

  public func makePlayers() -> [Player] {
    let seconds = clockMinutes == 0 ? nil : clockMinutes * 60
    func name(_ index: Int, default fallback: String) -> String {
      let name = names[index].trimmingCharacters(in: .whitespacesAndNewlines)
      return name.isEmpty ? fallback : name
    }
    switch mode {
    case .computer:
      return [
        Player(name: name(0, default: "You"), secondsLeft: seconds),
        Player(name: "Computer", level: level),
      ]
    case .passAndPlay:
      return (0..<playerCount).map {
        Player(name: name($0, default: "Player \($0 + 1)"), secondsLeft: seconds)
      }
    }
  }
}
