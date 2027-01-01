import Foundation
import Testing
import VowelwoodCore

@testable import Vowelwood

@MainActor
struct SettingsTests {
  @Test func choicesAreRemembered() throws {
    let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
    let settings = GameSettings(defaults: defaults)
    #expect(settings.showsHintButton)
    #expect(settings.dictionary == .builtIn)
    settings.showsHintButton = false
    settings.dictionary = .apple

    let reloaded = GameSettings(defaults: defaults)
    #expect(!reloaded.showsHintButton)
    #expect(reloaded.dictionary == .apple)
  }

  @Test(arguments: ["QUIZ", "HOUSE", "JAPE"])
  func appleDictionaryKnowsWords(word: String) {
    #expect(AppleDictionary(words: .shared).contains(word))
  }

  /// The spell checker accepts all of these on its own.
  @Test(arguments: ["XVIII", "VI", "ASAP", "CORP", "ETC", "TV", "NASA", "ASDF", "ZZZZ"])
  func appleDictionaryRefusesAbbreviationsAndNumerals(word: String) {
    #expect(!AppleDictionary(words: .shared).contains(word))
  }
}
