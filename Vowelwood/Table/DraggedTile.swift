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

/// Grows as soon as it's touched, follows the finger, and shrinks into its spot when it's let go.
private struct LiftedTile: View {
  @Environment(DragModel.self) private var drag
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var isLifted = false
  let tile: Tile

  var body: some View {
    let isUp = isLifted && !drag.isSettling
    TileView(tile: tile, size: drag.liftedSize)
      .shadow(color: .black.opacity(isUp ? 0.4 : 0), radius: 12, y: 8)
      .rotationEffect(.degrees(drag.angle))
      .scaleEffect(isUp ? 1 : drag.spot.size / drag.liftedSize)
      .animation(DragModel.settling, value: drag.angle)
      .animation(reduceMotion ? nil : DragModel.settling, value: isUp)
      // Until the finger moves, the tile grows in place.
      .offset(drag.hasMoved ? .zero : fingerToSpot)
      .animation(reduceMotion ? nil : DragModel.settling, value: drag.hasMoved)
      // Outside the animations above, so the tile never lags behind the finger.
      .position(drag.position)
      .allowsHitTesting(false)
      .accessibilityHidden(true)
      .onAppear {
        Task { isLifted = true }
      }
  }

  private var fingerToSpot: CGSize {
    CGSize(width: drag.spot.center.x - drag.position.x, height: drag.spot.center.y - drag.position.y)
  }
}
