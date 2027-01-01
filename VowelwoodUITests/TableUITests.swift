import XCTest

final class TableUITests: XCTestCase {
  @MainActor private var app: XCUIApplication { XCUIApplication() }

  override func setUp() {
    continueAfterFailure = false
  }

  @MainActor
  private func launch(_ arguments: String) {
    let app = XCUIApplication()
    app.launchArguments = arguments.split(separator: " ").map(String.init)
    app.launch()
  }

  @MainActor
  private func snapshot(_ name: String) {
    let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
    attachment.name = name
    attachment.lifetime = .keepAlways
    add(attachment)
  }

  /// The middle of a square. Dragged tiles float above the finger by `lift`.
  @MainActor
  private func square(_ column: Int, _ row: Int, lift: CGFloat = 0) -> XCUICoordinate {
    let board = app.descendants(matching: .any)["board"].firstMatch
    return board.coordinate(
      withNormalizedOffset: CGVector(dx: (Double(column) + 0.5) / 15, dy: (Double(row) + 0.5) / 15)
    ).withOffset(CGVector(dx: 0, dy: lift))
  }

  @MainActor
  private func drag(_ tile: String, in rack: String, to target: XCUICoordinate) {
    let tile = app.descendants(matching: .any)[rack].firstMatch.buttons[tile].firstMatch
    XCTAssertTrue(tile.waitForExistence(timeout: 5))
    tile.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).press(
      forDuration: 0.05, thenDragTo: target, withVelocity: .slow, thenHoldForDuration: 0.2)
  }

  @MainActor
  private func expectText(_ text: String, line: UInt = #line) {
    let match = app.descendants(matching: .any).matching(
      NSPredicate(format: "label CONTAINS %@", text))
    XCTAssertTrue(match.firstMatch.waitForExistence(timeout: 5), "Missing: \(text)", line: line)
  }

  @MainActor
  func testBothSidesOfTheTablePlay() {
    launch("-sample tabletop")
    snapshot("tabletop-start")
    drag("P, 3 points", in: "rack-0", to: square(6, 7, lift: 34))
    drag("A, 1 points", in: "rack-0", to: square(7, 7, lift: 34))
    drag("W, 4 points", in: "rack-0", to: square(8, 7, lift: 34))
    expectText("PAW for 16 points")
    snapshot("tabletop-preview")
    app.buttons.matching(identifier: "play-0").firstMatch.tap()

    drag("T, 1 points", in: "rack-1", to: square(7, 6, lift: -34))
    drag("X, 8 points", in: "rack-1", to: square(7, 8, lift: -34))
    drag("I, 1 points", in: "rack-1", to: square(7, 9, lift: -34))
    expectText("TAXI for 11 points")
    snapshot("tabletop-across")
    app.buttons.matching(identifier: "play-1").firstMatch.tap()
    expectText("Player 2 played TAXI for 11")
  }

  @MainActor
  func testTappingSwappingAndPassing() {
    launch("-sample tabletop")
    let rack = app.descendants(matching: .any)["rack-0"].firstMatch
    rack.buttons["P, 3 points"].tap()
    square(7, 7).tap()
    expectText("Use at least two letters")
    square(7, 7).tap()
    expectText("Tap or drag tiles to the board")

    app.buttons.matching(identifier: "swap-0").firstMatch.tap()
    rack.buttons["J, 8 points"].tap()
    rack.buttons["U, 1 points"].tap()
    snapshot("swap")
    app.buttons["Swap 2"].tap()
    expectText("Player 1 swapped 2 tiles")

    app.buttons.matching(identifier: "pass-1").firstMatch.tap()
    expectText("Pass your turn?")
    snapshot("pass-across")
    app.buttons["confirm-pass"].firstMatch.tap()
    expectText("Player 2 passed")
  }

  @MainActor
  func testComputerAnswers() {
    launch("-sample computer")
    drag("P, 3 points", in: "rack-0", to: square(6, 7, lift: 34))
    drag("A, 1 points", in: "rack-0", to: square(7, 7, lift: 34))
    drag("W, 4 points", in: "rack-0", to: square(8, 7, lift: 34))
    app.buttons.matching(identifier: "play-0").firstMatch.tap()
    let answer = app.descendants(matching: .any).matching(
      NSPredicate(format: "label BEGINSWITH 'Computer played'"))
    XCTAssertTrue(answer.firstMatch.waitForExistence(timeout: 20))
    snapshot("computer-answer")
  }

  @MainActor
  func testBlankAsksForALetter() {
    launch("-sample blank")
    drag("Blank tile", in: "rack-0", to: square(7, 7, lift: 34))
    expectText("Choose a letter")
    snapshot("blank")
    app.buttons["Z"].firstMatch.tap()
    drag("A, 1 points", in: "rack-0", to: square(8, 7, lift: 34))
    expectText("ZA for 2 points")
  }

  @MainActor
  func testHandingOverHidesTiles() {
    launch("-sample three")
    app.buttons.matching(identifier: "pass-0").firstMatch.tap()
    app.buttons["confirm-pass"].firstMatch.tap()
    expectText("Player 2, you’re up")
    XCTAssertTrue(app.descendants(matching: .any)["Hidden tile"].firstMatch.exists)
    snapshot("handover")
    app.buttons["Show My Tiles"].tap()
    expectText("X, 8 points")
    XCUIDevice.shared.press(.home)
    Thread.sleep(forTimeInterval: 2)
    snapshot("home")
  }

  @MainActor
  func testHintShowsGhostTilesAndPlacesThem() {
    launch("-sample tabletop -turns 6")
    app.buttons.matching(identifier: "hint-0").firstMatch.tap()
    expectText("Tap it to place it")
    snapshot("hint")
    let ghosts = app.descendants(matching: .any).matching(
      NSPredicate(format: "label BEGINSWITH 'Suggested:'"))
    let first = ghosts.firstMatch.label
    app.buttons.matching(identifier: "hint-0").firstMatch.tap()
    snapshot("hint-second")
    XCTAssertFalse(first.isEmpty)
    ghosts.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
    let play = app.buttons.matching(identifier: "play-0").firstMatch
    XCTAssertTrue(play.isEnabled)
    XCTAssertEqual(ghosts.count, 0)
    play.tap()
    expectText("Player 1 played")
  }

  @MainActor
  func testHintAcrossTheTable() {
    launch("-sample tabletop -turns 5")
    app.buttons.matching(identifier: "hint-1").firstMatch.tap()
    expectText("Tap it to place it")
    snapshot("hint-across")
  }

  @MainActor
  func testSettingsControlHintsAndDictionary() {
    launch("-sample tabletop -hints NO -dictionary apple -sheet settings")
    snapshot("settings")
    launch("-sample tabletop -hints NO -dictionary apple")
    XCTAssertTrue(app.buttons.matching(identifier: "pass-0").firstMatch.waitForExistence(timeout: 5))
    XCTAssertFalse(app.buttons.matching(identifier: "hint-0").firstMatch.exists)
    drag("P, 3 points", in: "rack-0", to: square(6, 7, lift: 34))
    drag("A, 1 points", in: "rack-0", to: square(7, 7, lift: 34))
    drag("W, 4 points", in: "rack-0", to: square(8, 7, lift: 34))
    expectText("PAW for 16 points")
  }

  @MainActor
  func testTilesRestBesideTheBoard() {
    launch("-sample computer")
    drag("P, 3 points", in: "rack-0", to: square(3, -2, lift: 34))
    let rack = app.descendants(matching: .any)["rack-0"].firstMatch
    XCTAssertFalse(rack.buttons["P, 3 points"].exists)
    snapshot("loose")
    let loose = app.buttons["P, 3 points"].firstMatch
    XCTAssertTrue(loose.exists)
    loose.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).press(
      forDuration: 0.05, thenDragTo: square(7, 7, lift: 34), withVelocity: .slow,
      thenHoldForDuration: 0.2)
    expectText("H8, P, 3 points, not played yet")
  }

  @MainActor
  func testTilesFollowATurnedBoard() {
    launch("-sample computer -turns 4")
    app.buttons["More"].firstMatch.tap()
    app.buttons["Turn Board"].firstMatch.tap()
    Thread.sleep(forTimeInterval: 1)
    let tile = app.descendants(matching: .any)["rack-0"].firstMatch.buttons.firstMatch
    tile.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).press(
      forDuration: 0.05, thenDragTo: square(14, 0, lift: -34), withVelocity: .slow,
      thenHoldForDuration: 0.2)
    // The top right of a turned board is the left end of its last row.
    expectText("A15, ")
    expectText("not played yet")
    snapshot("turned")
  }

  @MainActor
  func testScreens() {
    for (name, arguments) in [
      ("midgame-tabletop", "-sample tabletop -turns 16"),
      ("midgame-computer", "-sample computer -turns 16"),
      ("midgame-three", "-sample three -turns 15"),
      ("newgame", "-sample computer -turns 4 -sheet newGame"),
      ("tiles", "-sample tabletop -turns 10 -sheet tiles"),
      ("history", "-sample tabletop -turns 10 -sheet history"),
      ("rules", "-sample tabletop -turns 10 -sheet rules"),
      ("results", "-sample tabletop -turns 90"),
    ] {
      launch(arguments)
      if UIDevice.current.userInterfaceIdiom == .pad {
        XCUIDevice.shared.orientation = .landscapeLeft
        Thread.sleep(forTimeInterval: 2)
        snapshot("\(name)-wide")
        XCUIDevice.shared.orientation = .portrait
      }
      XCTAssertTrue(app.wait(for: .runningForeground, timeout: 10))
      Thread.sleep(forTimeInterval: 1.5)
      snapshot(name)
    }
  }
}
