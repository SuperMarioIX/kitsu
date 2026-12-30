import Foundation
import simd

enum Suit: Int, Codable, CaseIterable {
  case linen, bronze, jade, solar, abyss
  var i: Int { rawValue }
  var title: String {
    [
      tr("Haina de călător", "Traveler's Coat"), tr("Solzi de bronz", "Bronze Scales"),
      tr("Jad imperial", "Imperial Jade"), tr("Foc solar", "Solar Fire"),
      tr("Mantia lui Nadir", "Nadir's Mantle"),
    ][i]
  }
  var tint: Int { [0x97c6e7, 0xff9853, 0x58fabe, 0xffda61, 0xcd94ff][i] }
  var metal: Int { [0x274663, 0xa0442b, 0x126060, 0xb56b23, 0x5e3397][i] }
  var cost: Int { [0, 450, 1900, 5200, 0][i] }
  var defense: Int { [0, 14, 27, 40, 55][i] }
  var bonus: Int { [0, 0, 8, 20, 42][i] }
  var summary: String {
    tr(
      "−\(defense)% daune primite    •    +\(bonus)% atac",
      "−\(defense)% damage taken    •    +\(bonus)% attack")
  }
}
enum Crest: Int, Codable, CaseIterable {
  case ward, spark, bloom, zenith
  var i: Int { rawValue }
  var title: String {
    [
      "Bastion", tr("Scânteie", "Spark"), tr("Mugur", "Bloom"),
      tr("Eclipsă totală", "Total Eclipse"),
    ][i]
  }
  var tint: Int { [0x74dcff, 0xff8246, 0x70ffaf, 0xec97ff][i] }
  var cost: Int { [400, 900, 1200, 0][i] }
  var text: String {
    [
      tr("Încă 18% reducere a daunelor", "Take another 18% less damage"),
      tr("+35% la toate atacurile", "+35% to all attacks"),
      tr("Refaci 4 viață pe secundă", "Restore 4 HP per second"),
      tr("+60% atac și refaci 5 viață pe secundă", "+60% attack and restore 5 HP per second"),
    ][i]
  }
}
struct Wardrobe: Codable {
  var active = Suit.linen
  var suits: Set<Suit> = [.linen]
  var crests = Set<Crest>()
  var sockets = [Int: Crest]()
  var victories = 0
}
extension Profile {
  var wardrobe: Wardrobe {
    get { equipment ?? Wardrobe() }
    set { equipment = newValue }
  }
  var suit: Suit { wardrobe.active }
  var seal: Crest? { wardrobe.sockets[suit.i] }
  var protection: Float {
    (1 - Float(suit.defense) / 100) * (seal == .ward ? 0.82 : 1) * (ascArmor ? 0.75 : 1)
  }
  var suitAttack: Float {
    (1 + Float(suit.bonus) / 100) * (seal == .spark ? 1.35 : seal == .zenith ? 1.6 : 1)
  }
  var recovery: Float { seal == .bloom ? 4 : seal == .zenith ? 5 : 0 }
  var nadirLife: Float { max(Breed.aster.life, Breed.giant.life * healthFactor) * difficulty * 20 }
  var hasKeys: Bool { (0..<3).allSatisfy { journey5.defeated.contains($0) } }
}
extension Trial {
  mutating func raiseShield(_ angle: Float) {
    broken = 0
    starTime = 9 - Float(phase)
    let axis = dir(angle) * 10
    stars = [axis, -axis]
  }
}
extension Arena {
  var apex: Bool { trial?.nadir == true }
  var canStart: Bool { power != nil && profile.hasKeys }
  var fitting: Suit? { Suit(rawValue: forgeIndex) }
  var engraving: Crest? { Crest(rawValue: forgeIndex - Suit.allCases.count) }
  var hasItem: Bool {
    if let suit = fitting { return profile.wardrobe.suits.contains(suit) }
    if let crest = engraving { return profile.wardrobe.crests.contains(crest) }
    return false
  }
  var wearing: Bool {
    if let suit = fitting { return suit == profile.suit }
    return profile.seal == engraving
  }
  var smithCost: Int { hasItem ? 0 : fitting?.cost ?? engraving?.cost ?? 0 }
  var restricted: Bool { !hasItem && (fitting == .abyss || engraving == .zenith) }
  var spareCash: Int { profile.money - (power == nil ? profile.price : 0) }
  var forgeAction: String {
    if restricted { return tr("Învinge-l pe Nadir", "Defeat Nadir") }
    if !hasItem { return tr("Cumpără   ·   \(smithCost)", "Buy   ·   \(smithCost)") }
    if fitting != nil { return wearing ? tr("Echipată", "Equipped") : tr("Echipează", "Equip") }
    return wearing ? tr("Scoate sigiliul", "Remove seal") : tr("Aplică sigiliul", "Apply seal")
  }
  func forge() {
    guard mode == .armor, inTown, !restricted, smithCost <= spareCash || hasItem else { return }
    profile.money -= smithCost
    if let suit = fitting {
      profile.wardrobe.suits.insert(suit)
      if profile.suit != suit {
        shieldHP = 0
        shieldTime = 0
      }
      profile.wardrobe.active = suit
    } else if let seal = engraving {
      let key = profile.suit.i
      profile.wardrobe.crests.insert(seal)
      if wearing {
        profile.wardrobe.sockets.removeValue(forKey: key)
      } else {
        profile.wardrobe.sockets[key] = seal
      }
    }
    sound(.reveal)
    save()
  }
  func regaliaKey(_ k: UInt16) -> Bool {
    if mode == .armor {
      if let n = numberKeys.firstIndex(of: k), n < 9 {
        forgeIndex = n
        sound(.choose)
      }
      if k == 36 { forge() }
      if k == 3 { change(.abyss) }
      if k == 32 || k == 53 { change(.battle) }
      return true
    }
    if mode == .abyss {
      if k == 53 { change(.armor) }
      if k == 36 { startNadir() }
      return true
    }
    if playing && k == 32 {
      if inTown {
        forgeIndex = profile.suit.i
        change(.armor)
      } else {
        say(tr("I   Revino în sat pentru armuri", "I   Return to town for armor"))
      }
      return true
    }
    return false
  }
  func startNadir() {
    guard mode == .abyss, inTown, canStart else { return }
    retry()
    trial = Trial(saved: monsters, nadir: true)
    monsters = []
    pos = V2(0, 10)
    targetZone = nil
    addFoe(.nadir, V2(0, -5))
    monsters[0].maxLife = profile.nadirLife
    monsters[0].life = profile.nadirLife
    cooldowns = Array(repeating: 0, count: 5)
    specialCD = 0
    dashCD = 0
    nova = 0
    sound(.nova)
    say(tr("Evită zonele roșii. Atacă-l pe Nadir!", "Dodge the red zones. Attack Nadir!"))
  }
  func claimThrone() {
    guard apex, playing else { return }
    profile.wardrobe.victories += 1
    profile.kills += 1
    huntKill()
    battleReward(.nadir)
    let first = profile.wardrobe.victories == 1
    profile.money += first ? 50000 : 10000
    profile.wardrobe.suits.insert(.abyss)
    profile.wardrobe.crests.insert(.zenith)
    if first {
      profile.wardrobe.active = .abyss
      profile.wardrobe.sockets[Suit.abyss.i] = .zenith
    }
    save()
    sound(.clear)
    change(.victory)
  }
  func nadirTick(_ dt: Float) {
    guard var raid = trial, raid.nadir, playing,
      let j = monsters.firstIndex(where: { $0.kind == .nadir && $0.life > 0 })
    else { return }
    var e = monsters[j]
    let phase =
      e.life <= e.maxLife * 0.25
      ? 4 : e.life <= e.maxLife * 0.5 ? 3 : e.life <= e.maxLife * 0.75 ? 2 : 1
    if phase > raid.phase {
      raid.phase = phase
      raid.attack = 0.72
      raid.hazards = []
      bolts.removeAll { $0.hostile }
      raid.raiseShield(Float(phase) * 1.3)
      say(
        tr(
          "Scut activ   •   Atinge ambele stele aurii!", "Shield up   •   Touch both golden stars!")
      )
      sound(.nova)
    }
    for k in raid.stars.indices.reversed() where length(pos - raid.stars[k]) < 2.55 {
      let p = raid.stars.remove(at: k)
      spray(xyz(p, 1), 0xffdb67, 30, 6)
      sound(.coin)
      if raid.stars.isEmpty {
        raid.broken = 10
        safe = max(safe, 1.5)
        heal(25)
        say(
          tr(
            "Scut spart   •   Daune triple timp de 10 s",
            "Shield broken   •   Triple damage for 10 s"))
      }
    }
    if !raid.stars.isEmpty {
      raid.starTime -= dt
      if raid.starTime <= 0 {
        hurt(145, from: .nadir)
        rings.append(Pulse(pos: .zero, radius: 17, color: 0xff274a))
        spray(xyz(pos, 1.2), 0xff386e, 50, 9)
        raid.raiseShield(t)
        say(tr("Novă de abis   •   Stelele s-au mutat!", "Abyss nova   •   The stars have moved!"))
        sound(.nova)
      }
    }
    raid.broken = max(0, raid.broken - dt)
    let toward = pos - e.pos
    let angle = yaw(toward)
    e.face = turn(e.face, angle, dt * 8)
    e.flash = max(0, e.flash - dt)
    e.ice = max(0, e.ice - dt)
    e.push = .zero
    let rate: Float = dragon.grab?.id == e.id ? 0 : e.ice > 0 ? 0.72 : 1
    e.pace += dt
    let drift = dir(angle + pi / 2) * sin(t * 0.91) * 3
    if rate > 0 {
      e.pos = inside(
        e.pos + (unit(toward) * clamp(length(toward) - 8, -4, 5) + drift) * dt * rate, 12.2)
    }
    raid.attack -= dt * rate
    if raid.attack <= 0 {
      let n = raid.pattern
      raid.pattern += 1
      raid.attack = 2.16 - Float(phase) * 0.259
      let delay: Float = 1.39 - Float(phase) * 0.115
      func fire(_ a: Float, _ speed: Float) {
        bolts.append(
          Bolt(
            pos: xyz(e.pos, 1.08), velocity: xyz(dir(a)) * speed, target: -1, power: nil, life: 4,
            source: .nadir))
      }
      switch n % 4 {
      case 0:
        for k in -2...2 {
          let p = pos + dir(angle + pi / 2) * Float(k) * 5
          raid.hazards.append(Danger(center: p, radius: 3.4, delay: delay + abs(Float(k)) * 0.08))
        }
      case 1:
        let count = 16 + phase * 4
        for k in 0..<count { fire(angle + tau * Float(k) / Float(count), 7 + Float(phase)) }
      case 2:
        for k in 0..<phase {
          let radius: Float = [12, 5, 15, 8][k]
          raid.hazards.append(
            Danger(center: .zero, radius: radius, delay: delay + Float(k) * 0.46, ring: true))
        }
      default:
        e.pos = inside(pos + dir(angle) * 8, 12.5)
        raid.hazards.append(Danger(center: pos, radius: 5.6, delay: delay))
        if phase > 1 { for k in -3...3 { fire(yaw(pos - e.pos) + Float(k) * 0.24, 13) } }
      }
      if phase >= 3 && n % 2 == 1 {
        for k in 0..<6 {
          let p = dir(Float(k) * pi / 3 + Float(n) * 0.62) * 10.3
          raid.hazards.append(Danger(center: p, radius: 3.2, delay: delay + 0.33))
        }
      }
      if phase == 4 && n % 2 == 0 { for k in -2...2 { fire(angle + Float(k) * 0.33, 12) } }
    }
    for k in raid.hazards.indices.reversed() {
      raid.hazards[k].delay -= dt
      if raid.hazards[k].delay <= 0 {
        let h = raid.hazards.remove(at: k)
        let r = length(pos - h.center)
        if h.ring ? abs(r - h.radius) < 2.65 : r < h.radius {
          hurt(41 + Float(phase) * 4, from: .nadir)
        }
        rings.append(Pulse(pos: h.center, radius: h.radius, color: 0xff496b))
        spray(xyz(h.center, 0.42), 0xec3767, 25, 5)
      }
    }
    monsters[j] = e
    trial = raid
  }
}

extension Race {
  static let fee = 150
  var weight: Int { [191, 120, 80, 60, 40, 10, 90, 70, 80, 50, 60, 60, 30, 20, 30, 5, 3, 1][i] }
  var rarity: String { tier.name }
  static func draw(_ ticket: Int) -> Race {
    RollPool(ticketOrder, Pity(rolls: 0, steps: Milestone.races), tier: \.tier, weight: \.weight)
      .pick(ticket)
  }
}
extension Arena {
  var raceCostOK: Bool { spareCash >= Race.fee }
  var needWarning: Bool {
    mode == .races ? race.i >= 2 : power?.hasCombo ?? false
  }
  func draw(_ ticket: Int? = nil, consent: Bool = false) {
    guard inTown, reveal <= 0, mode == .races || mode == .gacha else { return }
    guard mode == .races ? raceCostOK : profile.money >= profile.price else {
      sound(.hurt)
      return
    }
    if needWarning && !consent {
      riskReturn = mode
      change(.risk)
      return
    }
    if mode == .gacha {
      roll(ticket)
      return
    }
    let next = profile.racePool.pick(ticket)
    profile.ledger.raceRolls += 1
    profile.money -= Race.fee
    profile.progress.race = next
    choice = next
    reveal = 1
    rollTime = age
    sound(.roll)
    save()
  }
  func riskKey(_ k: UInt16) -> Bool {
    guard mode == .risk else { return false }
    if k == 53 { change(riskReturn) }
    if k == 36 || k == 76 {
      change(riskReturn)
      draw(consent: true)
    }
    return true
  }
}
