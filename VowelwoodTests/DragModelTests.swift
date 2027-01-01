import Foundation
import Testing
import VowelwoodCore

@testable import Vowelwood

@MainActor
struct DragModelTests {
  private let model: GameModel
  private let drag = DragModel()
  private let finger = UUID()

  init() throws {
    let settings = GameSettings(defaults: try #require(UserDefaults(suiteName: UUID().uuidString)))
    settings.playsSounds = false
    model = GameModel(settings: settings, game: Game(setup: GameSetup()))
    drag.tableSize = CGSize(width: 400, height: 800)
    drag.gridFrame = CGRect(x: 50, y: 200, width: 300, height: 300)
    drag.rackFrames[0] = CGRect(x: 50, y: 700, width: 300, height: 44)
  }

  private var tile: Tile { model.rack(of: 0)[0] }

  private func move(_ tile: Tile, x: CGFloat, y: CGFloat, finger: UUID? = nil) {
    drag.move(tile, of: 0, from: finger ?? self.finger, to: CGPoint(x: x, y: y), model: model)
  }

  @Test func tileStaysUnderTheFinger() {
    move(tile, x: 200, y: 350)
    #expect(drag.position == CGPoint(x: 200, y: 350))
    #expect(drag.hoverSquare == Board.center)
  }

  @Test func interruptedDragPutsTheTileBack() {
    move(tile, x: 200, y: 350)
    drag.cancel(from: finger)
    #expect(drag.tile == nil)
    #expect(model.rack(of: 0).count == 7)

    // The next drag works as usual.
    move(tile, x: 200, y: 350, finger: UUID())
    #expect(drag.tile != nil)
  }

  @Test func secondFingerIsIgnored() {
    let first = tile
    move(first, x: 200, y: 350)
    let other = UUID()
    move(model.rack(of: 0)[1], x: 90, y: 90, finger: other)
    drag.drop(from: other, model: model)
    #expect(drag.tile == first)
    #expect(drag.position == CGPoint(x: 200, y: 350))
  }

  @Test func tilesCannotCoverButtons() {
    drag.coveredFrames[UUID()] = CGRect(x: 0, y: 560, width: 400, height: 44)
    move(tile, x: 200, y: 580)
    drag.drop(from: finger, model: model)
    #expect(model.loose.isEmpty)
    #expect(drag.tile == nil)

    move(tile, x: 200, y: 100)
    drag.drop(from: finger, model: model)
    #expect(model.loose.count == 1)
  }
}
