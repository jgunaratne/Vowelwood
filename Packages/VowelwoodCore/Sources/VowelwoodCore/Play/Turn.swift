import Foundation

public struct Turn: Codable, Equatable, Identifiable, Sendable {
  public enum Action: Codable, Equatable, Sendable {
    case played(PlayScore, squares: [Square])
    case swapped(Int)
    case passed
  }

  public let id: Int
  public let player: Int
  public let action: Action

  public var points: Int {
    if case .played(let score, _) = action { score.total } else { 0 }
  }
}
