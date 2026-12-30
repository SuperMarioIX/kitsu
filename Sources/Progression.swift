import Foundation
import simd

enum Attribute: Int, CaseIterable {
  case defense, attack, stamina, melee, race, health
  static let cap = 5000
  var title: String {
    [
      tr("Apărare", "Defense"), tr("Atac", "Attack"), tr("Rezistență", "Stamina"),
      tr("Corp la corp", "Melee"), tr("Rasă", "Race"), tr("Viață", "Health"),
    ][rawValue]
  }
  var color: Int { [0x76caff, 0xff806e, 0x67efc2, 0xffc262, 0xdf9bff, 0xff7589][rawValue] }
}

// A hunt tracks only enemies defeated since acceptance. Any town guide can pay it out.
struct Hunt: Codable {
  let job: Int
  var progress = 0
  var quota: Int { 10 + 5 * job }
  var reward: Int { [500, 800, 1200][job] }
  var done: Bool { progress == quota }
  var valid: Bool { (0..<3).contains(job) && (0...quota).contains(progress) }
}

struct HeroProgress: Codable {
  static let cap = 1000
  static let perLevel = 15
  static let perRank = 200
  var level = 1, xp = 0, bonusPoints = 0
  var stats = Array(repeating: 0, count: Attribute.allCases.count)
  var races = [Race?](repeating: nil, count: 3)
  var powers = [Power?](repeating: nil, count: 3)
  var raceXP = Array(repeating: 0, count: Race.allCases.count)
  var hunt: Hunt?
  var available: Int { level * Self.perLevel + bonusPoints - stats.reduce(0, +) }
  func rank(_ race: Race) -> Int { 1 + raceXP[race.i] / Self.perRank }

  func valid(_ p: Profile) -> Bool {
    (1...Self.cap).contains(level) && (0..<100).contains(xp) && (level < Self.cap || xp == 0)
      && (0...(Attribute.allCases.count * Attribute.cap)).contains(bonusPoints)
      && stats.count == Attribute.allCases.count
      && stats.allSatisfy { (0...Attribute.cap).contains($0) } && available >= 0
      && races.count == 3 && powers.count == 3 && raceXP.count == Race.allCases.count
      && raceXP.allSatisfy { (0...(19 * Self.perRank)).contains($0) }
      && powers.compactMap { $0 }.allSatisfy { p.ranks[$0.i] > 0 }
      && (hunt?.valid ?? true)
  }
  mutating func spend(_ stat: Attribute, _ quantity: Int) -> Bool {
    let amount = min(available, quantity, Attribute.cap - stats[stat.rawValue])
    guard amount > 0 else { return false }
    stats[stat.rawValue] += amount
    return true
  }
  mutating func reward(_ points: Int, race: Race) {
    let total = xp + points
    level = min(level + total / 100, Self.cap)
    xp = level == Self.cap ? 0 : total % 100
    raceXP[race.i] = min(19 * Self.perRank, raceXP[race.i] + points)
  }
}

extension Profile {
  var training: HeroProgress {
    get { hero10 ?? HeroProgress() }
    set { hero10 = newValue }
  }
  // Health was appended after Race so the first five allocations keep their indices.
  mutating func prepareTraining() {
    var hero = training
    if hero.stats.count == Attribute.health.rawValue {
      // Carry fully maxed bonus profiles forward once, keeping spendable points intact.
      let maxed =
        hero.stats.allSatisfy { $0 == Attribute.cap } && (1...25000).contains(hero.bonusPoints)
      let allocation = maxed ? Attribute.cap : 0
      hero.stats.append(allocation)
      hero.bonusPoints += allocation
    }
    hero10 = hero
  }
  func fraction(_ a: Attribute) -> Float {
    Float(training.stats[a.rawValue]) / Float(Attribute.cap)
  }
  private func capacity(_ attribute: Attribute) -> Float {
    100 + Float(training.stats[attribute.rawValue]) * 5
  }
  var healthLimit: Float { capacity(.health) }
  // Permanent defenses stack multiplicatively. Boss attacks pierce part of each layer.
  // Active guards, dodges and shields still apply at full strength in Arena.hurt.
  func enemyDamage(_ base: Float, boss: Bool, trial: Bool) -> Float {
    let racial: Float =
      race == .primordial
      ? 0.60
      : race == .leviathan
        ? 0.65
        : race == .golem ? 0.68 : race == .angel ? 0.78 : race == .divine ? 0.75 : 1
    let passive =
      trainedDefense * protection * racial * (ascRace ? 0.85 : 1)
      * (relic == 2 ? 0.7 : 1)
    let scaled = base * difficulty * (trial ? 1 : attackFactor)
    guard boss else { return scaled * passive }
    // Each extra 100 HP adds 45% of the base hit, so investing in HP still improves survival.
    let vitality = 1 + (healthLimit - 100) * 0.0045
    return scaled * vitality * sqrt(passive)
  }
  var staminaLimit: Float { capacity(.stamina) }
  var staminaRate: Float { 19 + 26 * fraction(.stamina) }
  // Every race has a passive mastery bonus in addition to its unique perks.
  var affinity: Float { Float(training.rank(race) - 1) * 0.01 + fraction(.race) * 0.5 }
  var trainedAttack: Float { (1 + fraction(.attack)) * (1 + affinity) }
  var trainedDefense: Float { (1 - 0.55 * fraction(.defense)) * (1 - affinity * 0.4) }
}

extension Quest {
  var heroXP: Int { [150, 250, 300, 450, 300, 350, 400, 600][i] }
}

extension Arena {
  func heal(_ amount: Float) {
    hp = min(profile.healthLimit, hp + amount)
  }
  func storyXP(_ k: Int) -> Int { [400, 600, 1000][k] + 200 * land.i }
  func questReward(_ xp: Int, _ title: String) {
    let level = profile.training.level
    let current = race
    profile.training.reward(xp, race: current)
    let gain = profile.training.level - level
    let progress =
      gain > 0
      ? tr("Nv. ", "Lv. ") + String(profile.training.level)
        + "   •   +\(gain * HeroProgress.perLevel) " + tr("puncte", "points")
      : level == HeroProgress.cap ? tr("Nivel maxim", "Max level") : title
    say(title + "   •   +\(xp) XP" + (progress == title ? "" : "   •   " + progress))
  }
  func huntKill() {
    guard var hunt = profile.training.hunt, !hunt.done else { return }
    hunt.progress += 1
    profile.training.hunt = hunt
    if hunt.done {
      say(tr("Vânătoare gata! Revino la un ghid.", "Hunt complete! Return to a guide."))
      sound(.clear)
    }
  }
  var offer: Hunt { profile.training.hunt ?? Hunt(job: boardChoice) }
  func huntAction() {
    guard mode == .contracts, surface else { return }
    guard local == boardChoice else {
      followCourse(11 + boardChoice)
      return
    }
    let task = offer
    if task.done {
      profile.training.hunt = nil
      questReward(task.reward, tr("Vânătoare", "Hunt"))
      sound(.clear)
      course = nil
    } else {
      profile.training.hunt = task
      course = 14
      say(tr("Învinge inamici", "Defeat enemies") + "   \(task.progress) / \(task.quota)")
      sound(.choose)
    }
    change(.battle)
    save()
  }

  // Saved entries reference the character's live mastery, so switching never rolls back XP.
  var savedName: String? {
    let h = profile.training
    if vaultSelection < 3 { return h.races[vaultSelection]?.name }
    return h.powers[vaultSelection - 3].map(profile.title)
  }
  var heldName: String? {
    vaultSelection < 3 ? race.name : power.map(profile.title)
  }
  func vaultAction(_ store: Bool) {
    guard inTown else {
      heroMessage = tr("Revino în oraș cu I pentru a schimba.", "Return to town with I to switch.")
      return
    }
    let i = vaultSelection
    if store {
      guard let name = heldName else {
        heroMessage = tr("Obține întâi o putere.", "Roll a power first.")
        return
      }
      if name == savedName { return }
      if let old = savedName, !replacing {
        replacing = true
        heroMessage =
          tr("Înlocuiești ", "Replace ") + old + tr(" cu ", " with ") + name + "?   Enter / Esc"
        return
      }
      replacing = false
      if i < 3 {
        profile.training.races[i] = race
      } else {
        profile.training.powers[i - 3] = power
      }
      heroMessage = tr("Salvat   •   ", "Saved   •   ") + name
    } else {
      guard let name = savedName else {
        heroMessage = tr("S   Salvează aici", "S   Save here")
        return
      }
      if i < 3, let selected = profile.training.races[i] {
        profile.progress.race = selected
        choice = selected
      } else if i >= 3, let selected = profile.training.powers[i - 3] {
        resetDragon()
        profile.active = selected
        profile.weaponMode = false
        preview = selected
        result = nil
        casts = []
        special = nil
        bolts.removeAll { !$0.hostile }
        combo = 0
        cast = 0
        pendingStrike = nil
      }
      heroMessage = tr("Echipat   •   ", "Equipped   •   ") + name
    }
    sound(.reveal)
    save()
  }

  func progressionKey(_ k: UInt16) -> Bool {
    if mode == .contracts && k == 3 {
      huntAction()
      return true
    }
    if (playing || ((mode == .gacha || mode == .races) && reveal <= 0)) && (k == 24 || k == 120) {
      replacing = false
      heroMessage = ""
      change(.hero)
      return true
    }
    guard mode == .hero else { return false }
    if replacing {
      if k == 36 { vaultAction(true) }
      if k == 53 {
        replacing = false
        heroMessage = ""
      }
      return true
    }
    heroMessage = ""
    if k == 53 || k == 24 || k == 120 {
      change(.battle)
    } else if k == 34 {
      retry()
    } else if let n = numberKeys.prefix(6).firstIndex(of: k) {
      vaultSelection = n
      sound(.choose)
    } else if k == 36 || k == 1 {
      vaultAction(k == 1)
    } else if k == 125 || k == 126 {
      let count = Attribute.allCases.count
      statRow = (statRow + (k == 125 ? 1 : count - 1)) % count
    } else if k == 123 || k == 124 {
      stepSize = (stepSize + (k == 124 ? 1 : 3)) % 4
    } else if k == 49 || (400..<(400 + UInt16(Attribute.allCases.count * 4))).contains(k) {
      if k != 49 {
        statRow = Int(k - 400) / 4
        stepSize = Int(k - 400) % 4
      }
      let a = Attribute.allCases[statRow]
      let oldHealth = profile.healthLimit
      let oldStamina = profile.staminaLimit
      if profile.training.spend(a, [1, 15, 100, Attribute.cap][stepSize]) {
        hp += profile.healthLimit - oldHealth
        stamina += profile.staminaLimit - oldStamina
        sound(.coin)
        save()
      } else {
        heroMessage =
          profile.training.stats[statRow] == Attribute.cap
          ? tr("Atribut la maxim", "Stat at maximum") : tr("Ai nevoie de puncte", "No points left")
      }
    }
    return true
  }
}
