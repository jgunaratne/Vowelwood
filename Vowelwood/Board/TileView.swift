import SwiftUI
import VowelwoodCore

/// The face of one wooden tile.
struct TileView: View {
  enum Highlight { case none, pending, lastMove, selected }

  let tile: Tile
  let size: CGFloat
  var highlight = Highlight.none

  private var ink: Color { tile.isBlank ? Theme.blankInk : Theme.ink }

  var body: some View {
    let radius = size * 0.17
    let depth = max(1, size * 0.07)
    ZStack {
      RoundedRectangle(cornerRadius: radius, style: .continuous)
        .fill(Color(red: 0.60, green: 0.46, blue: 0.25))
      RoundedRectangle(cornerRadius: radius, style: .continuous)
        .fill(
          LinearGradient(
            colors: [
              Color(red: 1.0, green: 0.98, blue: 0.91), Color(red: 0.95, green: 0.88, blue: 0.73),
            ], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .overlay {
          RoundedRectangle(cornerRadius: radius, style: .continuous)
            .strokeBorder(.white.opacity(0.7), lineWidth: max(0.5, size * 0.015))
        }
        .overlay { face }
        .padding(.bottom, depth)
      outline(radius: radius)
    }
    .frame(width: size, height: size)
    .shadow(color: .black.opacity(0.25), radius: size * 0.04, y: size * 0.03)
    .accessibilityElement()
    .accessibilityLabel(tile.spokenName)
  }

  @ViewBuilder private var face: some View {
    if let letter = tile.letter {
      Text(letter.text)
        .font(.system(size: size * 0.56, weight: .bold, design: .rounded))
        .foregroundStyle(ink)
        .offset(x: -size * 0.05, y: -size * 0.03)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .bottomTrailing) {
          Text("\(tile.points)")
            .font(.system(size: size * 0.25, weight: .bold, design: .rounded))
            .foregroundStyle(ink.opacity(0.85))
            .padding(.trailing, size * 0.09)
            .padding(.bottom, size * 0.03)
        }
    }
  }

  @ViewBuilder private func outline(radius: CGFloat) -> some View {
    switch highlight {
    case .none: EmptyView()
    case .pending, .selected:
      RoundedRectangle(cornerRadius: radius, style: .continuous)
        .strokeBorder(Theme.activeTile, lineWidth: max(1.5, size * 0.06))
    case .lastMove:
      RoundedRectangle(cornerRadius: radius, style: .continuous)
        .strokeBorder(Theme.lastMove, lineWidth: max(1.5, size * 0.055))
    }
  }
}

extension Tile {
  var spokenName: String {
    guard let letter else { return "Blank tile" }
    return isBlank ? "\(letter.text), blank" : "\(letter.text), \(points) points"
  }
}
