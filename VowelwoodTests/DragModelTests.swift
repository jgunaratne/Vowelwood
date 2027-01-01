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
    drag.cancel(from: finger, model: model, isAnimated: false)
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
    drag.drop(from: other, model: model, isAnimated: false)
    #expect(drag.tile == first)
    #expect(drag.position == CGPoint(x: 200, y: 350))
  }

  @Test func dropJustOffTheBoardLandsOnItsEdge() {
    let dragged = tile
    move(dragged, x: 40, y: 350)
    drag.drop(from: finger, model: model, isAnimated: false)
    #expect(model.pending.map(\.square) == [Square(row: 7, column: 0)])
  }

  /// Wherever a tile is dropped, it's on the board or in the rack afterwards.
  @Test func tilesAreNeverLeftAnywhereElse() {
    for x in stride(from: CGFloat(0), through: 400, by: 20) {
      for y in stride(from: CGFloat(0), through: 800, by: 20) {
        move(tile, x: x, y: y)
        drag.drop(from: finger, model: model, isAnimated: false)
        #expect(drag.tile == nil)
        #expect(model.rack(of: 0).count + model.pending.count == 7)

        // And a tile taken from the board comes back to the rack.
        if let placed = model.pending.first {
          move(placed.tile, x: 200, y: 600)
          drag.drop(from: finger, model: model, isAnimated: false)
          #expect(model.pending.isEmpty)
        }
      }
    }
  }

  @Test func tileGlidesToTheMiddleOfItsSquare() {
    move(tile, x: 205, y: 343)
    #expect(drag.spot.size == 44)
    drag.drop(from: finger, model: model, isAnimated: true)
    #expect(drag.position == CGPoint(x: 200, y: 350))
    #expect(drag.spot.size < 20)

    // Picking up another tile right away works.
    move(tile, x: 90, y: 90, finger: UUID())
    #expect(!drag.isSettling)
    #expect(drag.tile == tile)
  }
}
