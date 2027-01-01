import SwiftUI
import VowelwoodCore

struct UnseenTilesView: View {
  @Environment(GameModel.self) private var model

  var body: some View {
    let bagCount = model.game.bag.count
    let viewer = model.game.players.firstIndex(where: \.isComputer) == nil ? model.game.current : 0
    let unseen = model.game.unseenTiles(by: viewer)
    let counts = Dictionary(grouping: unseen, by: { $0.isBlank ? nil : $0.letter }).mapValues(\.count)
    ScrollView {
      VStack(alignment: .leading, spacing: 18) {
        Text("\(bagCount) in the bag and \(unseen.count - bagCount) on other racks")
          .font(.subheadline)
          .foregroundStyle(.white.opacity(0.8))
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 52), spacing: 10)], spacing: 14) {
          ForEach(Letter.all, id: \.self) { letter in
            cell(Tile(id: 0, isBlank: false, letter: letter), count: counts[letter] ?? 0)
          }
          cell(Tile(id: 0, isBlank: true), count: counts[nil] ?? 0)
        }
      }
      .padding(20)
    }
    .navigationTitle("Tiles Left")
    .navigationBarTitleDisplayMode(.inline)
    .toolbar { CloseButton() }
  }

  private func cell(_ tile: Tile, count: Int) -> some View {
    VStack(spacing: 5) {
      TileView(tile: tile, size: 42)
      Text("\(count)").font(.subheadline.weight(.semibold)).monospacedDigit()
    }
    .opacity(count == 0 ? 0.35 : 1)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("\(tile.letter?.text ?? "Blank"), \(count) left")
  }
}
