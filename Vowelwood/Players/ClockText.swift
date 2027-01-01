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
        .fontWeight(seconds < 60 ? .bold : .regular)
        .foregroundStyle(.white.opacity(seconds < 60 ? 1 : 0.8))
    }
  }
}
