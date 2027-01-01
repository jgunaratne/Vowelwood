import SwiftUI
import VowelwoodCore

enum Theme {
  static let accent = Color(red: 0.24, green: 0.72, blue: 0.51)
  /// Dark enough for white text on a filled button.
  static let action = Color(red: 0.11, green: 0.50, blue: 0.35)
  static let gold = Color(red: 0.97, green: 0.86, blue: 0.55)
  static let problem = Color(red: 1.0, green: 0.66, blue: 0.58)
  static let lastMove = Color(red: 0.95, green: 0.62, blue: 0.18)

  static let boardFrame = Color(red: 0.075, green: 0.125, blue: 0.165)
  static let square = Color(red: 0.92, green: 0.90, blue: 0.85)
  static let ink = Color(red: 0.14, green: 0.11, blue: 0.08)
  static let blankInk = Color(red: 0.16, green: 0.33, blue: 0.68)

  static let players: [Color] = [
    accent,
    Color(red: 0.93, green: 0.63, blue: 0.20),
    Color(red: 0.72, green: 0.56, blue: 0.96),
    Color(red: 0.96, green: 0.52, blue: 0.64),
  ]
  static let computer = Color(red: 0.34, green: 0.62, blue: 0.98)

  static func color(of player: Int, in game: Game) -> Color {
    game.players[player].isComputer ? computer : players[player % players.count]
  }
}

extension Premium {
  var fill: Color {
    switch self {
    case .tripleWord: Color(red: 0.82, green: 0.26, blue: 0.23)
    case .doubleWord: Color(red: 0.93, green: 0.66, blue: 0.63)
    case .tripleLetter: Color(red: 0.13, green: 0.41, blue: 0.66)
    case .doubleLetter: Color(red: 0.67, green: 0.83, blue: 0.91)
    }
  }

  var ink: Color {
    switch self {
    case .tripleWord, .tripleLetter: .white
    case .doubleWord: Color(red: 0.46, green: 0.10, blue: 0.11)
    case .doubleLetter: Color(red: 0.11, green: 0.27, blue: 0.44)
    }
  }
}
