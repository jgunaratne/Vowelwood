import SwiftUI
import VowelwoodCore

/// The latest turns, next to the board on a wide screen.
struct RecentTurns: View {
  @Environment(GameModel.self) private var model

  var body: some View {
    ScrollView {
      LazyVStack(spacing: 14) {
        ForEach(model.game.turns.reversed()) { TurnRow(turn: $0) }
      }
      .padding(16)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .overlay {
      if model.game.turns.isEmpty {
        Text("Words you play appear here")
          .font(.subheadline)
          .foregroundStyle(.white.opacity(0.7))
      }
    }
    .foregroundStyle(.white)
    .background(.black.opacity(0.22), in: .rect(cornerRadius: 22, style: .continuous))
  }
}
