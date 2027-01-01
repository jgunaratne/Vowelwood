import SwiftUI
import VowelwoodCore

/// The whole game: board, players, toolbar and everything that opens from it.
struct TableScreen: View {
  @Environment(GameModel.self) private var model
  @Environment(\.scenePhase) private var scenePhase
  @State private var drag = DragModel()

  var body: some View {
    @Bindable var model = model
    NavigationStack {
      GeometryReader { geometry in
        TableLayout(size: geometry.size)
          .frame(width: geometry.size.width, height: geometry.size.height)
          .overlay { LooseTiles(tableSize: geometry.size) }
          .overlay { PromptView() }
          .overlay(alignment: .topLeading) { DraggedTile(tableWidth: geometry.size.width) }
          .coordinateSpace(DragModel.space)
          .onChange(of: geometry.size, initial: true) { drag.tableSize = geometry.size }
      }
      .background { TableBackground() }
      .toolbar { toolbar }
      // Across a table, the buttons belong in the middle where both can reach them.
      .toolbarVisibility(model.usesTabletop ? .hidden : .visible, for: .navigationBar)
      .navigationBarTitleDisplayMode(.inline)
    }
    .environment(drag)
    // Racks are close to the edges. Without this, iOS holds back touches there to look for swipes.
    .defersSystemGestures(on: .all)
    .sheet(item: $model.sheet) { SheetContent(sheet: $0) }
    .task { await model.runClock() }
    .onChange(of: scenePhase) {
      model.isActive = scenePhase == .active
      if scenePhase != .active {
        drag.cancel()
        model.save()
      }
    }
  }

  @ToolbarContentBuilder private var toolbar: some ToolbarContent {
    ToolbarItem(placement: .topBarLeading) { BagButton() }
    ToolbarItem(placement: .topBarTrailing) {
      Button("History", systemImage: "clock.arrow.circlepath") { model.sheet = .history }
    }
    ToolbarSpacer(.fixed, placement: .topBarTrailing)
    ToolbarItemGroup(placement: .topBarTrailing) {
      Button("New Game", systemImage: "plus") { model.sheet = .newGame }
      Menu("More", systemImage: "ellipsis") {
        Button("Turn Board", systemImage: "rotate.right") { model.isBoardTurned.toggle() }
        Button("How to Play", systemImage: "questionmark.circle") { model.sheet = .rules }
        Button("Settings", systemImage: "gearshape") { model.sheet = .settings }
      }
    }
  }
}
