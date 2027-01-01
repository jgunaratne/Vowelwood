import SwiftUI
import VowelwoodCore

struct HistoryView: View {
  @Environment(GameModel.self) private var model

  var body: some View {
    List(model.game.turns.reversed()) { TurnRow(turn: $0) }
      .overlay {
        if model.game.turns.isEmpty {
          ContentUnavailableView(
            "No Turns Yet", systemImage: "clock.arrow.circlepath",
            description: Text("Words you play appear here."))
        }
      }
      .contentMargins(.top, 8, for: .scrollContent)
      .navigationTitle("History")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar { CloseButton() }
  }
}
