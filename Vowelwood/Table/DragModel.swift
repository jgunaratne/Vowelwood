import SwiftUI
import VowelwoodCore

/// The tile being dragged, and where everything it can land on is. Points are in the coordinate space of the
/// whole table.
@MainActor
@Observable
final class DragModel {
  nonisolated static var space: NamedCoordinateSpace { .named("table") }

  private(set) var tile: Tile?
  private(set) var position = CGPoint.zero
  private(set) var hoverSquare: Square?
  /// How far the dragged tile is turned, in degrees.
  private(set) var angle = 0.0
  @ObservationIgnored var gridFrame = CGRect.zero
  @ObservationIgnored var rackFrames: [Int: CGRect] = [:]
  @ObservationIgnored var tableSize = CGSize.zero
  @ObservationIgnored private var player = 0

  /// How far above the finger the tile floats, so it stays visible.
  private let lift: CGFloat = 34

  func move(_ tile: Tile, of player: Int, to point: CGPoint, model: GameModel) {
    let isUpsideDown = model.tilesFaceAway(from: player)
    if self.tile == nil {
      self.tile = tile
      self.player = player
      model.feedback.play(.lift)
    }
    position = CGPoint(x: point.x, y: point.y + (isUpsideDown ? lift : -lift))

    // Over the board, a tile turns the way it will lie there. Elsewhere it faces its player.
    let turned = gridFrame.contains(position) ? model.isBoardTurned : isUpsideDown
    let newAngle = turned ? 180.0 : 0
    if newAngle != angle { angle = newAngle }

    let square = model.canAct(player) ? square(at: position, isTurned: model.isBoardTurned) : nil
    let target = square.flatMap { model.isFree($0) ? $0 : nil }
    if target != hoverSquare { hoverSquare = target }
  }

  func drop(model: GameModel) {
    defer { cancel() }
    guard let tile else { return }
    if let hoverSquare {
      model.place(tile.id, on: hoverSquare)
    } else if let frame = rackFrames[player], frame.insetBy(dx: -24, dy: -20).contains(position) {
      model.dropInRack(tile.id, before: rackTarget(tile, in: frame, model: model), of: player)
    } else if !gridFrame.contains(position), tableSize != .zero {
      model.putDown(tile.id, at: positionOnTable, of: player)
    }
  }

  func cancel() {
    tile = nil
    hoverSquare = nil
  }

  func square(at point: CGPoint, isTurned: Bool) -> Square? {
    guard gridFrame.contains(point) else { return nil }
    let cell = gridFrame.width / CGFloat(Board.size)
    let last = Board.size - 1
    let column = min(last, Int((point.x - gridFrame.minX) / cell))
    let row = min(last, Int((point.y - gridFrame.minY) / cell))
    return isTurned
      ? Square(row: last - row, column: last - column) : Square(row: row, column: column)
  }

  /// The drop point, kept far enough from the edges to grab the tile again.
  private var positionOnTable: UnitPoint {
    let margin: CGFloat = 28
    return UnitPoint(
      x: min(max(position.x, margin), tableSize.width - margin) / tableSize.width,
      y: min(max(position.y, margin), tableSize.height - margin) / tableSize.height)
  }

  /// The tile that the dropped tile should go in front of.
  private func rackTarget(_ tile: Tile, in frame: CGRect, model: GameModel) -> Int? {
    let others = model.rack(of: player).filter { $0.id != tile.id }
    let slot = frame.width / CGFloat(Rules.rackSize)
    let middle = model.tilesFaceAway(from: player) ? frame.midX - position.x : position.x - frame.midX
    let index = max(0, Int((middle / slot + CGFloat(others.count) / 2).rounded()))
    return others.indices.contains(index) ? others[index].id : nil
  }
}

extension View {
  /// Lets a player drag one of their tiles around the table.
  func draggableTile(_ tile: Tile, of player: Int, drag: DragModel, model: GameModel, isEnabled: Bool)
    -> some View
  {
    opacity(drag.tile?.id == tile.id ? 0.001 : 1)
      .gesture(
        DragGesture(minimumDistance: 6, coordinateSpace: DragModel.space)
          .onChanged { drag.move(tile, of: player, to: $0.location, model: model) }
          .onEnded { _ in
            withAnimation(.snappy(duration: 0.22)) { drag.drop(model: model) }
          },
        isEnabled: isEnabled)
  }
}
