import Foundation
import simd

enum Ore: Int, CaseIterable {
  case jade, ember, glacier
  var i: Int { rawValue }
  var title: String { [tr("Jad", "Jade"), tr("Jar", "Ember"), tr("Azur", "Azure")][i] }
  var color: Int { [0x42ffc0, 0xff7933, 0x5cceff][i] }
  var rock: Int { [0x116961, 0xa43026, 0x19469e][i] }
}
struct Vein {
  let id: Int
  var zone: Int { id / 2 }
  static var total: Int { all.count + Jade.deposits.count }
  var mineral: Ore {
    if id >= Self.all.count { return id.isMultiple(of: 2) ? .jade : .glacier }
    return Ore(rawValue: zone % 3)!
  }
  var pos: V2 {
    if id >= Self.all.count { return Jade.center + Jade.deposits[id - Self.all.count] }
    return World.gallery(zone) + World.axis(zone) * (id % 2 == 0 ? 28 : 37) + World.lateral(zone)
      * (id % 2 == 0 ? 2.85 : -2.85)
  }
  static let all = (0..<12).map { Vein(id: $0) }
  static func mapIcon(_ i: Int) -> V2 { World.gallery(i) + World.axis(i) * 32 }
}
extension Weapon {
  var crafted: Bool { i >= Weapon.brand.i && i <= Weapon.reaver.i }
  var recipe: [Int] {
    switch self {
    case .brand: return [2, 0, 0]
    case .fists: return [2, 4, 0]
    case .reaver: return [2, 2, 4]
    default: return [0, 0, 0]
    }
  }
  var materials: String {
    let required = recipe
    return Ore.allCases.filter { required[$0.i] > 0 }.map { "\(required[$0.i]) × " + $0.title }
      .joined(separator: "   +   ")
  }
}
extension Profile {
  var stock: [Int] {
    get { oreStock ?? [0, 0, 0] }
    set { oreStock = newValue }
  }
  func hasOre(_ w: Weapon) -> Bool {
    let costs = w.recipe
    return Ore.allCases.allSatisfy { stock[$0.i] >= costs[$0.i] }
  }
}
extension Arena {
  var nearestVein: Vein? {
    guard bodyLift < 1.7 && (inCave || atHome) else {return nil}
    let veins=inCave ? Jade.veins:Vein.all
    return veins.filter {length_squared($0.pos-pos)<$0.reach*$0.reach}
      .min {length_squared($0.pos-pos)<length_squared($1.pos-pos)}
  }
  var minedTarget: Vein? {
    guard let point = pin else { return nil }
    return Vein.all.first { $0.pos == point }
  }
  func mineKey(_ k: UInt16) -> Bool {
    guard atHome || inCave else { return false }
    if mode == .map {
      let zone: Int
      if (250..<256).contains(k) {
        zone = Int(k - 250)
      } else if let choice = [UInt16(12), 13, 14].firstIndex(of: k) {
        let options = Vein.all.filter { $0.zone % 3 == choice }
        let best = options.min { routeCost($0) < routeCost($1) }!
        zone = best.zone
      } else {
        return false
      }
      let target = Vein.all.filter { $0.zone == zone }.min { routeCost($0) < routeCost($1) }!
      gatePin = nil
      targetZone = nil
      pin = target.pos
      change(.battle)
      sound(.choose)
      say(
        tr(
          "B  Târnăcop   •   Ține click lângă filon",
          "B  Pickaxe   •   Hold click beside a deposit"))
      return true
    }
    return false
  }
  private func routeCost(_ v: Vein) -> Float {
    length(v.pos - pos) + (oreCooldown[v.id] > 0 ? 150 + oreCooldown[v.id] : 0)
  }
  func smithImpact(_ index: Int, _ p: Power?, _ base: Float) {
    let w = profile.weapon
    let m = monsters[index]
    switch w {
    case .brand:
      if length(m.pos - pos) < 7 {
        hit(index, base * 0.65, p)
        rings.append(Pulse(pos: m.pos, radius: 2.9, color: w.hue))
      }
    case .fists:
      punches = (punches + 1) % 3
      if punches == 0 {
        hit(index, base, p)
        heal(6)
        rings.append(Pulse(pos: m.pos, radius: 3.6, color: w.hue))
        spray(xyz(m.pos, 0.7), w.hue, 16, 5)
      }
    case .reaver:
      rings.append(Pulse(pos: m.pos, radius: 7.5, color: w.hue))
      for j in monsters.indices where length(monsters[j].pos - m.pos) < 7.5 && monsters[j].life > 0
      {
        monsters[j].ice = monsters[j].kind.boss ? 0.22 : 1.25
        if j != index { hit(j, base * 0.85, p) }
        spray(xyz(monsters[j].pos, 1.3), w.hue, 11, 4)
      }
    default: break
    }
  }
}
extension Arena {
  var strikeDuration: Float {
    let interval = attackInterval
    return min(0.43, interval * 0.91)
  }
  var strikeProgress: Float { clamp(1 - cast / strikeDuration, 0, 1) }
  var thrust: Float {
    cast > 0 ? (closeCombat ? extensionAt(strikeProgress) : sin(pi * strikeProgress)) : 0
  }
  func handPos(_ d: Float, _ stride: Float) -> V3 {
    let p = thrust
    if holdingPick {return pickPose.grip + pickPose.axis * (d*0.235)}
    if useWeapon && profile.weapon == .fists {
      let jab = (swing == 1) == (d < 0) ? p : 0
      return V3(
        d * (0.77 + jab * 0.13), 0.77 + jab * 0.42 + 0.056 * sin(t * 5 + d), 0.044 + jab * 0.96)
    }
    if closeCombat { return gripAt(strikeProgress, d) }
    if useWeapon {
      let bow = V3(-0.64, 1.16 + 0.052 * releaseKick, 0.69 - 0.13 * releaseKick)
      if d < 0 { return bow }
      return bow + V3(0.26 * drawLength, 0, -drawLength)
    }
    if d < 0 { return V3(-0.54, 0.8 + p * 0.23, 0.32 + p * 0.31) }
    if voyage.dip>0.15 && cast<=0 {
      let a=voyage.stroke+d*pi/2
      return V3(d*(0.56+0.24*cos(a)),0.99+0.42*sin(a),0.21+0.61*cos(a))
    }
    let spread = max(motion.tuck, dragon.wings.air) * (1 - p)
    let raised = 0.37 * spread + 0.04 * sin(t * 3)
    return V3(
      d * (0.48 + 0.34 * spread), 0.77 + raised, -stride * 0.29 - p * 0.18 - motion.crouch * 0.32)
  }
}
