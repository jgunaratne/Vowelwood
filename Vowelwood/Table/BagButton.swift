import SwiftUI
import VowelwoodCore

/// How many tiles are left. Opens the list of unseen tiles.
struct BagButton: View {
  @Environment(GameModel.self) private var model

  var body: some View {
    let count = model.game.bag.count
    Button {
      model.sheet = .tiles
    } label: {
      // A plain stack, because toolbars drop the title of a Label.
      HStack(spacing: 6) {
        Image(systemName: "bag.fill").foregroundStyle(Theme.gold)
        Text("\(count)").fontWeight(.semibold).monospacedDigit()
      }
    }
    .accessibilityLabel("\(count) tiles in the bag")
    .accessibilityHint("Shows the tiles you haven’t seen")
    .help("Tiles left")
  }
}
