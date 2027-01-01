import SwiftUI
import VowelwoodCore

struct StatusLine: View {
  @Environment(GameModel.self) private var model
  let player: Int
  var alignment = Alignment.center
  var isCompact = false

  var body: some View {
    let status = model.status(for: player)
    HStack(spacing: 6) {
      switch status.tone {
      case .normal: EmptyView()
      case .good: Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.accent)
      case .problem: Image(systemName: "exclamationmark.circle.fill").foregroundStyle(Theme.problem)
      }
      Text(status.text)
        .lineLimit(isCompact ? 1 : 2)
        .minimumScaleFactor(isCompact ? 0.7 : 0.8)
    }
    .font(isCompact ? .footnote : .subheadline.weight(.medium))
    .foregroundStyle(.white.opacity(0.92))
    .frame(maxWidth: .infinity, alignment: alignment)
    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    .animation(.snappy(duration: 0.2), value: status)
    .accessibilityElement(children: .combine)
  }
}
