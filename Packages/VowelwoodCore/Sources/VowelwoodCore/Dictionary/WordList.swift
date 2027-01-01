import Foundation

/// The dictionary, stored as a graph of letters. `tools/build_dictionary.py` writes the file and describes
/// its format.
public final class WordList: Sendable {
  public struct Edge: Sendable {
    public let bits: UInt32

    public var letter: UInt8 { UInt8(bits & 31) }
    public var isLast: Bool { bits & 32 != 0 }
    public var endsWord: Bool { bits & 64 != 0 }
    public var endsEverydayWord: Bool { bits & 128 != 0 }
    public var endsBasicWord: Bool { bits & 256 != 0 }
    public var endsAvoidedWord: Bool { bits & 512 != 0 }
    /// Where the edges after this one start, or 0 if there are none.
    public var next: Int { Int(bits >> 10) }
  }

  /// Which words the computer may use.
  public enum Vocabulary: Sendable {
    /// Words that nearly everyone knows.
    case basic
    /// Words that most adults know.
    case everyday
    case full
  }

  public let root: Int
  private let edges: [UInt32]

  public init(data: Data) {
    let values = data.withUnsafeBytes { raw in
      (0..<raw.count / 4).map {
        UInt32(littleEndian: raw.loadUnaligned(fromByteOffset: $0 * 4, as: UInt32.self))
      }
    }
    precondition(values.count > 1, "The word list is empty")
    edges = values
    root = Int(values[0])
  }

  public static let shared: WordList = {
    guard let url = Bundle.module.url(forResource: "words", withExtension: "dawg"),
      let data = try? Data(contentsOf: url)
    else { fatalError("words.dawg is missing from the package") }
    return WordList(data: data)
  }()

  /// Calls `body` with each edge of a group. Group 0 is empty.
  public func forEachEdge(at group: Int, _ body: (Edge) -> Void) {
    guard group != 0 else { return }
    var index = group
    while true {
      let edge = Edge(bits: edges[index])
      body(edge)
      if edge.isLast { return }
      index += 1
    }
  }

  public func edge(at group: Int, letter: UInt8) -> Edge? {
    guard group != 0 else { return nil }
    var index = group
    while true {
      let edge = Edge(bits: edges[index])
      if edge.letter == letter { return edge }
      if edge.isLast { return nil }
      index += 1
    }
  }

  /// The edge that spells the last letter, if the letters start any word.
  public func lastEdge(spelling letters: some Sequence<UInt8>) -> Edge? {
    var group = root
    var found: Edge?
    for letter in letters {
      guard let edge = edge(at: group, letter: letter) else { return nil }
      found = edge
      group = edge.next
    }
    return found
  }

  public func contains(_ word: String) -> Bool {
    let letters = word.compactMap { Letter($0)?.rawValue }
    guard letters.count == word.count else { return false }
    return lastEdge(spelling: letters)?.endsWord ?? false
  }

  public func allows(_ edge: Edge, in vocabulary: Vocabulary) -> Bool {
    guard edge.endsWord, !edge.endsAvoidedWord else { return false }
    return switch vocabulary {
    case .basic: edge.endsBasicWord
    case .everyday: edge.endsEverydayWord
    case .full: true
    }
  }
}
