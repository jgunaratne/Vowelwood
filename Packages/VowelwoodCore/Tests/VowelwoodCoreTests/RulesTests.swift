import Foundation
import Testing

@testable import VowelwoodCore

struct RulesTests {
  private let words = WordList.shared

  @Test func fullSetHas100Tiles() {
    #expect(Tile.fullSet.count == 100)
    #expect(Tile.fullSet.reduce(0) { $0 + $1.points } == 187)
  }

  @Test func firstWordDoubles() throws {
    let score = try Rules.score(place("CAT", at: "G8"), on: Board(), isWord: words.contains)
    #expect(score.total == 10)
  }

  @Test func firstWordMustCoverStar() {
    #expect(throws: PlayError.mustCoverCenter) {
      try Rules.score(place("CAT", at: "A1"), on: Board(), isWord: words.contains)
    }
    #expect(throws: PlayError.needsTwoLetters) {
      try Rules.score(place("A", at: "H8"), on: Board(), isWord: words.contains)
    }
  }

  @Test func bingoAddsFifty() throws {
    // Starts on D8: double letter for the D and double word on the star.
    let score = try Rules.score(place("DANCING", at: "D8"), on: Board(), isWord: words.contains)
    #expect(score.isBingo)
    #expect(score.total == (2 * 2 + 1 + 1 + 3 + 1 + 1 + 2) * 2 + 50)
  }

  @Test func crossWordsScoreAndPremiumsAreUsedOnce() throws {
    var board = Board()
    board.place(place("CAT", at: "G8"))
    // S makes CATS across and SO down. J8 has no premium.
    let score = try Rules.score(place("SO", at: "J8", down: true), on: board, isWord: words.contains)
    #expect(Set(score.words.map(\.word)) == ["SO", "CATS"])
    #expect(score.total == 2 + 6)
  }

  @Test func blanksScoreNothing() throws {
    let score = try Rules.score(place("cAT", at: "G8"), on: Board(), isWord: words.contains)
    #expect(score.total == 4)
  }

  @Test func rejectsBadPlacements() {
    var board = Board()
    board.place(place("CAT", at: "G8"))
    #expect(throws: PlayError.mustTouchTiles) {
      try Rules.score(place("DOG", at: "A1"), on: board, isWord: words.contains)
    }
    #expect(throws: PlayError.hasGap) {
      try Rules.score(place("S.O", at: "J8", down: true), on: board, isWord: words.contains)
    }
    #expect(throws: PlayError.notInLine) {
      try Rules.score(place("S", at: "J8") + place("O", at: "K9"), on: board, isWord: words.contains)
    }
    #expect(throws: PlayError.unknownWords(["CATX"])) {
      try Rules.score(place("X", at: "J8"), on: board, isWord: words.contains)
    }
  }

  @Test func looseDictionaryAcceptsAnything() throws {
    let score = try Rules.score(place("XQZ", at: "G8"), on: Board(), isWord: nil)
    #expect(score.total == 56)
  }
}
