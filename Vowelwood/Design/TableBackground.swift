import SwiftUI

/// Slow light in the colors of the board, behind everything else. It stands still with Reduce Motion.
struct TableBackground: View {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  /// Deeper shades of the board's premium squares, so white text stays readable.
  private static let tripleLetter = Color(red: 0.07, green: 0.24, blue: 0.42)
  private static let doubleLetter = Color(red: 0.19, green: 0.41, blue: 0.54)
  private static let tripleWord = Color(red: 0.49, green: 0.12, blue: 0.13)
  private static let doubleWord = Color(red: 0.53, green: 0.28, blue: 0.30)
  private static let night = Color(red: 0.05, green: 0.13, blue: 0.24)

  private static let colors: [Color] = [
    night, tripleLetter, doubleLetter,
    tripleLetter, doubleLetter, doubleWord,
    doubleWord, tripleWord, night,
  ]

  var body: some View {
    TimelineView(.animation(minimumInterval: 1 / 15, paused: reduceMotion)) { timeline in
      let time = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate / 9
      let x = Float(0.5 + 0.22 * sin(time))
      let y = Float(0.5 + 0.18 * cos(time * 0.8))
      MeshGradient(
        width: 3, height: 3,
        points: [
          [0, 0], [0.5, 0], [1, 0],
          [0, 1 - y], [x, y], [1, y],
          [0, 1], [1 - x, 1], [1, 1],
        ],
        colors: Self.colors)
    }
    .ignoresSafeArea()
    .accessibilityHidden(true)
  }
}
