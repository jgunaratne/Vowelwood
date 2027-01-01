import SwiftUI
import VowelwoodCore

/// One line of the history.
struct TurnRow: View {
  @Environment(GameModel.self) private var model
  let turn: Turn

  var body: some View {
    HStack(spacing: 12) {
      Circle().fill(Theme.color(of: turn.player, in: model.game)).frame(width: 9, height: 9)
        .accessibilityHidden(true)
      VStack(alignment: .leading, spacing: 2) {
        Text(title).fontWeight(.semibold)
        Text(detail).font(.caption).foregroundStyle(.white.opacity(0.7))
      }
      Spacer()
      if turn.points > 0 {
        Text("+\(turn.points)").fontWeight(.semibold).monospacedDigit().foregroundStyle(Theme.gold)
      }
    }
    .accessibilityElement(children: .combine)
  }

  private var title: String {
    switch turn.action {
    case .played(let score, _): score.words.first?.word ?? ""
    case .swapped(let count): "Swapped \(count)"
    case .passed: "Passed"
    }
  }

  private var detail: String {
    let name = model.game.players[turn.player].name
    guard case .played(let score, _) = turn.action else { return name }
    let others = score.words.dropFirst().map { "\($0.word) \($0.points)" }
    return ([name] + others + (score.isBingo ? ["Bingo +50"] : [])).joined(separator: " · ")
  }
}
