import SwiftUI
import VowelwoodCore

/// A narrow score card, for three players on an iPhone.
struct StackedScoreCard: View {
  @Environment(GameModel.self) private var model
  let player: Int

  var body: some View {
    let isCurrent = model.game.current == player && !model.game.isOver
    VStack(spacing: 2) {
      HStack(spacing: 6) {
        Circle().fill(Theme.color(of: player, in: model.game)).frame(width: 8, height: 8)
          .accessibilityHidden(true)
        Text(model.game.players[player].name)
          .font(.footnote.weight(.semibold))
          .lineLimit(1)
          .minimumScaleFactor(0.75)
        ClockText(player: player).font(.caption)
      }
      Text("\(model.game.players[player].score)")
        .font(.system(.title3, design: .rounded, weight: .bold))
        .monospacedDigit()
        .foregroundStyle(isCurrent ? Theme.gold : .white.opacity(0.9))
    }
    .foregroundStyle(.white)
    .frame(maxWidth: .infinity)
    .padding(.horizontal, 8)
    .padding(.vertical, 7)
    .modifier(SeatBackground(isCurrent: isCurrent, cornerRadius: 18))
    .dynamicTypeSize(...DynamicTypeSize.xLarge)
    .accessibilityElement(children: .combine)
    .accessibilityValue(isCurrent ? "Their turn" : "")
  }
}
