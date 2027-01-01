import SwiftUI
import VowelwoodCore

/// The tile being dragged, and where everything it can land on is. Points are in the coordinate space of the
/// whole table.
@MainActor
@Observable
final class DragModel {
  nonisolated static var space: NamedCoordinateSpace { .named("table") }

  /// Where a tile lies when nobody is holding it.
  struct Spot: Equatable {
    var center: CGPoint
    var size: CGFloat
    var angle: Double
  }

  private(set) var tile: Tile?
  private(set) var position = CGPoint.zero
  private(set) var hoverSquare: Square?
  /// How far the dragged tile is turned, in degrees.
  private(set) var angle = 0.0
  /// Where the tile was picked up, or where it's going once it's let go.
  private(set) var spot = Spot(center: .zero, size: 1, angle: 0)
  /// False while a tile is only being touched. Letting go then counts as a tap.
  private(set) var hasMoved = false
  /// The tile has been let go and is on its way to its spot.
  private(set) var isSettling = false
  /// The view whose tile is being dragged.
  private(set) var source: UUID?
  @ObservationIgnored var gridFrame = CGRect.zero
  @ObservationIgnored var rackFrames: [Int: CGRect] = [:]
  @ObservationIgnored private var player = 0

  /// A tile in the hand is a bit larger than in the rack.
  var liftedSize: CGFloat { (rackFrames[player]?.height ?? 46) * 1.2 }

  func move(
    _ tile: Tile, of player: Int, from source: UUID, startedAt start: CGPoint, to point: CGPoint,
    model: GameModel
  ) {
    // The next tile doesn't have to wait until the last one has landed.
    if isSettling { cancel() }
    if self.source == nil {
      self.source = source
      self.tile = tile
      self.player = player
      spot = restingSpot(of: tile, model: model)
      angle = spot.angle
      model.feedback.play(.lift)
    }
    // Only one tile moves at a time, whatever other fingers do.
    guard self.source == source else { return }
    position = point
    if !hasMoved {
      hasMoved = hypot(point.x - start.x, point.y - start.y) > 4
      guard hasMoved else { return }
    }

    // Over the board, a tile turns the way it will lie there. Elsewhere it faces its player.
    let isTurned = gridFrame.contains(point) ? model.isBoardTurned : model.tilesFaceAway(from: player)
    let newAngle = isTurned ? 180.0 : 0
    if newAngle != angle { angle = newAngle }

    let square = model.canAct(player) ? nearestSquare(to: point, isTurned: model.isBoardTurned) : nil
    let target = square.flatMap { model.isFree($0) ? $0 : nil }
    if target != hoverSquare { hoverSquare = target }
  }

  /// Puts the tile on a square, or back in the rack.
  func drop(from source: UUID, model: GameModel, isAnimated: Bool) {
    guard self.source == source, !isSettling, let tile else { return }
    withAnimation(isAnimated ? Self.settling : nil) {
      if let hoverSquare {
        model.place(tile.id, on: hoverSquare)
      } else if let frame = rackFrames[player], frame.insetBy(dx: -24, dy: -20).contains(position) {
        model.dropInRack(tile.id, before: rackTarget(tile, in: frame, model: model), of: player)
      } else if !gridFrame.contains(position) {
        model.returnToRack(tile.id)
      }
    }
    settle(tile, model: model, isAnimated: isAnimated)
  }

  /// Ends a drag without moving the tile, for example when the system takes over the touch.
  func cancel(from source: UUID, model: GameModel, isAnimated: Bool) {
    guard self.source == source, !isSettling, let tile else { return }
    settle(tile, model: model, isAnimated: isAnimated)
  }

  func cancel() {
    source = nil
    tile = nil
    hoverSquare = nil
    hasMoved = false
    isSettling = false
  }

  static let settling = Animation.snappy(duration: 0.24)

  /// Lets the tile glide to its spot. The tile that stays there is hidden until it arrives.
  private func settle(_ tile: Tile, model: GameModel, isAnimated: Bool) {
    guard isAnimated, let landing = source else {
      cancel()
      return
    }
    hoverSquare = nil
    withAnimation(Self.settling, completionCriteria: .logicallyComplete) {
      isSettling = true
      spot = restingSpot(of: tile, model: model)
      position = spot.center
      angle = spot.angle
    } completion: {
      if self.isSettling, self.source == landing { self.cancel() }
    }
  }

  private func restingSpot(of tile: Tile, model: GameModel) -> Spot {
    if let square = model.square(of: tile.id) {
      return Spot(
        center: center(of: square, isTurned: model.isBoardTurned),
        size: gridFrame.width / CGFloat(Board.size) * BoardView.tileScale,
        angle: model.isBoardTurned ? 180 : 0)
    }
    let frame = rackFrames[player] ?? .zero
    let rack = model.rack(of: player)
    let isTurned = model.tilesFaceAway(from: player)
    let offset = RackLayout(tileSize: frame.height)
      .offset(ofTile: rack.firstIndex { $0.id == tile.id } ?? 0, count: rack.count)
    // A selected tile sits a little higher.
    let rise = model.selectedTile == tile.id ? frame.height * RackLayout.selectedRise : 0
    return Spot(
      center: CGPoint(
        x: frame.midX + (isTurned ? -offset : offset), y: frame.midY + (isTurned ? rise : -rise)),
      size: frame.height, angle: isTurned ? 180 : 0)
  }

  private func center(of square: Square, isTurned: Bool) -> CGPoint {
    let cell = gridFrame.width / CGFloat(Board.size)
    let last = Board.size - 1
    let column = isTurned ? last - square.column : square.column
    let row = isTurned ? last - square.row : square.row
    return CGPoint(
      x: gridFrame.minX + (CGFloat(column) + 0.5) * cell, y: gridFrame.minY + (CGFloat(row) + 0.5) * cell)
  }

  /// The unplayed tile on the board closest to a touch. Squares are smaller than a fingertip on an iPhone, so
  /// a near miss counts too.
  func pendingTile(near point: CGPoint, model: GameModel) -> Tile? {
    // With a tile selected, touching a free square is meant for that square.
    if model.selectedTile != nil, let square = square(at: point, isTurned: model.isBoardTurned),
      model.isFree(square)
    {
      return nil
    }
    let reach = max(26, gridFrame.width / CGFloat(Board.size) * 0.75)
    func distance(_ placement: Placement) -> CGFloat {
      let center = center(of: placement.square, isTurned: model.isBoardTurned)
      return hypot(center.x - point.x, center.y - point.y)
    }
    return model.pending.filter { distance($0) <= reach }.min { distance($0) < distance($1) }?.tile
  }

  /// Like `square(at:)`, but a little way off the board still counts as its edge.
  private func nearestSquare(to point: CGPoint, isTurned: Bool) -> Square? {
    let reach = gridFrame.width / CGFloat(Board.size)
    guard gridFrame.insetBy(dx: -reach, dy: -reach).contains(point) else { return nil }
    let inside = CGPoint(
      x: min(max(point.x, gridFrame.minX), gridFrame.maxX - 1),
      y: min(max(point.y, gridFrame.minY), gridFrame.maxY - 1))
    return square(at: inside, isTurned: isTurned)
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
    let others = model.rack(of: player).filter { $0.id != tile.id }
    let slot = frame.width / CGFloat(Rules.rackSize)
    let middle = model.tilesFaceAway(from: player) ? frame.midX - position.x : position.x - frame.midX
    let index = max(0, Int((middle / slot + CGFloat(others.count) / 2).rounded()))
    return others.indices.contains(index) ? others[index].id : nil
  }
}
