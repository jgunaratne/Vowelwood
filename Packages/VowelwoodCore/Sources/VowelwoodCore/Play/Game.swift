import Foundation

public enum SwapError: Error {
  case bagTooSmall
}

/// The state of one game. All rules about turns live here.
public struct Game: Codable, Equatable, Sendable {
  /// Points lost for each minute started after the clock runs out.
  public static let overtimePenalty = 10

  public let id: UUID
  public let setup: GameSetup
  public private(set) var players: [Player]
  public private(set) var board = Board()
  public private(set) var bag: [Tile]
  public private(set) var current = 0
  public private(set) var turns: [Turn] = []
  public private(set) var isOver = false
  /// What each player gained or lost when the game ended.
  public private(set) var adjustments: [Int] = []

  public init(setup: GameSetup, bag: [Tile] = Tile.fullSet.shuffled()) {
    id = UUID()
    self.setup = setup
    self.bag = bag
    players = setup.makePlayers()
    for index in players.indices {
      refill(index)
    }
  }

  public var canSwap: Bool { bag.count >= Rules.rackSize }

  public var lastPlayedSquares: [Square] {
    for turn in turns.reversed() {
      if case .played(_, let squares) = turn.action { return squares }
    }
    return []
  }

  /// Player numbers from the highest score to the lowest.
  public var standings: [Int] {
    players.indices.sorted { (players[$0].score, $1) > (players[$1].score, $0) }
  }

  public var winners: [Int] {
    let best = players.map(\.score).max()
    return players.indices.filter { players[$0].score == best }
  }

  /// Tiles the player can't see: the bag and everyone else's racks.
  public func unseenTiles(by player: Int) -> [Tile] {
    bag + players.indices.filter { $0 != player }.flatMap { players[$0].rack }
  }

  @discardableResult
  public mutating func play(_ placements: [Placement], isWord: ((String) -> Bool)?) throws(PlayError)
    -> PlayScore
  {
    let score = try Rules.score(placements, on: board, isWord: isWord)
    let used = Set(placements.map(\.tile.id))
    board.place(placements)
    players[current].rack.removeAll { used.contains($0.id) }
    players[current].score += score.total
    refill(current)
    endTurn(.played(score, squares: placements.map(\.square)))
    return score
  }

  public mutating func swap(_ tileIDs: Set<Int>) throws(SwapError) {
    guard canSwap else { throw .bagTooSmall }
    let returned = players[current].rack.filter { tileIDs.contains($0.id) }
    players[current].rack.removeAll { tileIDs.contains($0.id) }
    refill(current)
    bag = (bag + returned).shuffled()
    endTurn(.swapped(returned.count))
  }

  public mutating func pass() {
    endTurn(.passed)
  }

  public mutating func shuffleRack(of player: Int) {
    players[player].rack.shuffle()
  }

  /// Moves a tile within a rack so that it ends up before `target`, or last.
  public mutating func moveTile(_ id: Int, before target: Int?, in player: Int) {
    guard id != target, let from = players[player].rack.firstIndex(where: { $0.id == id }) else {
      return
    }
    let tile = players[player].rack.remove(at: from)
    let to = players[player].rack.firstIndex { $0.id == target } ?? players[player].rack.count
    players[player].rack.insert(tile, at: to)
  }

  public mutating func tick() {
    guard !isOver, let seconds = players[current].secondsLeft else { return }
    players[current].secondsLeft = seconds - 1
  }

  private mutating func refill(_ player: Int) {
    let count = min(Rules.rackSize - players[player].rack.count, bag.count)
    players[player].rack += bag.suffix(count)
    bag.removeLast(count)
  }

  private mutating func endTurn(_ action: Turn.Action) {
    turns.append(Turn(id: turns.count, player: current, action: action))
    if players[current].rack.isEmpty || isStuck {
      finish()
    } else {
      current = (current + 1) % players.count
    }
  }

  /// Everyone passed twice in a row, or nobody has scored for three rounds.
  private var isStuck: Bool {
    let passes = turns.reversed().prefix { $0.action == .passed }.count
    let scoreless = turns.reversed().prefix { $0.points == 0 }.count
    return passes >= players.count * 2 || scoreless >= players.count * 3
  }

  /// Takes away the tiles people still hold. Whoever went out gets their value.
  private mutating func finish() {
    isOver = true
    let held = players.map { $0.rack.reduce(0) { $0 + $1.points } }
    adjustments = players.indices.map { index in
      let overtime = max(0, -(players[index].secondsLeft ?? 0))
      let penalty = (overtime + 59) / 60 * Self.overtimePenalty
      let gained = players[index].rack.isEmpty ? held.reduce(0, +) : 0
      return gained - held[index] - penalty
    }
    for index in players.indices {
      players[index].score += adjustments[index]
    }
  }
}
