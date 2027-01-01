import SwiftUI
import VowelwoodCore

/// Everything one player needs: score, status, rack and buttons.
struct PlayerPanel: View {
  enum Style {
    /// iPhone and narrow windows.
    case compact
    /// A tall iPad window.
    case regular
    /// A wide iPad window, all in one row.
    case wide
  }

  @Environment(GameModel.self) private var model

  let player: Int
  let style: Style
  let tileSize: CGFloat
  /// False when scores are shown somewhere else.
  var showsScore = true

  var body: some View {
    Group {
      switch style {
      case .compact: compact
      case .regular: regular
      case .wide: wide
      }
    }
    .rotationEffect(.degrees(model.isAcross(player) ? 180 : 0))
  }

  private var compact: some View {
    VStack(spacing: 8) {
      if showsScore {
        SeatHeader(player: player)
        PlayerControls(player: player)
        RackView(player: player, tileSize: tileSize)
      } else {
        StatusLine(player: player)
        RackView(player: player, tileSize: tileSize)
        PlayerControls(player: player)
      }
    }
  }

  private var regular: some View {
    VStack(spacing: 14) {
      HStack(spacing: 16) {
        if showsScore {
          ScoreCard(player: player).frame(width: 210)
        }
        StatusLine(player: player, alignment: .leading)
        PlayerControls(player: player)
      }
      RackView(player: player, tileSize: tileSize)
    }
  }

  private var wide: some View {
    HStack(spacing: 16) {
      VStack(alignment: .leading, spacing: 6) {
        ScoreCard(player: player)
        StatusLine(player: player, alignment: .leading)
      }
      .frame(maxWidth: .infinity)
      RackView(player: player, tileSize: tileSize)
      PlayerControls(player: player, isCompact: true)
        .frame(maxWidth: .infinity, alignment: .trailing)
    }
  }
}
