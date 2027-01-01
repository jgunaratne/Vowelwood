import SwiftUI
import VowelwoodCore

/// Everyone's scores, for layouts where nobody sits across the table.
struct ScoreStrip: View {
  @Environment(GameModel.self) private var model
  var columns = 4

  var body: some View {
    let count = model.game.players.count
    let isTight = count == 3 && columns < 3
    let perRow = isTight ? 3 : min(count, columns)
    LazyVGrid(
      columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: perRow), spacing: 8
    ) {
      ForEach(0..<count, id: \.self) { player in
        if isTight {
          StackedScoreCard(player: player)
        } else {
          ScoreCard(player: player, isCompact: true)
        }
      }
    }
  }
}
