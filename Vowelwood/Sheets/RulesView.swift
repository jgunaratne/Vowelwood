import SwiftUI

struct RulesView: View {
  var body: some View {
    List {
      Section("Your Turn") {
        rule(
          "hand.draw",
          "Drag tiles to the board, or tap a tile and then a square. You can also leave tiles beside the board while you think."
        )
        rule("star", "The first word covers the star. Every word after that must connect.")
        rule("arrow.uturn.backward", "Tap a tile you just placed to take it back.")
        rule("lightbulb", "Stuck? A hint shows a word you can play. Ask again for another one.")
        rule("arrow.triangle.2.circlepath", "Swap tiles instead of playing while the bag has 7 or more.")
      }
      Section("Scoring") {
        rule("square.grid.3x3", "DL and TL multiply a letter. DW and TW multiply the word. Each counts once.")
        rule("square.dashed", "A blank can be any letter, and scores nothing.")
        rule("sparkles", "Use all 7 tiles in one turn for 50 extra points.")
      }
      Section("Ending") {
        rule("flag.checkered", "The game ends when the bag is empty and someone uses their last tile.")
        rule(
          "minus.circle", "You lose the value of the tiles you still hold. The player who finished gains it.")
        rule(
          "forward.end",
          "It also ends when everyone passes twice in a row, or after three rounds without points.")
      }
    }
    .navigationTitle("How to Play")
    .navigationBarTitleDisplayMode(.inline)
    .toolbar { CloseButton() }
  }

  private func rule(_ symbol: String, _ text: String) -> some View {
    Label {
      Text(text)
    } icon: {
      Image(systemName: symbol).foregroundStyle(.white.opacity(0.75))
    }
  }
}
