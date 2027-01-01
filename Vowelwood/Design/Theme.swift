import SwiftUI
import VowelwoodCore

/// Color belongs to the board and its tiles. Controls and panels stay neutral.
enum Theme {
  static let boardFrame = Color(red: 0.075, green: 0.125, blue: 0.165)
  static let square = Color(red: 0.92, green: 0.90, blue: 0.85)
  static let ink = Color(red: 0.14, green: 0.11, blue: 0.08)
  static let blankInk = Color(red: 0.16, green: 0.33, blue: 0.68)
  /// Outlines tiles that haven't been played yet.
  static let activeTile = Premium.tripleLetter.fill
  /// Outlines the tiles of the last turn.
  static let lastMove = Premium.tripleWord.fill

  /// The track of a switch that is on. White would hide the knob.
  static let switchOn = Color(white: 0.56)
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
