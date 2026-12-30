import Foundation
import simd

enum StrikeStyle { case shot, cut, thrust, smash, jab, pair }
extension Weapon {
  var style: StrikeStyle {
    switch self {
    case .bow, .crossbow, .hourglass, .falcon: return .shot
    case .fists: return .jab
    case .staff, .spear, .trident, .inferno: return .thrust
    case .hammer, .axe, .reaver, .anchor, .cleaver: return .smash
    case .twin, .petals, .coral: return .pair
    default: return .cut
    }
  }
  var melee: Bool { style != .shot }
  var effort: Float {
    switch style {
    case .shot: return 0
    case .jab: return 4
    case .pair: return 5
    case .cut: return 7
    case .thrust: return 8
    case .smash: return 12
    }
  }

}
struct Strike {
  let weapon: Weapon
  let direction: V2
  var delay: Float
}
extension Arena {
  var closeCombat: Bool { useWeapon && profile.weapon.melee }
  func spendStamina(_ cost: Float) -> Bool {
    guard stamina >= cost else {
      if tired <= 0 {
        tired = 0.9
        say(tr("Odihnește-te pentru a recupera energie", "Rest to recover stamina"))
      }
      return false
    }
    stamina -= cost
    rest = 0.55
    return true
  }
  func recoverStamina(_ dt: Float) {
    tired = max(0, tired - dt)
    rest = max(0, rest - dt)
    if rest <= 0 {
      stamina = min(profile.staminaLimit, stamina + dt * profile.staminaRate * (inTown ? 3 : 1))
    }
  }
  // Basic attacks and directional Dragon skills share target selection. Baby Mode can
  // turn to a target behind the player, while contact still uses the real weapon arc.
  func combatTarget(_ range: Float, melee: Bool = false) -> Foe? {
    guard !inTown else { return nil }
    let assist = profile.autoAim
    let look = dir(cam)
    var best: Foe?
    var score = Float.infinity
    for foe in monsters where foe.life > 0 {
      let delta = foe.pos - pos
      let distance = length(delta)
      if melee {
        if !withinReach(foe, distance) { continue }
      } else if distance > range || (!assist && distance == range) {
        continue
      }
      let forward = dot(unit(delta), look)
      if assist {
        if foe.kind == .nadir && trial?.stars.isEmpty == false { continue }
      } else {
        if transformed && forward < 0.02 { continue }
        if melee && !canReach(foe, look) { continue }
      }
      let cost = distance + (assist ? 0 : (1 - forward) * 1.25) - (aimID == foe.id ? 0.4 : 0)
      if cost < score {
        score = cost
        best = foe
      }
    }
    return best
  }
  func withinReach(_ foe: Foe, _ distance: Float) -> Bool {
    distance <= attackRange + min(1.55, foe.size * 0.51)
  }
  func canReach(_ foe: Foe, _ direction: V2) -> Bool {
    let delta = foe.pos - pos
    let distance = length(delta)
    guard withinReach(foe, distance) else { return false }
    let arc: Float = profile.weapon.style == .thrust ? 0.74 : 0.24
    return distance < 0.65 || dot(unit(delta), direction) >= arc
  }
  func startSwing(_ target: Foe?) {
    guard pendingStrike == nil, dash <= 0, shot <= 0 else { return }
    let w = profile.weapon
    if !inTown && !spendStamina(w.effort) { return }
    if !locked || profile.autoAim { facing = target.map { yaw($0.pos - pos) } ?? cam }
    swing = 1 - swing
    shot = attackInterval * (guardPower == .thunder ? 0.5 : 1)
    cast = strikeDuration
    pendingStrike = Strike(weapon: w, direction: dir(facing), delay: cast * 0.46)
    sound(.shot)
  }
  func resolveStrike(_ dt: Float) {
    guard var strike = pendingStrike else { return }
    pendingStrike = nil
    guard closeCombat, profile.weapon == strike.weapon, dash <= 0, extraction == nil else { return }
    strike.delay -= dt
    if strike.delay > 0 {
      pendingStrike = strike
      return
    }
    guard !inTown else { return }
    // Test positions at contact. Enemies can move out of a swing during its wind-up.
    var direction = locked ? dir(facing) : strike.direction
    if profile.autoAim, let target = combatTarget(attackRange, melee: true) {
      facing = yaw(target.pos - pos)
      direction = dir(facing)
    }
    let candidates = monsters.indices.filter {
      monsters[$0].life > 0 && canReach(monsters[$0], direction)
    }.sorted { length(monsters[$0].pos - pos) < length(monsters[$1].pos - pos) }
    guard let first = candidates.first else { return }
    let foe = monsters[first]
    // Count landed swings once, even when the blade catches multiple foes.
    let sword = strike.weapon.isSword
    if sword {
      combo = (combo + 1) % 3
      comboWindow = 1.75
    }
    let finisher = sword && combo == 0
    weaponImpact(first, finisher: finisher)
    let contact = xyz(foe.pos, min(foe.height, 1.65))
    spray(contact, strike.weapon.hue, 13, 4.6)
    if finisher {
      rings.append(Pulse(pos: foe.pos, radius: 3.4, color: strike.weapon.hue))
      for side: Float in [-1, 1] {
        let slash = xyz(V2(-direction.y, direction.x) * side * 1.35, 1.25)
        links.append(Link(a: contact - slash, b: contact + slash, color: 0xffeb99, time: 0.22))
      }
      spray(contact, 0xffe1a3, 24, 7)
    }
    // Existing axes, hammers and enchanted weapons keep their own area effects.
    switch strike.weapon {
    case .sword, .brand, .zenith, .petals, .coral, .twin:
      for j in candidates.dropFirst().prefix(strike.weapon == .twin ? 1 : 2) {
        hit(j, profile.weaponDamage * (strike.weapon == .twin ? 1 : 0.6) * (finisher ? 2 : 1), nil)
      }
    default: break
    }
  }
}

func easeStroke(_ f: Float) -> Float {
  let u = clamp(f, 0, 1)
  return u * u * (3 - 2 * u)
}

extension Arena {
  // The same 46% contact frame drives both reach testing and the weapon pose.
  func extensionAt(_ f: Float) -> Float {
    easeStroke((f - 0.17) / 0.29) * (1 - easeStroke((f - 0.49) / 0.51))
  }
  var releaseKick: Float {
    let f = strikeProgress
    return cast > 0 ? sin(min(1, f * 2.6) * pi) : 0
  }
  var drawLength: Float {
    cast > 0 ? 0.09 + 0.53 * easeStroke((strikeProgress - 0.12) / 0.86) : 0.62
  }
  var wristTurn: Float {
    guard useWeapon, cast > 0 else { return 0 }
    let side: Float = swing == 1 ? 1 : -1
    if !closeCombat { return -0.055 * releaseKick }
    let f = strikeProgress
    let arc =
      easeStroke(f / 0.28) - 2 * easeStroke((f - 0.28) / 0.37) + easeStroke((f - 0.65) / 0.35)
    return side * arc * (profile.weapon.style == .cut ? 0.45 : 0.21)
  }
  func gripAt(_ f: Float, _ d: Float) -> V3 {
    let style = profile.weapon.style
    let side: Float = swing == 1 ? -1 : 1
    let wind = easeStroke(f / 0.23) * (1 - easeStroke((f - 0.23) / 0.23))
    let drive = extensionAt(f)
    let through = easeStroke((f - 0.47) / 0.2) * (1 - easeStroke((f - 0.67) / 0.33))
    if style == .pair {
      let cut = d == side ? drive : 0.62 * through
      return V3(d * (0.51 - 0.24 * cut), 0.82 + cut * 0.37 + wind * 0.18, 0.24 + 0.54 * cut)
    }
    if d > 0 {
      if style == .smash || style == .thrust {
        let palm = gripAt(f, -1)
        return palm - swingAxis(f) * 0.24 + V3(0.15, 0, 0)
      }
      return V3(0.46, 0.79 + drive * 0.2, 0.05 - drive * 0.31)
    }
    switch style {
    case .smash:
      return V3(
        -0.39 + 0.2 * drive, 0.89 + 0.62 * wind + 0.24 * drive - 0.17 * through, 0.32 + 0.45 * drive
      )
    case .thrust:
      return V3(-0.42 + drive * 0.22, 0.88 + 0.23 * drive, 0.25 - 0.34 * wind + 0.69 * drive)
    default:
      return V3(
        -0.51 + 0.21 * drive + side * 0.22 * (wind - through), 0.82 + 0.41 * wind + 0.29 * drive,
        0.3 + 0.45 * drive)
    }
  }
  func swingAxis(_ f: Float, _ hand: Float = -1) -> V3 {
    let style = profile.weapon.style
    let side: Float = swing == 1 ? -1 : 1
    let entry = easeStroke(f / 0.24)
    let exit = easeStroke((f - 0.68) / 0.32)
    let phase = easeStroke((f - 0.24) / 0.44)
    let idle = normalize(V3(hand * 0.43, 1, 0.2))
    let axis: V3
    switch style {
    case .thrust:
      axis = V3(0.08, 0.19 - 0.17 * phase, 1)
    case .smash:
      let pitch = -0.48 + 2.54 * easeStroke((f - 0.23) / 0.32)
      axis = V3(0.13 * side, cos(pitch), sin(pitch))
    case .pair:
      let cut = hand == side ? phase : easeStroke((f - 0.42) / 0.32)
      let a = hand * (1.19 - 2.03 * cut)
      axis = V3(sin(a), 0.53 - 0.68 * cut, cos(a))
    default:
      let a = side * (1.35 - 2.7 * phase)
      axis = V3(sin(a), 0.51 - 0.8 * phase, cos(a))
    }
    let blend = entry * (1 - exit)
    return normalize(idle * (1 - blend) + normalize(axis) * blend)
  }
}
