/// Which dictionary decides whether a word is allowed.
enum DictionaryChoice: String, CaseIterable, Identifiable {
  case builtIn, apple

  var id: Self { self }

  var name: String {
    switch self {
    case .builtIn: "Vowelwood"
    case .apple: "Apple"
    }
  }

  var summary: String {
    switch self {
    case .builtIn: "About 168,000 words, including rare ones."
    case .apple: "Only words that Apple’s spell checker also knows, so most rare words are left out."
    }
  }
}
