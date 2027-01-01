import SwiftUI
import VowelwoodCore

/// The empty board: frame, squares and the letters and numbers on the edge.
struct BoardSquares: View {
  let margin: CGFloat
  let cell: CGFloat

  var body: some View {
    Canvas { context, _ in
      for index in 0..<(Board.size * Board.size) {
        draw(Square(index: index), in: &context)
      }
      for index in 0..<Board.size {
        let middle = margin + (CGFloat(index) + 0.5) * cell
        drawEdge(String(UnicodeScalar(UInt8(65 + index))), at: CGPoint(x: middle, y: margin / 2), in: context)
        drawEdge("\(index + 1)", at: CGPoint(x: margin / 2, y: middle), in: context)
      }
    }
    .background(Theme.boardFrame, in: .rect(cornerRadius: margin * 1.15, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: margin * 1.15, style: .continuous)
        .strokeBorder(.white.opacity(0.16), lineWidth: 1)
    }
    .shadow(color: .black.opacity(0.35), radius: 18, y: 10)
    .accessibilityHidden(true)
  }

  private func draw(_ square: Square, in context: inout GraphicsContext) {
    let gap = max(0.75, cell * 0.018)
    let rect = CGRect(
      x: margin + CGFloat(square.column) * cell, y: margin + CGFloat(square.row) * cell,
      width: cell, height: cell
    ).insetBy(dx: gap, dy: gap)
    let path = Path(roundedRect: rect, cornerRadius: cell * 0.13, style: .continuous)
    context.fill(path, with: .color(square.premium?.fill ?? Theme.square))

    guard let premium = square.premium else { return }
    let center = CGPoint(x: rect.midX, y: rect.midY)
    if square == Board.center {
      let star = Text(Image(systemName: "star.fill")).font(.system(size: cell * 0.48))
      context.draw(star.foregroundStyle(premium.ink), at: center)
    } else {
      let label = Text(premium.label).font(.system(size: cell * 0.33, weight: .bold))
      context.draw(label.foregroundStyle(premium.ink), at: center)
    }
  }

  private func drawEdge(_ text: String, at point: CGPoint, in context: GraphicsContext) {
    let label = Text(text).font(.system(size: max(8, margin * 0.48), weight: .semibold))
    context.draw(label.foregroundStyle(.white.opacity(0.75)), at: point)
  }
}
