import SwiftUI
import VowelwoodCore

/// The toolbar in the middle of the table, shared by both players.
struct TableBar: View {
  @Environment(GameModel.self) private var model
  var isVertical = false

  var body: some View {
    let layout =
      isVertical ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
    GlassEffectContainer(spacing: 10) {
      layout {
        BagButton()
          .buttonStyle(.plain)
          .font(.subheadline.weight(.semibold))
          .padding(.horizontal, 14)
          .frame(minWidth: 48, minHeight: 44)
          .contentShape(.capsule)
          .glassEffect(.regular.interactive(), in: .capsule)
        buttons
          .glassEffect(.regular.interactive(), in: .capsule)
      }
    }
    .foregroundStyle(.white)
    .dynamicTypeSize(...DynamicTypeSize.xLarge)
    .fixedSize()
    .keepsTilesOff()
  }

  private var buttons: some View {
    let layout =
      isVertical ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
    return layout {
      icon("Turn Board", "rotate.right") { model.isBoardTurned.toggle() }
      icon("History", "clock.arrow.circlepath") { model.sheet = .history }
      icon("New Game", "plus") { model.sheet = .newGame }
      Menu {
        Button("How to Play", systemImage: "questionmark.circle") { model.sheet = .rules }
        Button("Settings", systemImage: "gearshape") { model.sheet = .settings }
      } label: {
        iconLabel("More", "ellipsis")
      }
      .buttonStyle(.plain)
    }
    .padding(isVertical ? .vertical : .horizontal, 4)
  }

  private func icon(_ title: String, _ symbol: String, action: @escaping () -> Void) -> some View {
    Button(action: action) { iconLabel(title, symbol) }
      .buttonStyle(.plain)
      .help(title)
  }

  private func iconLabel(_ title: String, _ symbol: String) -> some View {
    Label(title, systemImage: symbol)
      .labelStyle(.iconOnly)
      .font(.system(size: 18, weight: .medium))
      .frame(width: 48, height: 44)
      .contentShape(.rect)
  }
}
