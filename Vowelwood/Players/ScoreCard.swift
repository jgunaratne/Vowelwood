import SwiftUI
import VowelwoodCore

/// A player's name, clock and score.
struct ScoreCard: View {
  @Environment(GameModel.self) private var model

  let player: Int
  var isCompact = false

  var body: some View {
    let game = model.game
    let isCurrent = game.current == player && !game.isOver
    HStack(spacing: isCompact ? 8 : 12) {
      Circle()
        .fill(Theme.color(of: player, in: game))
        .frame(width: 9, height: 9)
        .accessibilityHidden(true)
      VStack(alignment: .leading, spacing: 1) {
        Text(game.players[player].name)
          .font(.subheadline.weight(.semibold))
          .lineLimit(1)
          .minimumScaleFactor(0.75)
        detail
          .font(.caption)
          .foregroundStyle(.white.opacity(0.75))
          .lineLimit(1)
      }
      Spacer(minLength: 4)
      Text("\(game.players[player].score)")
        .font(.system(isCompact ? .title3 : .title2, design: .rounded, weight: .bold))
        .monospacedDigit()
        .lineLimit(1)
        .fixedSize()
        .foregroundStyle(isCurrent ? Theme.gold : .white.opacity(0.9))
        .contentTransition(.numericText(value: Double(game.players[player].score)))
        .animation(.snappy, value: game.players[player].score)
    }
    .foregroundStyle(.white)
    .padding(.horizontal, isCompact ? 12 : 16)
    .padding(.vertical, 7)
    .modifier(SeatBackground(isCurrent: isCurrent, cornerRadius: 18))
    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    .accessibilityElement(children: .combine)
    .accessibilityValue(isCurrent ? "Their turn" : "")
  }

  @ViewBuilder private var detail: some View {
    let seat = model.game.players[player]
    if seat.secondsLeft != nil {
      ClockText(player: player)
    } else if let level = seat.level {
      Text(model.isThinking ? "Thinking…" : level.name)
    } else {
      Text("\(seat.rack.count) \(seat.rack.count == 1 ? "tile" : "tiles")")
    }
  }
}
