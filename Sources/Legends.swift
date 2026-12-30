import Foundation
import simd

struct WeaponTrail {
  let weapon: Weapon, from: V2, center: V2, strong: Bool
  var age: Float = 0
}
extension Realm {
  var signature: Weapon { [.anchor, .petals, .inferno, .hourglass, .chain, .zenith][i] }
  var vendorName: String { ["Nami", "Ren", "Enzo", "Sahir", "Nyx", "Yrsa"][i] }
  var stall: V2 {
    [V2(-26, -20), V2(28, -16), V2(-27, 17), V2(-26, -19), V2(30, 13), V2(-29, 16)][i]
  }
  var rumor: String {
    [
      tr("La nord-vest, între stâncile albastre", "Northwest, between blue rocks"),
      tr("Sub petalele din nord-est", "Under the northeastern petals"),
      tr("Spre sud-vest, dincolo de lavă", "Southwest, past the lava"),
      tr("La nord-vest, între obeliscuri", "Northwest, between obelisks"),
      tr("Sub luna din sud-est", "Under the southeastern moon"),
      tr("Spre sud-vest, la ghețar", "Southwest at the glacier"),
    ][i]
  }
}
extension Weapon {
  var vendor: Realm? {
    i >= Weapon.anchor.i && i <= Weapon.zenith.i ? Realm(i: i - Weapon.anchor.i) : nil
  }
  func art(_ k: Int) -> String {
    if let d = rewardLand {
      return [
        [tr("Fluturare", "Flutter"), tr("Ploaie", "Arrow Rain")],
        [tr("Recif", "Reef"), tr("Potop", "Deluge")],
        [tr("Torță", "Torch"), tr("Apocalipsă", "Apocalypse")],
      ][d.i][k]
    }
    guard let v = vendor else { return "" }
    return [
      [tr("Harpon", "Harpoon"), tr("Naufragiu", "Shipwreck")],
      [tr("Dans roz", "Rose Dance"), tr("Înflorire", "Bloom")],
      [tr("Fisură", "Fissure"), tr("Vulcan", "Volcano")],
      [tr("Stază", "Stasis"), tr("Recul temporal", "Rewind")],
      [tr("Cătușe", "Shackles"), tr("Descărcare", "Discharge")],
      [tr("Permafrost", "Permafrost"), tr("Spulberare", "Shatter")],
    ][v.i][k]
  }
  func artInfo(_ k: Int) -> String {
    if let d = rewardLand {
      return [
        [
          tr("Ștergi proiectilele din aer.", "Clear incoming missiles."),
          tr("O salvă lovește toate țintele.", "Volley against all targets."),
        ],
        [
          tr("Refaci 20 de viață.", "Recover 20 HP."),
          tr("Valul îngheață inamicii.", "A wave freezes enemies."),
        ],
        [
          tr("Dublu contra boșilor.", "Double against bosses."),
          tr("Daune masive și 2 s de protecție.", "Heavy damage and 2 s of protection."),
        ],
      ][d.i][k]
    }
    guard let v = vendor else { return "" }
    return [
      [
        tr("Atragi grupul spre tine.", "Hook a group toward you."),
        tr("Undă de șoc și 2 s de protecție.", "Shockwave and 2 s of protection."),
      ],
      [
        tr("Tai în cerc și furi viață.", "Slash in a circle and steal HP."),
        tr("Plouă cu lame. Refaci 30 HP.", "Rain blades and heal 30 HP."),
      ],
      [
        tr("Despici solul în linie dreaptă.", "Split the ground in a line."),
        tr("Lava rănește mai tare boșii.", "Lava deals extra damage to bosses."),
      ],
      [
        tr("Îngheți țintele și ștergi proiectile.", "Freeze targets and erase missiles."),
        tr("Refaci 35 HP și resetezi Z și X.", "Heal 35 HP and refresh Z and X."),
      ],
      [
        tr("Legi țintele într-un singur punct.", "Bind foes to a single point."),
        tr("Daune crescute pentru fiecare țintă.", "Each target increases the damage."),
      ],
      [
        tr("Îngheți zona pentru 3 secunde.", "Freeze an area for 3 seconds."),
        tr("Daune duble contra țintelor înghețate.", "Double damage against frozen targets."),
      ],
    ][v.i][k]
  }
}
extension Arena {
  var useWeapon: Bool { !transformed && (power == nil || profile.weaponMode == true) }
  var attackRange: Float { transformed ? 13 : useWeapon ? profile.weapon.range : 23 }
  var attackInterval: Float {
    let base = useWeapon ? 0.34 * profile.weapon.delay / profile.tigerBonus : (power?.rate ?? 0.34)
    return base * (profile.relic == 0 ? 0.8 : 1)
      * (race == .wolfkin || race == .primordial ? 0.8 : 1)
  }
  var weaponOffset: Int { shopIndex >= 15 ? 15 : 0 }
  var raceOffset: Int { choice.i / 6 * 6 }
  var powerOffset: Int { (preview?.i ?? 0) / 10 * 10 }
  var realmOffset: Int { realmChoice / 3 * 3 }
  var nearVendor: Realm? {
    guard let v = realm, length(v.stall - pos) < 3.6 else { return nil }
    return v
  }
  func equip(_ w: Weapon) {
    resetDragon()
    bolts.removeAll { $0.weapon != nil }
    pendingStrike = nil
    profile.weapon = w
    profile.weaponMode = true
    combo = 0
    cast = 0
    punches = 0
  }
  func trade() {
    guard mode == .merchant, let v = nearVendor else { return }
    let w = v.signature
    if !profile.owned.contains(w) {
      guard profile.money >= w.cost else {
        sound(.hurt)
        return
      }
      profile.money -= w.cost
      profile.owned.append(w)
    }
    equip(w)
    change(.battle)
    save()
    spray(xyz(pos, 1.4), w.hue, 52, 6)
    sound(.reveal)
    say(w.name + "   •   5  " + w.art(0) + "   /   6  " + w.art(1))
  }
  func legendKey(_ k: UInt16) -> Bool {
    if mode == .merchant {
      if k == 34 { retry() }
      if k == 53 { change(.battle) }
      if k == 36 { trade() }
      return true
    }
    if k == 48 && !playing && reveal <= 0 {
      switch mode {
      case .realms: realmChoice = realmOffset == 0 ? 3 : 0
      case .shop: shopIndex = weaponOffset == 0 ? 15 : 0
      case .gacha: inspect(powerOffset == 0 ? 10 : 0)
      case .races: choice = Race(rawValue: raceOffset + 6) ?? .human
      default: return false
      }
      sound(.choose)
      return true
    }
    guard playing, extraction == nil else { return false }
    if k == 21 {
      if transformed {
        say(tr("T   Revino la forma normală", "T   Return to normal form"))
        return true
      }
      guard let p = power else {
        requestRoll()
        return true
      }
      pendingStrike = nil
      profile.weaponMode = !useWeapon
      combo = 0
      cast = 0
      sound(.choose)
      let c = useWeapon ? profile.weapon.hue : p.shade
      rings.append(Pulse(pos: pos, radius: 1.64, color: c))
      spray(xyz(pos, 1.07), c, 14, 3)
      say(useWeapon ? profile.weapon.name : profile.title(p))
      save()
      return true
    }
    if k == 23 || k == 22 {
      if !profile.weapon.hasArts {
        say(tr("B în sat  •  Tab pentru arme ascunse", "B in town  •  Tab for hidden weapons"))
        return true
      }
      weaponSkill(k == 23 ? 0 : 1)
      return true
    }
    return false
  }
  func exotic(_ p: Power, _ index: Int, _ center: V2, _ slot: Int) -> Float {
    let m = monsters[index]
    let basic = slot < 0
    switch p {
    case .aurora:
      heal(basic ? 4 : 2)
      monsters[index].ice = m.kind.boss ? 0.14 : 0.59
    case .magma:
      spray(xyz(m.pos, 1), p.shade, 10, 7)
      return m.life < m.maxLife / 2 ? 1.9 : 1.2
    case .chrono:
      monsters[index].ice = m.kind.boss ? 0.19 : 0.88
      dashCD = max(0, dashCD - 0.21)
    case .blood:
      heal(basic ? 3 : 1)
      links.append(Link(a: xyz(m.pos, 1), b: xyz(pos, 1.1), color: p.shade))
      return hp < profile.healthLimit * 0.4 ? 1.4 : 1
    case .dune:
      monsters[index].ice = m.kind.boss ? 0.12 : 0.44
      monsters[index].push = unit(m.pos - pos) * 9
    case .prism:
      if basic {
        let targets = monsters.indices.filter {
          $0 != index && monsters[$0].life > 0 && length(monsters[$0].pos - m.pos) < 9
        }
        for j in targets.prefix(3) {
          links.append(Link(a: xyz(m.pos, 1), b: xyz(monsters[j].pos, 1), color: p.shade))
          hit(j, profile.dmg(p) * 0.65, p)
        }
      } else {
        monsters[index].ice = m.kind.boss ? 0.21 : 0.8
      }
    case .gravity:
      if basic {
        for j in monsters.indices where j != index && length(monsters[j].pos - center) < 9 {
          monsters[j].push = unit(center - monsters[j].pos) * 18
        }
      } else {
        monsters[index].push = unit(center - m.pos) * 14
      }
      return length(m.pos - center) < 2.3 ? 1.25 : 1
    case .raven:
      return m.life < m.maxLife * 0.35 ? 2 : 1
    case .wyrm:
      spray(xyz(m.pos, 1), p.shade, 10, 5)
      if basic {
        rings.append(Pulse(pos: center, radius: 4.7, color: p.shade))
        for j in monsters.indices where j != index && length(monsters[j].pos - center) < 4.7 {
          hit(j, powerDamage(p) * 0.68, p)
        }
      }
      return m.kind.boss ? 1.27 : 1
    default: break
    }
    return 1
  }
  func legendImpact(_ index: Int, _ d: Float) {
    let w = profile.weapon
    let m = monsters[index]
    switch w {
    case .falcon: hit(index, d * 0.35, nil)
    case .coral: heal(4)
    case .anchor: monsters[index].push = unit(pos - m.pos) * 13
    case .petals: heal(3)
    case .hourglass: monsters[index].ice = m.kind.boss ? 0.1 : 0.53
    case .zenith: if m.ice > 0 { hit(index, d * 0.55, nil) }
    case .inferno, .chain, .sunfall:
      let r: Float = w == .chain ? 10 : 5
      if w == .inferno || w == .sunfall { rings.append(Pulse(pos: m.pos, radius: r, color: w.hue)) }
      let nearby = monsters.indices.filter {
        $0 != index && monsters[$0].life > 0 && length(monsters[$0].pos - m.pos) < r
      }
      for j in nearby.prefix(w == .chain ? 3 : nearby.count) {
        links.append(Link(a: xyz(m.pos, 1), b: xyz(monsters[j].pos, 1), color: w.hue))
        hit(j, d * 0.64, nil)
      }
    default: break
    }
  }
  func weaponSkill(_ k: Int) {
    let w = profile.weapon
    guard playing, !inTown, extraction == nil, (0...1).contains(k), weaponTimers[k] <= 0,
      w.hasArts
    else { return }
    let strong = k == 1
    let range: Float = max(23, w.range)
    let enemies = monsters.indices.filter {
      monsters[$0].life > 0 && length(monsters[$0].pos - pos) < range
    }
    guard
      let first = enemies.min(by: {
        length(monsters[$0].pos - pos) < length(monsters[$1].pos - pos)
      })
    else { return }
    let point = monsters[first].pos
    let v = unit(point - pos)
    weaponTimers[k] = (strong ? 16 : 7) * (race == .kitsune ? 0.65 : 1)
    let center = (w == .anchor && strong) || (w == .petals && !strong) ? pos : point
    let radius: Float = center == pos ? range : strong ? 13 : 8
    trails.append(WeaponTrail(weapon: w, from: pos, center: center, strong: strong))
    rings.append(Pulse(pos: center, radius: radius, color: w.hue))
    spray(xyz(center, 1), w.hue, 45, 8)
    if w == .hourglass {
      if strong {
        heal(35)
        specialCD = 0
        cooldowns[0] = 0
        cooldowns[1] = 0
      } else {
        bolts.removeAll { $0.hostile }
      }
    }
    if w == .petals && strong { heal(30) }
    if w == .anchor && strong { safe = max(safe, 2) }
    if w == .falcon && !strong { bolts.removeAll { $0.hostile } }
    if w == .coral && !strong { heal(20) }
    if w == .sunfall && strong { safe = max(safe, 2) }
    let targets = enemies.filter { j in
      if w == .falcon && strong { return true }
      let delta = monsters[j].pos - pos
      if w == .inferno && !strong {
        return dot(delta, v) >= 0 && length(delta - v * dot(delta, v)) < 3.5
      }
      return length(monsters[j].pos - center) <= radius
    }
    for j in targets {
      let m = monsters[j]
      var factor: Float = strong ? 8 : 4
      switch w {
      case .coral: if strong { monsters[j].ice = m.kind.boss ? 1.1 : 3 }
      case .falcon: if strong { factor = 11 }
      case .sunfall: if strong { factor = 16 } else if m.kind.boss { factor = 8 }
      case .anchor: monsters[j].push = unit(pos - m.pos) * (strong ? -28 : 32)
      case .petals: if !strong { heal(5) }
      case .inferno: if strong && m.kind.boss { factor *= 1.8 }
      case .hourglass: if !strong { monsters[j].ice = m.kind.boss ? 0.7 : 2 }
      case .chain:
        if !strong {
          monsters[j].push = unit(point - m.pos) * 37
          monsters[j].ice = 0.38
        } else {
          factor += Float(targets.count) * 2
        }
      case .zenith:
        if strong { if m.ice > 0 { factor *= 2 } } else { monsters[j].ice = m.kind.boss ? 1.35 : 3 }
      default: break
      }
      let at = xyz(m.pos, m.height)
      links.append(Link(a: strong ? at + up * 10 : xyz(pos, 1.4), b: at, color: w.hue, time: 0.29))
      hit(j, profile.weaponTechniqueDamage * factor, nil)
    }
    cast = strikeDuration
    say(w.art(k))
    sound(.nova)
  }
}
