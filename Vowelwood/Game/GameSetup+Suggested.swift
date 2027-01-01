import UIKit
import VowelwoodCore

extension GameSetup {
  /// What New Game offers first. An iPhone is small to share across a table, so face to face starts switched
  /// off there.
  static func suggested(for device: UIUserInterfaceIdiom) -> GameSetup {
    var setup = GameSetup()
    setup.mode = .computer
    setup.isTabletop = device == .pad
    return setup
  }
}
