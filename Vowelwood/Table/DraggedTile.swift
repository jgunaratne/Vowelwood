import SwiftUI
import VowelwoodCore

/// The tile under the finger.
struct DraggedTile: View {
  @Environment(DragModel.self) private var drag

  var body: some View {
    if let tile = drag.tile {
      LiftedTile(tile: tile).id(drag.source)
    }
  }
}

/// Grows out of its spot when it's picked up, and shrinks into one when it's let go.
private struct LiftedTile: View {
  @Environment(DragModel.self) private var drag
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var isLifted = false
  /// From the finger to where the tile was when the drag began.
  @State private var startOffset = CGSize.zero
  let tile: Tile

  var body: some View {
    let isUp = isLifted && !drag.isSettling
    TileView(tile: tile, size: drag.liftedSize)
      .shadow(color: .black.opacity(isUp ? 0.4 : 0), radius: 12, y: 8)
      .rotationEffect(.degrees(drag.angle))
      .scaleEffect(isUp ? 1 : drag.spot.size / drag.liftedSize)
      .offset(isLifted ? .zero : startOffset)
      .animation(DragModel.settling, value: drag.angle)
      .animation(reduceMotion ? nil : DragModel.settling, value: isUp)
      // Outside the animations above, so the tile never lags behind the finger.
      .position(drag.position)
      .allowsHitTesting(false)
      .accessibilityHidden(true)
      .onAppear {
        startOffset = CGSize(
          width: drag.spot.center.x - drag.position.x, height: drag.spot.center.y - drag.position.y)
        Task { isLifted = true }
      }
  }
}
