import SwiftUI
import VowelwoodCore

/// Arranges the table for the space it has, whatever the device.
struct TableLayout: View {
  @Environment(GameModel.self) private var model
  let size: CGSize

  private var isNarrow: Bool { size.width < 640 }
  private var isWide: Bool { size.width >= 960 && size.width > size.height }

  var body: some View {
    if model.usesTabletop {
      if isWide { wideTabletop } else { tallTabletop }
    } else {
      if isWide { besideBoard } else { belowBoard }
    }
  }

  private var sidePadding: CGFloat { isNarrow ? 10 : 24 }

  /// The largest rack tile that fits the width, within reason.
  private var tileSize: CGFloat {
    let available = size.width - sidePadding * 2 - 24
    return max(20, min(isNarrow ? 46 : 60, available / (7 * 1.14)))
  }

  private var tallTabletop: some View {
    let style: PlayerPanel.Style = isNarrow ? .compact : .regular
    return VStack(spacing: isNarrow ? 8 : 16) {
      PlayerPanel(player: 1, style: style, tileSize: tileSize)
      TableBar()
      BoardView().frame(maxHeight: .infinity)
      PlayerPanel(player: 0, style: style, tileSize: tileSize)
    }
    .padding(.horizontal, sidePadding)
    .padding(.vertical, 8)
  }

  private var wideTabletop: some View {
    VStack(spacing: 12) {
      PlayerPanel(player: 1, style: .wide, tileSize: 50)
      BoardView()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .trailing) { TableBar(isVertical: true) }
      PlayerPanel(player: 0, style: .wide, tileSize: 50)
    }
    .padding(.horizontal, sidePadding)
    .padding(.vertical, 10)
  }

  private var belowBoard: some View {
    VStack(spacing: isNarrow ? 12 : 18) {
      ScoreStrip(columns: isNarrow ? 2 : 4)
      BoardView().frame(maxHeight: .infinity)
      PlayerPanel(
        player: model.bottomPlayer, style: isNarrow ? .compact : .regular, tileSize: tileSize,
        showsScore: false)
    }
    .padding(.horizontal, sidePadding)
    .padding(.vertical, 8)
  }

  private var besideBoard: some View {
    HStack(spacing: 28) {
      BoardView()
      VStack(spacing: 18) {
        ScoreStrip(columns: 2)
        RecentTurns()
        PlayerPanel(player: model.bottomPlayer, style: .compact, tileSize: 46, showsScore: false)
      }
      .frame(width: 392)
    }
    .frame(maxWidth: .infinity)
    .padding(.horizontal, sidePadding)
    .padding(.vertical, 12)
  }
}
