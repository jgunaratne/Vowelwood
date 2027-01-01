import Foundation
import Testing

@testable import VowelwoodCore

struct WordListTests {
  @Test func knowsWords() {
    for word in ["AA", "QUIZ", "QI", "ZA", "SPELLING"] {
      #expect(WordList.shared.contains(word))
    }
    #expect(WordList.shared.contains("quiz"))
    #expect(!WordList.shared.contains("QUIZX"))
    #expect(!WordList.shared.contains("SPELLIN"))
    #expect(!WordList.shared.contains(""))
  }

  @Test func hasNoRomanNumerals() {
    let symbols = [
      (1000, "M"), (900, "CM"), (500, "D"), (400, "CD"), (100, "C"), (90, "XC"), (50, "L"),
      (40, "XL"), (10, "X"), (9, "IX"), (5, "V"), (4, "IV"), (1, "I"),
    ]
    // MIX is 1009, but everyone reads it as a word.
    for number in 1...3999 where number != 1009 {
      var rest = number
      var numeral = ""
      for (value, symbol) in symbols {
        while rest >= value {
          numeral += symbol
          rest -= value
        }
      }
      #expect(!WordList.shared.contains(numeral), "\(numeral)")
    }
  }

  @Test(arguments: [
    "OK", "EMF", "SEC", "TV", "PM", "MR", "DR", "ETC", "USA", "DEPT", "LTD", "KG", "CM", "MPH", "PC",
  ])
  func hasNoAbbreviations(word: String) {
    #expect(!WordList.shared.contains(word))
  }
}
