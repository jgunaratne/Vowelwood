import SwiftUI
import VowelwoodCore

/// A player's buttons: shuffle, take back, swap, pass and play.
struct PlayerControls: View {
  @Environment(GameModel.self) private var model

  @Environment(GameSettings.self) private var settings

  let player: Int
  var isCompact = false

  private var canAct: Bool { model.canAct(player) && model.prompt == nil }
  private var iconWidth: CGFloat { isCompact ? 42 : 48 }

  var body: some View {
    GlassEffectContainer(spacing: 8) {
      HStack(spacing: 8) {
        if model.swapSelection != nil, player == model.game.current {
          swapButtons
        } else {
          turnButtons
        }
      }
    }
    .dynamicTypeSize(...DynamicTypeSize.xLarge)
    .fixedSize()
    .onChange(of: settings.showsHintButton) { model.hints.clear() }
  }

  @ViewBuilder private var turnButtons: some View {
    HStack(spacing: 0) {
      icon("shuffle", "Shuffle tiles", "shuffle", isEnabled: model.prompt != .handOver && !model.game.isOver)
      {
        model.shuffleRack(of: player)
      }
      icon(
        "recall", "Take tiles back", "arrow.uturn.backward", isEnabled: canAct && !model.pending.isEmpty
      ) {
        model.recallAll()
      }
      icon("swap", "Swap tiles", "arrow.triangle.2.circlepath", isEnabled: canAct && model.game.canSwap) {
        model.startSwap()
      }
      icon("pass", "Pass", "forward.end", isEnabled: canAct) {
        model.askToPass()
      }
      if settings.showsHintButton {
        icon("hint", "Hint", "lightbulb", isEnabled: canAct && model.hints.state != .searching) {
          model.showHint()
        }
      }
    }
    .padding(.horizontal, 4)
    .glassEffect(.regular.interactive(), in: .capsule)

    Button {
      withAnimation(.snappy) { model.play() }
    } label: {
      Label("Play", systemImage: "checkmark")
        .fontWeight(.semibold)
        .frame(minHeight: 30)
    }
    .buttonStyle(.glassProminent)
    .tint(Theme.action)
    .disabled(!canAct || !model.canPlay)
    .accessibilityIdentifier("play-\(player)")
  }

  @ViewBuilder private var swapButtons: some View {
    let count = model.swapSelection?.count ?? 0
    Button {
      withAnimation(.snappy) { model.cancelSwap() }
    } label: {
      Text("Cancel").frame(minHeight: 30)
    }
    .buttonStyle(.glass)

    Button {
      withAnimation(.snappy) { model.confirmSwap() }
    } label: {
      Text(count == 0 ? "Swap" : "Swap \(count)")
        .fontWeight(.semibold)
        .monospacedDigit()
        .frame(minHeight: 30)
    }
    .buttonStyle(.glassProminent)
    .tint(Theme.action)
    .disabled(count == 0)
  }

  private func icon(
    _ id: String, _ title: String, _ symbol: String, isEnabled: Bool, action: @escaping () -> Void
  ) -> some View {
    Button {
      withAnimation(.snappy) { action() }
    } label: {
      Label(title, systemImage: symbol)
        .labelStyle(.iconOnly)
        .font(.system(size: 18, weight: .medium))
        .foregroundStyle(.white.opacity(isEnabled ? 1 : 0.35))
        .frame(width: iconWidth, height: 44)
        .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .disabled(!isEnabled)
    .help(title)
    .accessibilityIdentifier("\(id)-\(player)")
  }
}
