import SwiftUI
import VowelwoodCore

@main
struct VowelwoodApp: App {
  @State private var settings: GameSettings
  @State private var model: GameModel

  init() {
    let settings = GameSettings()
    _settings = State(initialValue: settings)
    _model = State(initialValue: Self.makeModel(settings: settings))
  }

  var body: some Scene {
    WindowGroup {
      TableScreen()
        .environment(model)
        .environment(settings)
        .preferredColorScheme(.dark)
    }
  }

  private static func makeModel(settings: GameSettings) -> GameModel {
    #if DEBUG
      if let sample = SampleGames.modelFromLaunchArguments(settings: settings) { return sample }
    #endif
    return GameModel(
      settings: settings, store: GameStore(),
      suggestedSetup: .suggested(for: UIDevice.current.userInterfaceIdiom))
  }
}
