import SwiftUI
import VowelwoodCore

/// A tile put down on the table, next to the board. It's still in its player's hand.
struct LooseTile: Identifiable, Equatable {
  let tile: Tile
  let player: Int
  /// Relative to the table, so it keeps its place when the device turns.
  var position: UnitPoint

  var id: Int { tile.id }
}
