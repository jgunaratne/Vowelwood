import SwiftUI
import VowelwoodCore

/// The tile that follows the finger.
struct DraggedTile: View {
  @Environment(DragModel.self) private var drag
  let tableWidth: CGFloat

  var body: some View {
    if let tile = drag.tile {
      let size: CGFloat = tableWidth < 640 ? 50 : 64
      TileView(tile: tile, size: size)
        .shadow(color: .black.opacity(0.35), radius: 12, y: 8)
        .rotationEffect(.degrees(drag.angle))
        .animation(.snappy(duration: 0.2), value: drag.angle)
        .position(drag.position)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
  }
}
