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
  private(set) var isAcross = false
  @ObservationIgnored var gridFrame = CGRect.zero
  @ObservationIgnored var rackFrames: [Int: CGRect] = [:]

  /// How far above the finger the tile floats, so it stays visible.
  private let lift: CGFloat = 34

  func move(_ tile: Tile, to point: CGPoint, model: GameModel) {
    if self.tile == nil {
      self.tile = tile
      isAcross = model.isAcross(model.game.current)
      model.feedback.play(.lift)
    }
    position = CGPoint(x: point.x, y: point.y + (isAcross ? lift : -lift))
    let square = square(at: position, isTurned: model.isBoardTurned)
    let target = square.flatMap { model.isFree($0) ? $0 : nil }
    if target != hoverSquare { hoverSquare = target }
  }

  func drop(model: GameModel) {
    defer { cancel() }
    guard let tile else { return }
    let player = model.game.current
    if let hoverSquare {
      model.place(tile.id, on: hoverSquare)
    } else if let frame = rackFrames[player], frame.insetBy(dx: -30, dy: -40).contains(position) {
      model.dropInRack(tile.id, before: rackTarget(tile, in: frame, model: model), of: player)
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

  /// The tile that the dropped tile should go in front of.
  private func rackTarget(_ tile: Tile, in frame: CGRect, model: GameModel) -> Int? {
    let others = model.rack(of: model.game.current).filter { $0.id != tile.id }
    let slot = frame.width / CGFloat(Rules.rackSize)
    let middle = isAcross ? frame.midX - position.x : position.x - frame.midX
    let index = Int((middle / slot + CGFloat(others.count) / 2).rounded())
    return others.indices.contains(max(0, index)) ? others[max(0, index)].id : nil
  }
}

extension View {
  /// Lets the current player drag this tile around the table.
  func draggableTile(_ tile: Tile, drag: DragModel, model: GameModel, isEnabled: Bool) -> some View {
    opacity(drag.tile?.id == tile.id ? 0.001 : 1)
      .gesture(
        DragGesture(minimumDistance: 6, coordinateSpace: DragModel.space)
          .onChanged { drag.move(tile, to: $0.location, model: model) }
          .onEnded { _ in
            withAnimation(.snappy(duration: 0.22)) { drag.drop(model: model) }
          },
        isEnabled: isEnabled)
  }
}
