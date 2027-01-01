import SwiftUI

/// Solid, not glass: scores are content, and nothing here can be pressed.
struct SeatBackground: ViewModifier {
  let isCurrent: Bool
  let cornerRadius: CGFloat

  func body(content: Content) -> some View {
    let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    content
      .background(isCurrent ? Theme.action.opacity(0.88) : .black.opacity(0.22), in: shape)
      .overlay {
        shape.strokeBorder(isCurrent ? Theme.accent.opacity(0.8) : .white.opacity(0.08), lineWidth: 1)
      }
  }
}
