import SwiftUI
import VowelwoodCore

/// Name, status and score in one line, for two players sharing an iPhone.
struct SeatHeader: View {
  @Environment(GameModel.self) private var model
  let player: Int

  var body: some View {
    let isCurrent = model.game.current == player && !model.game.isOver
    HStack(spacing: 8) {
      Circle().fill(Theme.color(of: player, in: model.game)).frame(width: 8, height: 8)
        .accessibilityHidden(true)
      Text(model.game.players[player].name)
        .font(.subheadline.weight(.semibold))
        .lineLimit(1)
        .layoutPriority(1)
      StatusLine(player: player, alignment: .leading, isCompact: true)
      ClockText(player: player).font(.footnote)
      Text("\(model.game.players[player].score)")
        .font(.system(.title3, design: .rounded, weight: .bold))
        .monospacedDigit()
        .fixedSize()
        .foregroundStyle(isCurrent ? Theme.gold : .white.opacity(0.9))
        .contentTransition(.numericText(value: Double(model.game.players[player].score)))
    }
    .foregroundStyle(.white)
    .padding(.horizontal, 14)
    .frame(height: 34)
    .modifier(SeatBackground(isCurrent: isCurrent, cornerRadius: 17))
    .dynamicTypeSize(...DynamicTypeSize.xLarge)
  }
}
