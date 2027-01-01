import SwiftUI
import VowelwoodCore

/// The tray that holds a player's tiles.
struct RackView: View {
  @Environment(GameModel.self) private var model
  @Environment(DragModel.self) private var drag
  @Environment(GameSettings.self) private var settings

  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  let player: Int
  let tileSize: CGFloat

  private var layout: RackLayout { RackLayout(tileSize: tileSize) }
  private var isCurrent: Bool { player == model.game.current }
  private var isHidden: Bool {
    model.prompt == .handOver || (model.usesTabletop && !isCurrent && settings.hidesWaitingRack)
  }

  var body: some View {
    HStack(spacing: layout.spacing) {
      ForEach(model.rack(of: player)) { tile in
        rackTile(tile)
      }
    }
    .frame(
      width: layout.width, height: tileSize
    )
    .onGeometryChange(for: CGRect.self) {
      $0.frame(in: DragModel.space)
    } action: {
      drag.rackFrames[player] = $0
    }
    .padding(.horizontal, 12)
    .padding(.vertical, tileSize < 50 ? 8 : 10)
    .background(.black.opacity(0.26), in: .rect(cornerRadius: tileSize * 0.17 + 11, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: tileSize * 0.17 + 11, style: .continuous)
        .strokeBorder(.white.opacity(isCurrent ? 0.18 : 0.08), lineWidth: 1)
    }
    .opacity(isCurrent || !model.usesTabletop || model.game.isOver ? 1 : 0.6)
    // Face to face, the whole panel is already turned toward its player.
    .rotationEffect(.degrees(!model.usesTabletop && model.isBoardTurned ? 180 : 0))
    .animation(reduceMotion ? nil : .smooth(duration: 0.5), value: model.isBoardTurned)
    .accessibilityElement(children: .contain)
    .accessibilityLabel("\(model.game.players[player].name)’s tiles")
    .accessibilityIdentifier("rack-\(player)")
  }

  @ViewBuilder private func rackTile(_ tile: Tile) -> some View {
    if isHidden {
      TileView(tile: Tile(id: tile.id, isBlank: true), size: tileSize)
        .accessibilityLabel("Hidden tile")
    } else {
      let isPicked = model.swapSelection?.contains(tile.id) == true && isCurrent
      let isSelected = model.selectedTile == tile.id || isPicked
      TileView(tile: tile, size: tileSize, highlight: isSelected ? .selected : .none)
        .opacity(drag.tile?.id == tile.id ? 0 : 1)
        .offset(y: isSelected ? -tileSize * RackLayout.selectedRise : 0)
        .contentShape(.rect.inset(by: -layout.spacing / 2))
        .tileTouches(
          of: player, isEnabled: model.canArrange(player),
          canDrag: model.swapSelection == nil && model.prompt == nil, tile: { _ in tile },
          tap: { _ in model.tapRackTile(tile.id, of: player) }
        )
        .accessibilityAction { model.tapRackTile(tile.id, of: player) }
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .transition(.scale(scale: 0.6).combined(with: .opacity))
    }
  }
}
