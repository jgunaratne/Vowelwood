import Foundation
import Testing

@testable import VowelwoodCore

struct HintTests {
  @Test func suggestsThreeDifferentWordsThatCanBePlayed() {
    let words = WordList.shared
    let moves = HintFinder.moves(on: Board(), rack: rack("EWJUOPA"), words: words)
    let hints = HintFinder.hints(from: moves, on: Board(), isWord: words.contains)
    #expect(Set(hints.map(\.word)).count == 3)
    #expect(hints.map(\.points) == hints.map(\.points).sorted(by: >))
  }

  @Test func followsTheChosenDictionary() {
    let moves = HintFinder.moves(on: Board(), rack: rack("EWJUOPA"), words: .shared)
    let hints = HintFinder.hints(from: moves, on: Board()) { $0 == "PAW" }
    #expect(hints.map(\.word) == ["PAW"])
  }

  @Test func findsNothingWithoutVowels() {
    #expect(HintFinder.moves(on: Board(), rack: rack("VVVQQJJ"), words: .shared).isEmpty)
  }
}
