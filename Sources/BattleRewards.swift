import Foundation

extension Breed {
  var levels: Int {
    switch self {
    case .nadir: return 200
    case .emperor: return 150
    case .kraken: return 100
    case .aster: return 80
    case .roc: return 70
    default: return guardian ? 45 : boss ? 20 : 3
    }
  }
  var spoils: (Weapon, Power) {
    switch self {
    case .oni: return (.sword, .fire)
    case .wing: return (.bow, .wind)
    case .brute: return (.hammer, .stone)
    case .wolf: return (.twin, .frost)
    case .spider: return (.bow, .nature)
    case .wisp: return (.sword, .thunder)
    case .king: return (.hammer, .blood)
    case .drake: return (.axe, .wyrm)
    case .glacier: return (.crossbow, .prism)
    case .queen: return (.twin, .gravity)
    case .titan: return (.axe, .dune)
    case .shade: return (.crossbow, .void)
    case .aster: return (.brand, .aether)
    case .ray: return (.crossbow, .tide)
    case .moth: return (.twin, .sun)
    case .giant: return (.axe, .magma)
    case .sphinx: return (.brand, .chrono)
    case .specter: return (.fists, .raven)
    case .hydra: return (.reaver, .aurora)
    case .roc: return (.brand, .aurora)
    case .kraken: return (.fists, .chrono)
    case .emperor: return (.reaver, .wyrm)
    case .nadir: return (.reaver, .aether)
    }
  }
}
extension Profile {
  var drops: Set<Power> {
    get { droppedPowers ?? [] }
    set { droppedPowers = newValue }
  }
  // Keep early progression intact, then scale gradually through 500.
  func highLevelBonus(_ level: Int, after baseline: Int) -> Float {
    1 + Float(max(0, level - baseline)) * 0.008
  }
  mutating func grantLevels(_ amount: Int) -> String {
    let w = weapon
    let old = level(w)
    let newLevel = min(Self.cap, old + amount)
    log.levels[w.i] = newLevel
    var result = newLevel > old ? "\(w.name) +\(newLevel-old)" : ""
    if let p = active {
      let rank = ranks[p.i]
      ranks[p.i] = min(Self.cap, rank + amount)
      if ranks[p.i] == Self.cap { xp[p.i] = 0 }
      if rank < ranks[p.i] {
        if !result.isEmpty { result += "   •   " }
        result += title(p) + " +\(ranks[p.i]-rank)"
      }
    }
    return result
  }
}
extension Arena {
  func battleReward(_ enemy: Breed) {
    var notes = [String]()
    let gain = profile.grantLevels(enemy.levels)
    if !gain.isEmpty { notes.append(gain) }
    if enemy.boss || profile.kills % 5 == 0 {
      let (weapon, magic) = enemy.spoils
      if !profile.owned.contains(weapon) {
        profile.owned.append(weapon)
        notes.append("B  + " + weapon.name)
      }
      if profile.drops.insert(magic).inserted {
        notes.append("G  + " + magic.name)
      }
    }
    if !notes.isEmpty {
      rewardInfo = notes.joined(separator: "    •    ")
      rewardTime = 3.1
    }
  }
  func claimMagic() {
    guard mode == .gacha, inTown, reveal <= 0, let p = preview, profile.drops.contains(p) else {
      return
    }
    if power != nil && power != p && confirmDrop != p {
      confirmDrop = p
      sound(.choose)
      return
    }
    confirmDrop = nil
    profile.drops.remove(p)
    if profile.ranks[p.i] == 0 {
      profile.ranks[p.i] = 1
    } else {
      profile.ranks[p.i] = min(Profile.cap, profile.ranks[p.i] + 5)
    }
    if profile.ranks[p.i] == Profile.cap { profile.xp[p.i] = 0 }
    profile.active = p
    profile.weaponMode = false
    resetDragon()
    pendingStrike = nil
    casts = []
    special = nil
    combo = 0
    cast = 0
    bolts.removeAll { !$0.hostile }
    sound(.reveal)
    change(.battle)
    say(profile.title(p) + tr("   •   Nv. ", "   •   Lv. ") + String(profile.ranks[p.i]))
    save()
  }
}
