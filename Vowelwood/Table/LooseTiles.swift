import SwiftUI
import VowelwoodCore

/// Tiles that players have put down around the board.
struct LooseTiles: View {
  @Environment(GameModel.self) private var model
  @Environment(DragModel.self) private var drag
  @Environment(GameSettings.self) private var settings
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  let tableSize: CGSize

  var body: some View {
    ZStack {
      ForEach(model.loose) { loose in
        let isSelected = model.selectedTile == loose.id
        TileView(
          tile: isHidden(loose) ? Tile(id: loose.id, isBlank: true) : loose.tile,
          size: tableSize.width < 640 ? 44 : 58, highlight: isSelected ? .selected : .none
        )
        .rotationEffect(.degrees(model.tilesFaceAway(from: loose.player) ? 180 : 0))
        .contentShape(.rect)
        .onTapGesture { model.tapRackTile(loose.id, of: loose.player) }
        .draggableTile(
          loose.tile, of: loose.player, drag: drag, model: model,
          isEnabled: model.canArrange(loose.player) && model.prompt == nil
        )
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .position(x: loose.position.x * tableSize.width, y: loose.position.y * tableSize.height)
        .transition(.scale(scale: 0.8).combined(with: .opacity))
      }
    }
    .frame(width: tableSize.width, height: tableSize.height)
    .animation(reduceMotion ? nil : .smooth(duration: 0.5), value: model.isBoardTurned)
  }

  private func isHidden(_ loose: LooseTile) -> Bool {
    settings.hidesWaitingRack && loose.player != model.game.current
  }
}
