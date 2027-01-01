import SwiftUI
import VowelwoodCore

/// The time a player has left, if the game has a clock.
struct ClockText: View {
  @Environment(GameModel.self) private var model
  let player: Int

  var body: some View {
    if let seconds = model.game.players[player].secondsLeft {
      let time = Duration.seconds(abs(seconds)).formatted(.time(pattern: .minuteSecond))
      Text(seconds < 0 ? "−\(time)" : time)
        .monospacedDigit()
        .lineLimit(1)
        .fixedSize()
        .foregroundStyle(seconds < 60 ? Theme.problem : .white.opacity(0.8))
    }
  }
}
