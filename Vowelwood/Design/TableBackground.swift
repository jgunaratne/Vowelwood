import SwiftUI

/// Slow light in the colors of the board, behind everything else. It stands still with Reduce Motion, and
/// while a tile moves, to keep dragging smooth.
struct TableBackground: View {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(DragModel.self) private var drag

  /// Dark slate with a hint of the board's blues and reds.
  private static let slate = Color(red: 0.085, green: 0.105, blue: 0.130)
  private static let blue = Color(red: 0.095, green: 0.145, blue: 0.190)
  private static let paleBlue = Color(red: 0.125, green: 0.165, blue: 0.200)
  private static let rose = Color(red: 0.165, green: 0.130, blue: 0.145)

  private static let colors: [Color] = [
    slate, blue, paleBlue,
    blue, paleBlue, slate,
    rose, slate, blue,
  ]

  var body: some View {
    TimelineView(.animation(minimumInterval: 1 / 15, paused: reduceMotion || drag.tile != nil)) { timeline in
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
