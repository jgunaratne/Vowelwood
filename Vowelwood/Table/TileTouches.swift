import SwiftUI
import VowelwoodCore

extension View {
  /// Lets a player tap a tile, or pick it up and drag it.
  ///
  /// One gesture does both, so the tile reacts as soon as it's touched.
  /// - Parameters:
  ///   - canDrag: False if tiles can only be tapped.
  ///   - tile: The tile at a touched point, if there is one.
  ///   - tap: Called when the finger lifts without having moved.
  func tileTouches(
    of player: Int, isEnabled: Bool = true, canDrag: Bool, tile: @escaping (CGPoint) -> Tile?,
    tap: @escaping (CGPoint) -> Void
  ) -> some View {
    modifier(
      TileTouches(player: player, isEnabled: isEnabled, canDrag: canDrag, tile: tile, tap: tap))
  }
}

private struct TileTouches: ViewModifier {
  @Environment(DragModel.self) private var drag
  @Environment(GameModel.self) private var model
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var source = UUID()
  /// Unlike `onEnded`, this also resets when the system interrupts the touch.
  @GestureState private var isTouching = false

  let player: Int
  let isEnabled: Bool
  let canDrag: Bool
  let tile: (CGPoint) -> Tile?
  let tap: (CGPoint) -> Void

  func body(content: Content) -> some View {
    content
      .gesture(
        DragGesture(minimumDistance: 0, coordinateSpace: DragModel.space)
          .updating($isTouching) { _, isTouching, _ in isTouching = true }
          .onChanged { touch in
            guard canDrag, let tile = tile(touch.startLocation) else { return }
            drag.move(
              tile, of: player, from: source, startedAt: touch.startLocation, to: touch.location,
              model: model)
          }
          .onEnded(end),
        isEnabled: isEnabled
      )
      .onChange(of: isTouching) {
        guard !isTouching else { return }
        // After a normal end the tile is already on its way, and this does nothing.
        Task { drag.cancel(from: source, model: model, isAnimated: !reduceMotion) }
      }
      .onDisappear { drag.cancel(from: source, model: model, isAnimated: false) }
  }

  private func end(_ touch: DragGesture.Value) {
    if drag.source == source, drag.hasMoved {
      drag.drop(from: source, model: model, isAnimated: !reduceMotion)
    } else if hypot(touch.translation.width, touch.translation.height) < 10 {
      withAnimation(DragModel.settling) { tap(touch.startLocation) }
      drag.cancel(from: source, model: model, isAnimated: !reduceMotion)
    }
  }
}
