import SwiftUI

/// Solid, not glass: scores are content, and nothing here can be pressed.
struct SeatBackground: ViewModifier {
  let isCurrent: Bool
  let cornerRadius: CGFloat

  func body(content: Content) -> some View {
    let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    content
      .keepsTilesOff()
      .background(isCurrent ? .white.opacity(0.17) : .black.opacity(0.2), in: shape)
      .overlay {
        shape.strokeBorder(.white.opacity(isCurrent ? 0.5 : 0.08), lineWidth: 1)
      }
  }
}
