import SwiftUI
import VowelwoodCore

struct SheetContent: View {
  let sheet: GameModel.Sheet

  var body: some View {
    NavigationStack {
      switch sheet {
      case .newGame: NewGameView()
      case .tiles: UnseenTilesView()
      case .history: HistoryView()
      case .rules: RulesView()
      case .settings: SettingsView()
      case .results: ResultsView()
      }
    }
    .presentationDetents(needsFullHeight ? [.large] : [.medium, .large])
    .presentationDragIndicator(.visible)
    .preferredColorScheme(.dark)
  }

  /// Forms and the rules don't fit in half a screen.
  private var needsFullHeight: Bool {
    switch sheet {
    case .newGame, .rules, .settings: true
    case .tiles, .history, .results: false
    }
  }
}
