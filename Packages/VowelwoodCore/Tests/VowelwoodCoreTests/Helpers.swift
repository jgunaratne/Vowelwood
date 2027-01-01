@testable import VowelwoodCore

/// Places a word on the board. Lowercase letters are blanks.
func place(_ word: String, at name: String, down: Bool = false) -> [Placement] {
  let column = Int(name.utf8.first!) - 65
  let row = Int(name.dropFirst())! - 1
  return word.enumerated().compactMap { offset, character in
    guard character != "." else { return nil }
    let square = Square(row: row + (down ? offset : 0), column: column + (down ? 0 : offset))
    let isBlank = character.isLowercase
    return Placement(
      square: square, tile: Tile(id: 1000 + square.index, isBlank: isBlank, letter: Letter(character)))
  }
}

func rack(_ letters: String) -> [Tile] {
  letters.enumerated().map { Tile(id: $0.offset, isBlank: $0.element == "?", letter: Letter($0.element)) }
}

/// A bag dealt from the end, so the first rack gets the first seven letters.
func bag(_ letters: String) -> [Tile] {
  rack(letters).reversed()
}
