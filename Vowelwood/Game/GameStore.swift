import Foundation
import VowelwoodCore

/// Saves the game in progress, so it's still there after the app is closed.
struct GameStore {
  private let url = URL.applicationSupportDirectory.appending(path: "game.json")

  func load() -> Game? {
    guard let data = try? Data(contentsOf: url) else { return nil }
    return try? JSONDecoder().decode(Game.self, from: data)
  }

  func save(_ game: Game) {
    // Losing a save isn't worth interrupting a game for.
    try? FileManager.default.createDirectory(
      at: .applicationSupportDirectory, withIntermediateDirectories: true)
    try? JSONEncoder().encode(game).write(to: url, options: .atomic)
  }
}
