import Foundation

// Each pool has its own paid-roll count. At overlapping milestones the highest floor wins.
enum Tier: Int, CaseIterable {
  case common, uncommon, rare, epic, legendary, mythic, divine, celestial, cosmic, supreme
  var name: String {
    switch self {
    case .common: return tr("Comună", "Common")
    case .uncommon: return tr("Neobișnuită", "Uncommon")
    case .rare: return tr("Rară", "Rare")
    case .epic: return tr("Epică", "Epic")
    case .legendary: return tr("Legendară", "Legendary")
    case .mythic: return tr("Mitică", "Mythic")
    case .divine: return tr("Divină", "Divine")
    case .celestial: return tr("Celestă", "Celestial")
    case .cosmic: return tr("Cosmică", "Cosmic")
    case .supreme: return tr("Supremă", "Supreme")
    }
  }
}
struct Milestone {
  let every: Int
  let tier: Tier
  init(_ every: Int, _ tier: Tier) {
    self.every = every
    self.tier = tier
  }
  static let powers = [Milestone(50, .mythic), Milestone(150, .divine)]
  static let races =
    powers + [Milestone(300, .celestial), Milestone(500, .cosmic), Milestone(750, .supreme)]
}

struct Pity {
  let rolls: Int
  let steps: [Milestone]
  var next: Int { rolls + 1 }
  var guaranteed: Tier? { steps.last { next % $0.every == 0 }?.tier }
  var previous: Tier? { rolls > 0 ? steps.last { rolls % $0.every == 0 }?.tier : nil }
  func label(_ tier: Tier) -> String { tier.name + (steps.last?.tier == tier ? "" : "+") }
}

struct RollPool<Item: Equatable> {
  let entries: [Item]
  let weight: (Item) -> Int
  let total: Int
  init(_ items: [Item], _ pity: Pity, tier: KeyPath<Item, Tier>, weight: KeyPath<Item, Int>) {
    let floor = pity.guaranteed ?? .common
    entries = items.filter { $0[keyPath: tier].rawValue >= floor.rawValue }
    self.weight = { $0[keyPath: weight] }
    total = entries.reduce(0) { $0 + $1[keyPath: weight] }
  }
  func pick(_ ticket: Int? = nil) -> Item {
    var cursor = ticket.map { $0 % total } ?? Int.random(in: 0..<total)
    for item in entries {
      cursor -= weight(item)
      if cursor < 0 { return item }
    }
    preconditionFailure("Roll pool has no entries")
  }
  func chance(_ item: Item) -> String {
    guard entries.contains(item) else { return "0%" }
    let value = 100.0 * Double(weight(item)) / Double(total)
    return value.rounded() == value ? "\(Int(value))%" : String(format: "%.1f%%", value)
  }
}
extension Power {
  var tier: Tier {
    switch self {
    case .wind, .fire: return .common
    case .frost, .nature, .stone, .blood, .dune: return .rare
    case .thunder, .tide, .prism: return .epic
    case .void, .gravity: return .legendary
    case .sun, .raven: return .mythic
    case .aether, .wyrm, .aurora, .magma, .chrono: return .divine
    }
  }
}
extension Race {
  var tier: Tier {
    switch self {
    case .human: return .common
    case .zombie: return .uncommon
    case .mutant, .wolfkin, .golem, .sylph: return .rare
    case .demon, .vampire, .ronin, .oracle: return .epic
    case .angel, .phoenix, .drake, .kitsune: return .mythic
    case .divine: return .divine
    case .seraph: return .celestial
    case .leviathan: return .cosmic
    case .primordial: return .supreme
    }
  }
  static let ticketOrder = allCases.filter { $0 != .angel && $0 != .divine } + [.angel, .divine]
}
struct SolarLedger: Codable {
  var raceRolls = 0
  var cores = 0
  var awakened = Set<Suit>()
  var valid: Bool {
    raceRolls >= 0 && raceRolls < Int.max / 2 && cores >= 0
      && cores <= Suit.allCases.count - awakened.count
  }
}
extension Profile {
  var ledger: SolarLedger {
    get { solar91 ?? SolarLedger() }
    set { solar91 = newValue }
  }
  var ascArmor: Bool { ledger.awakened.contains(suit) }
  var powerPity: Pity { Pity(rolls: progress.rolls, steps: Milestone.powers) }
  var racePity: Pity { Pity(rolls: ledger.raceRolls, steps: Milestone.races) }
  var powerPool: RollPool<Power> { RollPool(eligible, powerPity, tier: \.tier, weight: \.odds) }
  var racePool: RollPool<Race> {
    RollPool(Race.ticketOrder, racePity, tier: \.tier, weight: \.weight)
  }
  mutating func grantSolarCore() -> Bool {
    guard ledger.cores + ledger.awakened.count < Suit.allCases.count else { return false }
    ledger.cores += 1
    return true
  }
}
extension Arena {
  static let solarTint = 0xffc045
  static let shieldStrength: Float = 75
  static let shieldDuration: Float = 8
  static let recoveryTimes: [Float] = [28, 13, 20, 30]
  func awakeName(_ k: Int) -> String {
    k == 3 ? tr("Scut solar", "Solar Shield") : Domain.allCases[k].activeName
  }
  func awakeColor(_ k: Int) -> Int { k == 3 ? Self.solarTint : Domain.allCases[k].color }
  var armorHint: String {
    if profile.ascArmor {
      return tr("Armură trezită   •   0   Scut solar", "Armor awakened   •   0   Solar Shield")
    }
    if profile.ledger.cores > 0 {
      return tr("Nuclee solare", "Solar cores") + "   ×\(profile.ledger.cores)   •   K → Tab → 4"
    }
    return profile.saga.defeated.contains(Domain.solar.i)
      ? tr(
        "Învinge-l din nou pe Aurex pentru un nucleu solar.", "Defeat Aurex again for a solar core."
      )
      : tr(
        "Învinge-l pe Aurex de două ori în Imperiul Solar.",
        "Defeat Aurex twice in the Solar Empire.")
  }
  func shieldTick(_ dt: Float) {
    if shieldHP <= 0 {
      shieldTime = 0
      return
    }
    shieldTime = max(0, shieldTime - dt)
    if shieldTime <= 0 || !profile.ascArmor {
      shieldHP = 0
      shieldTime = 0
    }
  }
}
