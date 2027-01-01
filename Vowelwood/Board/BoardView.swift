import SwiftUI
import VowelwoodCore

struct BoardView: View {
  /// The size of a tile compared to its square.
  static let tileScale: CGFloat = 0.93

  @Environment(GameModel.self) private var model
  @Environment(DragModel.self) private var drag
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    GeometryReader { geometry in
      let side = min(geometry.size.width, geometry.size.height)
      let margin = max(14, side * 0.032)
      let cell = max(1, side - margin * 2) / CGFloat(Board.size)
      ZStack {
        BoardSquares(margin: margin, cell: cell)
        grid(cell: cell)
          .frame(width: cell * 15, height: cell * 15)
          .onGeometryChange(for: CGRect.self) {
            $0.frame(in: DragModel.space)
          } action: {
            drag.gridFrame = $0
          }
      }
      .frame(width: side, height: side)
      .rotationEffect(.degrees(model.isBoardTurned ? 180 : 0))
      .animation(reduceMotion ? nil : .smooth(duration: 0.5), value: model.isBoardTurned)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    .aspectRatio(1, contentMode: .fit)
  }

  private func grid(cell: CGFloat) -> some View {
    let lastMove = Set(model.game.lastPlayedSquares)
    return ZStack(alignment: .topLeading) {
      Color.clear
        .contentShape(.rect)
        .tileTouches(
          of: model.game.current, canDrag: model.canAct(model.game.current) && model.prompt == nil,
          tile: { drag.pendingTile(near: $0, model: model) }, tap: tap
        )
        .accessibilityHidden(true)

      ghosts(cell: cell)

      HoverSquare(cell: cell).allowsHitTesting(false)

      ForEach(model.game.board.tiles.indices, id: \.self) { index in
        if let tile = model.game.board.tiles[index] {
          let square = Square(index: index)
          TileView(
            tile: tile, size: cell * Self.tileScale, highlight: lastMove.contains(square) ? .lastMove : .none
          )
          .position(center(of: square, cell: cell))
          .transition(.scale(scale: 1.4).combined(with: .opacity))
          .allowsHitTesting(false)
          .accessibilityLabel("\(square.name), \(tile.spokenName)")
        }
      }

      ForEach(model.pending, id: \.tile.id) { placement in
        TileView(tile: placement.tile, size: cell * Self.tileScale, highlight: .pending)
          .opacity(drag.tile?.id == placement.tile.id ? 0 : 1)
          // Touches go through to the board, which finds the nearest tile.
          .allowsHitTesting(false)
          .accessibilityAction { model.tapSquare(placement.square) }
          .position(center(of: placement.square, cell: cell))
          .transition(.scale(scale: 1.3).combined(with: .opacity))
          .accessibilityLabel("\(placement.square.name), \(placement.tile.spokenName), not played yet")
          .accessibilityHint("Returns the tile to the rack")
          .accessibilityAddTraits(.isButton)
      }
    }
    .accessibilityElement(children: .contain)
    .accessibilityLabel("Board")
    .accessibilityIdentifier("board")
    .overlay { if model.selectedTile != nil { accessibleSquares(cell: cell) } }
  }

  private func tap(at point: CGPoint) {
    if let tile = drag.pendingTile(near: point, model: model), let square = model.square(of: tile.id) {
      model.tapSquare(square)
    } else if let square = drag.square(at: point, isTurned: model.isBoardTurned) {
      model.tapSquare(square)
    }
  }

  /// The suggested tiles. Taps go through to the board, which places them.
  private func ghosts(cell: CGFloat) -> some View {
    ForEach(model.hints.current?.placements ?? [], id: \.square) { placement in
      if model.isFree(placement.square) {
        TileView(tile: placement.tile, size: cell * Self.tileScale)
          .opacity(0.72)
          .overlay {
            RoundedRectangle(cornerRadius: cell * 0.16, style: .continuous)
              .strokeBorder(
                Theme.activeTile, style: StrokeStyle(lineWidth: max(1.5, cell * 0.06), dash: [4, 3]))
          }
          .position(center(of: placement.square, cell: cell))
          .transition(.opacity)
          .allowsHitTesting(false)
          .accessibilityLabel("Suggested: \(placement.square.name), \(placement.tile.spokenName)")
          .accessibilityHint("Places the suggested word")
          .accessibilityAddTraits(.isButton)
          .accessibilityAction { model.tapSquare(placement.square) }
      }
    }
    .animation(.snappy(duration: 0.25), value: model.hints.state)
  }

  /// With a tile selected, VoiceOver can step through the free squares.
  private func accessibleSquares(cell: CGFloat) -> some View {
    Color.clear
      .allowsHitTesting(false)
      .accessibilityChildren {
        ZStack {
          ForEach(0..<225, id: \.self) { index in
            let square = Square(index: index)
            if model.isFree(square) {
              Button("\(square.name)\(square.premium.map { ", \($0.name)" } ?? "")") {
                model.tapSquare(square)
              }
              .frame(width: cell, height: cell)
              .position(center(of: square, cell: cell))
            }
          }
        }
      }
  }

  private func center(of square: Square, cell: CGFloat) -> CGPoint {
    CGPoint(x: (CGFloat(square.column) + 0.5) * cell, y: (CGFloat(square.row) + 0.5) * cell)
  }
}

/// Shows where a dragged tile will land.
private struct HoverSquare: View {
  @Environment(DragModel.self) private var drag
  let cell: CGFloat

  var body: some View {
    if let square = drag.hoverSquare {
      // The tile hides the square under it, so its row and column light up as well.
      let middle = CGPoint(
        x: (CGFloat(square.column) + 0.5) * cell, y: (CGFloat(square.row) + 0.5) * cell)
      let length = cell * CGFloat(Board.size)
      Theme.activeTile.opacity(0.22)
        .frame(width: length, height: cell)
        .position(x: length / 2, y: middle.y)
      Theme.activeTile.opacity(0.22)
        .frame(width: cell, height: length)
        .position(x: middle.x, y: length / 2)
      RoundedRectangle(cornerRadius: cell * 0.16, style: .continuous)
        .fill(Theme.activeTile.opacity(0.45))
        .strokeBorder(Theme.activeTile, lineWidth: 2)
        .frame(width: cell, height: cell)
        .position(middle)
    }
  }
}
