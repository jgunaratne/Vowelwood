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
  /// Buttons and scores, which a tile may not be left on.
  @ObservationIgnored var coveredFrames: [UUID: CGRect] = [:]
  @ObservationIgnored var tableSize = CGSize.zero
  @ObservationIgnored private var player = 0
  /// The view whose tile is being dragged.
  @ObservationIgnored private var source: UUID?

  func move(_ tile: Tile, of player: Int, from source: UUID, to point: CGPoint, model: GameModel) {
    if self.source == nil {
      self.source = source
      self.tile = tile
      self.player = player
      model.feedback.play(.lift)
    }
    // Only one tile moves at a time, whatever other fingers do.
    guard self.source == source else { return }
    position = point

    // Over the board, a tile turns the way it will lie there. Elsewhere it faces its player.
    let isTurned = gridFrame.contains(point) ? model.isBoardTurned : model.tilesFaceAway(from: player)
    let newAngle = isTurned ? 180.0 : 0
    if newAngle != angle { angle = newAngle }

    let square = model.canAct(player) ? square(at: point, isTurned: model.isBoardTurned) : nil
    let target = square.flatMap { model.isFree($0) ? $0 : nil }
    if target != hoverSquare { hoverSquare = target }
  }

  /// Puts the tile down. It goes back to where it was if it can't stay there.
  func drop(from source: UUID, model: GameModel) {
    guard self.source == source, let tile else { return }
    defer { cancel(from: source) }
    if let hoverSquare {
      model.place(tile.id, on: hoverSquare)
    } else if let frame = rackFrames[player], frame.insetBy(dx: -24, dy: -20).contains(position) {
      model.dropInRack(tile.id, before: rackTarget(tile, in: frame, model: model), of: player)
    } else if isOpenTable(position) {
      model.putDown(tile.id, at: positionOnTable, of: player)
    }
  }

  /// Ends a drag without moving the tile, for example when the system takes over the touch.
  func cancel(from source: UUID) {
    if self.source == source { cancel() }
  }

  func cancel() {
    source = nil
    tile = nil
    hoverSquare = nil
  }

  private func isOpenTable(_ point: CGPoint) -> Bool {
    guard tableSize != .zero, !gridFrame.contains(point) else { return false }
    let tileFrame = CGRect(x: point.x - 20, y: point.y - 20, width: 40, height: 40)
    return !coveredFrames.values.contains { $0.intersects(tileFrame) }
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
  func draggableTile(_ tile: Tile, of player: Int, isEnabled: Bool) -> some View {
    modifier(DraggableTile(tile: tile, player: player, isEnabled: isEnabled))
  }

  /// Stops players from leaving a tile on top of this view.
  func keepsTilesOff() -> some View {
    modifier(CoveredFrame())
  }
}

private struct DraggableTile: ViewModifier {
  @Environment(DragModel.self) private var drag
  @Environment(GameModel.self) private var model
  @State private var source = UUID()
  /// Unlike `onEnded`, this also resets when the system interrupts the drag.
  @GestureState private var isDragging = false

  let tile: Tile
  let player: Int
  let isEnabled: Bool

  func body(content: Content) -> some View {
    content
      .opacity(drag.tile?.id == tile.id ? 0.001 : 1)
      .gesture(
        DragGesture(minimumDistance: 3, coordinateSpace: DragModel.space)
          .updating($isDragging) { _, isDragging, _ in isDragging = true }
          .onChanged { drag.move(tile, of: player, from: source, to: $0.location, model: model) }
          .onEnded { _ in
            withAnimation(.snappy(duration: 0.2)) { drag.drop(from: source, model: model) }
          },
        isEnabled: isEnabled
      )
      .onChange(of: isDragging) {
        guard !isDragging else { return }
        // After a normal end the tile has already been dropped, and this does nothing.
        Task { drag.cancel(from: source) }
      }
      .onDisappear { drag.cancel(from: source) }
  }
}

private struct CoveredFrame: ViewModifier {
  @Environment(DragModel.self) private var drag
  @State private var id = UUID()

  func body(content: Content) -> some View {
    content
      .onGeometryChange(for: CGRect.self) {
        $0.frame(in: DragModel.space)
      } action: {
        drag.coveredFrames[id] = $0
      }
      .onDisappear { drag.coveredFrames[id] = nil }
  }
}
