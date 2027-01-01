import UIKit
import VowelwoodCore

/// The words that Apple's spell checker knows.
///
/// The spell checker alone is too lenient for a word game: it accepts Roman numerals, abbreviations and even
/// "asdf". So a word has to be in the game's own list as well.
@MainActor
struct AppleDictionary {
  private let words: WordList
  private let checker = UITextChecker()
  private let language: String?

  init(words: WordList) {
    self.words = words
    let english = UITextChecker.availableLanguages.filter { $0.hasPrefix("en") }
    let preferred = Locale.preferredLanguages.map { $0.replacingOccurrences(of: "-", with: "_") }
    language = preferred.first(where: english.contains) ?? english.first { $0 == "en_US" } ?? english.first
  }

  func contains(_ word: String) -> Bool {
    guard words.contains(word) else { return false }
    // Without an English spell checker on the device, the game's list decides.
    guard let language else { return true }
    let word = word.lowercased()
    let misspelling = checker.rangeOfMisspelledWord(
      in: word, range: NSRange(location: 0, length: word.utf16.count), startingAt: 0, wrap: false,
      language: language)
    return misspelling.location == NSNotFound
  }
}
