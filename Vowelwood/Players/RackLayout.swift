import CoreGraphics
import VowelwoodCore

/// Where tiles sit in a rack. The tiles are centered, with room for seven.
struct RackLayout {
  /// How far a selected tile moves up, compared to its size.
  static let selectedRise: CGFloat = 0.14

  let tileSize: CGFloat

  var spacing: CGFloat { tileSize * 0.14 }
  var width: CGFloat { (tileSize + spacing) * CGFloat(Rules.rackSize) - spacing }

  /// How far a tile is from the middle of the rack.
  func offset(ofTile index: Int, count: Int) -> CGFloat {
    (CGFloat(index) - CGFloat(count - 1) / 2) * (tileSize + spacing)
  }
}
