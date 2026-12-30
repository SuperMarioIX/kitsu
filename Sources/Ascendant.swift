import Foundation
import simd

struct CameraSettings: Codable {
  var sensitivity = 100, zoom = 100, field = 52, tilt = 0, turnSpeed = 100
  var invert = false, chase = true
  mutating func adjust(_ k: Int, _ up: Bool) {
    let d = up ? 1 : -1
    switch k {
    case 0: sensitivity = min(250, max(20, sensitivity + 10 * d))
    case 1: zoom = min(155, max(75, zoom + 5 * d))
    case 2: field = min(76, max(42, field + 2 * d))
    case 3: tilt = min(15, max(-8, tilt + d))
    case 4: turnSpeed = min(220, max(30, turnSpeed + 10 * d))
    case 5: invert.toggle()
    case 6: chase.toggle()
    case 7: self = CameraSettings()
    default: break
    }
  }
  var effective: Float { Float(sensitivity) / 100 * (invert ? -1 : 1) }
  var values: [String] {
    [
      "\(sensitivity)%", "\(zoom)%", "\(field)°", "\(tilt)°", "\(turnSpeed)%",
      invert ? tr("Da", "Yes") : tr("Nu", "No"), chase ? tr("Da", "Yes") : tr("Nu", "No"),
      tr("Reset", "Reset"),
    ]
  }
  var valid: Bool {
    (20...250).contains(sensitivity) && (75...155).contains(zoom) && (42...76).contains(field)
      && (-8...15).contains(tilt) && (30...220).contains(turnSpeed)
  }
}
extension Options {
  var lens: CameraSettings {
    get { camera9 ?? CameraSettings() }
    set { camera9 = newValue }
  }
}
extension Weapon {
  var rewardLand: Domain? { Domain(rawValue: i - 21) }
  var hasArts: Bool { i >= Weapon.anchor.i }
}
extension Arena {
  func awakeningPrice(_ k: Int) -> Int { [1500, 3000, 5000, 0][k] }
  var awakeningCost: Int { awakeningPrice(boardChoice) }
  func awakenedLabel(_ k: Int) -> String {
    if k == 0 { return race.name }
    if k == 1 { return profile.weapon.name }
    if k == 3 { return profile.suit.title }
    return power.map(profile.title) ?? tr("Fără magie", "No magic")
  }
  func requirement(_ k: Int) -> String? {
    if profile.awakened(k) { return tr("Trezire activă", "Awakened") }
    if k == 3 {
      if profile.ledger.cores <= 0 { return armorHint }
      if !inTown { return tr("I • Întoarce-te în oraș", "I • Return to town") }
      return nil
    }
    if !profile.saga.claimed.contains(k * 3 + 2) {
      return tr("Misiunea 3 din ", "Quest 3 in ") + Domain.allCases[k].name
    }
    if k == 1 && profile.level(profile.weapon) < 10 {
      return tr("Arma trebuie să fie la nivelul 10", "Reach weapon level 10")
    }
    if k == 2 {
      guard let p = power, profile.ranks[p.i] >= 20 else {
        return tr("Magia trebuie să fie la nivelul 20", "Reach magic level 20")
      }
      if p == .aether && !etherUp {
        return tr("H în sat • Învinge-l pe Asterion", "H in town • Defeat Asterion")
      }
    }
    if !inTown { return tr("I • Întoarce-te în oraș", "I • Return to town") }
    if profile.money < awakeningPrice(k) { return tr("Bani insuficienți", "Not enough coins") }
    return nil
  }
  func awaken() {
    let k = boardChoice
    guard mode == .awaken, requirement(k) == nil else {
      sound(.hurt)
      return
    }
    profile.money -= awakeningCost
    if k == 0 {
      profile.saga.races.insert(race.i)
    } else if k == 1 {
      profile.saga.weapons.insert(profile.weapon.i)
    } else if k == 3 {
      profile.ledger.cores -= 1
      profile.ledger.awakened.insert(profile.suit)
    } else if let p = power {
      profile.saga.powers.insert(p.i)
    }
    save()
    sound(.clear)
    change(.battle)
    say(awakenedLabel(k) + "   ✦   " + awakeName(k))
    spray(xyz(pos, 1.5), awakeColor(k), 78, 8)
  }
  func invoke(_ k: Int) {
    guard profile.awakened(k) else {
      say(tr("K apoi Tab   •   Trezire", "K then Tab   •   Awakening"))
      return
    }
    guard awakeningTimers[k] <= 0 else { return }
    let c = awakeColor(k)
    let targets = monsters.indices.filter {
      !inTown && monsters[$0].life > 0 && length(monsters[$0].pos - pos) < 26
    }
    guard k == 0 || k == 3 || !targets.isEmpty else { return }
    awakeningTimers[k] = Self.recoveryTimes[k]
    say(awakeName(k))
    if k == 3 {
      shieldHP = Self.shieldStrength
      shieldTime = Self.shieldDuration
    } else if k == 0 {
      safe = max(safe, 3.5)
      heal(45)
      bolts.removeAll { $0.hostile }
      dashCD = 0
    } else {
      let source = k == 1 ? nil : power
      let amount = k == 1 ? profile.weaponTechniqueDamage : powerDamage(power!)
      for j in targets {
        let at = xyz(monsters[j].pos, 1.08)
        if k == 1 {
          links.append(Link(a: xyz(pos, 1), b: at, color: c, time: 0.43))
          links.append(Link(a: at + V3(-2, -1, 0), b: at + V3(2, 2, 0), color: c, time: 0.52))
        } else {
          for d: Float in [-1, 1] {
            links.append(Link(a: at + V3(d * 2, 13, 0), b: at, color: source!.shade, time: 0.56))
          }
          monsters[j].ice = monsters[j].kind.boss ? 0.95 : 3.4
        }
        hit(j, amount * (k == 1 ? (monsters[j].kind.boss ? 26 : 15) : 19), source)
      }
    }
    rings.append(Pulse(pos: pos, radius: k == 0 ? 7 : 26, color: c))
    spray(xyz(pos, 1), c, 48, 9)
    sound(.nova)
  }
  func showDomains() {
    boardChoice = land.i
    change(.worlds)
  }
  func navigationKey(_ k: UInt16) -> Bool {
    let n = numberKeys.firstIndex(of: k)
    if mode == .camera {
      if k == 53 || k == 35 {
        change(menuReturn)
        return true
      }
      if k == 48 {
        change(.settings)
        return true
      }
      if k == 126 || k == 125 { cursorRow = (cursorRow + (k == 126 ? 7 : 1)) % 8 }
      if let n, n < 8 { cursorRow = n }
      if (310..<326).contains(k) { cursorRow = Int(k - 310) / 2 }
      if k == 123 || k == 124 || k == 36 || (310..<326).contains(k) {
        profile.log.options.lens.adjust(cursorRow, k != 123 && (k < 310 || k % 2 == 1))
        save()
        sound(.choose)
      }
      return true
    }
    if mode == .armor && k == 48 {
      boardChoice = 3
      change(.awaken)
      return true
    }
    if mode == .settings && k == 48 {
      change(.camera)
      return true
    }
    if mode == .worlds {
      if k == 34 {
        retry()
        return true
      }
      if k == 31 || k == 53 { change(.battle) }
      if let n, n < 3 {
        boardChoice = n
        sound(.choose)
      }
      if k == 48 {
        realmChoice = 0
        change(.realms)
      }
      if k == 36 {
        sail(Domain.allCases[boardChoice])
        sound(.reveal)
      }
      return true
    }
    if mode == .realms && (k == 2 || (k == 48 && realmOffset > 0)) {
      showDomains()
      return true
    }
    if k == 31 && (playing || mode == .map) && !challenge {
      showDomains()
      return true
    }
    if mode == .book && k == 48 {
      boardChoice = 0
      change(.awaken)
      return true
    }
    if mode == .journal && k == 48 {
      boardChoice = 0
      change(.contracts)
      return true
    }
    if mode == .contracts || mode == .awaken {
      if k == 53 || (mode == .contracts && k == 38) || (mode == .awaken && k == 40) {
        change(.battle)
      } else if k == 48 {
        if mode == .awaken {
          change(.book)
        } else if land == .kitsu {
          change(.journal)
        } else {
          showDomains()
        }
      } else if let n, n < (mode == .awaken ? 4 : 3) {
        boardChoice = n
        sound(.choose)
      } else if k == 36 {
        if mode == .contracts { contractAction() } else { awaken() }
      } else if k == 34 {
        retry()
      }
      return true
    }
    if mode == .map && surface {
      if k == 48 && land == .kitsu {
        localMap.toggle()
        return true
      }
      if (340...342).contains(k) {
        summitTravel(Int(k - 340))
        return true
      }
      if (200...202).contains(k) && !localMap && dawn {
        summitTravel(Int(k - 200))
        return true
      }
      if (330..<338).contains(k) {
        followCourse(Int(k - 330) + 3)
        return true
      }
      if k == 38 && land != .kitsu {
        boardChoice = local ?? 0
        change(.contracts)
        return true
      }
      if n != nil || k == 51 || k >= 200 || [12, 13, 14].contains(k) { course = nil }
      if !localMap, let n, n < 8 {
        followCourse(n + 3)
        return true
      }
      if land != .kitsu {
        if k == 46 || k == 53 || k == 51 { change(.battle) }
        if k == 34 { retry() }
        return true
      }
    }
    if mode == .pause && k == 38 && land != .kitsu && surface {
      boardChoice = 0
      change(.contracts)
      return true
    }
    guard playing, surface else {
      if playing, let n, (6...9).contains(n) {
        invoke(n - 6)
        return true
      }
      return false
    }
    if k == 46 { localMap = false }
    if k == 38 && land != .kitsu {
      boardChoice = local ?? 0
      change(.contracts)
      return true
    }
    if k == 36 && (local != nil || station != nil) {
      continentAction()
      return true
    }
    if let n, (6...9).contains(n) {
      invoke(n - 6)
      return true
    }
    return false
  }
}
