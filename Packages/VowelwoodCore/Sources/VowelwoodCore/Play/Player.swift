import Foundation

public struct Player: Codable, Equatable, Sendable {
  public var name: String
  /// Set for the computer.
  public var level: Level?
  public var rack: [Tile] = []
  public var score = 0
  /// Goes below zero once time runs out.
  public var secondsLeft: Int?

  public var isComputer: Bool { level != nil }
}
