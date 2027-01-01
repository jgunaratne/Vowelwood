import SwiftUI
import VowelwoodCore

struct ResultsView: View {
  @Environment(GameModel.self) private var model
  @Environment(\.dismiss) private var dismiss

  private var title: String {
    let winners = model.game.winners
    guard winners.count == 1, let winner = winners.first else { return "It’s a Tie" }
    let name = model.game.players[winner].name
    return name == "You" ? "You Win!" : "\(name) Wins"
  }

  var body: some View {
    List {
      Section {
        ForEach(model.game.standings, id: \.self) { player in
          HStack(spacing: 12) {
            Circle().fill(Theme.color(of: player, in: model.game)).frame(width: 11, height: 11)
              .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
              Text(model.game.players[player].name).fontWeight(.semibold)
              if let change = change(for: player) {
                Text(change).font(.caption).foregroundStyle(.white.opacity(0.8))
              }
            }
            Spacer()
            Text("\(model.game.players[player].score)")
              .font(.system(.title2, design: .rounded, weight: .bold))
              .monospacedDigit()
          }
          .accessibilityElement(children: .combine)
        }
      }
      if let best = model.game.turns.max(by: { $0.points < $1.points }), best.points > 0 {
        Section {
          TurnRow(turn: best)
        } header: {
          Text("Best Play").foregroundStyle(.white.opacity(0.85))
        }
      }
    }
    .contentMargins(.top, 8, for: .scrollContent)
    .navigationTitle(title)
    .navigationBarTitleDisplayMode(.inline)
    .toolbar { CloseButton() }
    .safeAreaInset(edge: .bottom) {
      HStack(spacing: 10) {
        Button {
          model.sheet = .newGame
        } label: {
          Text("Change Setup").frame(maxWidth: .infinity, minHeight: 34)
        }
        .buttonStyle(.glass)
        Button {
          model.rematch()
        } label: {
          Text("Play Again").fontWeight(.semibold).frame(maxWidth: .infinity, minHeight: 34)
        }
        .buttonStyle(.glassProminent)
        .tint(Theme.action)
      }
      .controlSize(.large)
      .padding(.horizontal, 20)
      .padding(.bottom, 12)
    }
  }

  private func change(for player: Int) -> String? {
    guard model.game.adjustments.indices.contains(player) else { return nil }
    let change = model.game.adjustments[player]
    guard change != 0 else { return nil }
    return change > 0 ? "Includes +\(change) for leftover tiles" : "Includes −\(-change) at the end"
  }
}
