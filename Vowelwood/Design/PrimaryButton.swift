import SwiftUI

extension View {
  /// The main button of a screen: light glass with dark text.
  func primaryButton() -> some View {
    modifier(PrimaryButton())
  }
}

private struct PrimaryButton: ViewModifier {
  @Environment(\.isEnabled) private var isEnabled

  func body(content: Content) -> some View {
    content
      .buttonStyle(.glassProminent)
      .tint(Color(white: isEnabled ? 0.94 : 0.3))
      .foregroundStyle(isEnabled ? Theme.ink : .white.opacity(0.4))
  }
}
