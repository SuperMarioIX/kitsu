import Foundation
import simd

// Distances are measured along the downhill axis. The bends, shoulders and
// tread use the same functions for walking, water geometry and cartography.
struct River {
  let source: V2, axis: V2, phase: Float, start: Float, end: Float
  let drop: Float, descent: Float
  var side: V2 { V2(-axis.y, axis.x) }
  func bend(_ t: Float) -> Float { 9 * sin(0.047 * t + phase) + 5 * sin(0.081 * t) }
  func width(_ t: Float) -> Float {
    5.2 + 1.12 * sin(t * 0.067 + phase) + 1.8 * easeStroke((t - start) / 130)
  }
  func point(_ t: Float, _ offset: Float = 0) -> V2 {
    source + axis * t + side * (bend(t) + offset)
  }
  func level(_ t: Float) -> Float {
    let low = 3.4 + 2.7 * clamp((end - t) / (end - start), 0, 1)
    return (low + drop * (1 - easeStroke((t - start) / descent))) * easeStroke((end - t) / 51)
  }
  func nearby(_ p: V2, _ margin: Float) -> Bool {
    let v = p - source
    let t = dot(v, axis)
    return t > start - margin && t < end + margin && abs(dot(v, side) - bend(t)) < margin
  }
  func bed(_ p: V2, _ height: Float) -> Float {
    let v = p - source
    let t = dot(v, axis)
    guard t > start - 8 && t < end + 7 else { return height }
    let bank = abs(dot(v, side) - bend(t)) - width(t)
    if bank > 10 { return height }
    let blend = easeStroke((t - start + 8) / 8) * (1 - easeStroke((t - end) / 7))
    let h = level(t) - 0.17 + 1.35 * easeStroke((bank + 1.5) / 3.5)
    return height + (h - height) * blend * (1 - easeStroke((bank - 2) / 8))
  }
  var course: [V2] { stride(from: start, through: end, by: Float(4)).map { point($0) } }
}

struct Ascent {
  let peak: Summit, axis: V2
  var side: V2 { V2(-axis.y, axis.x) }
  // Project onto the nearest section of the switchback, so the road is
  // level across its width. Average the shoulders where two bends meet.
  static let turns: [V2] = (0...16).map { j in
    let t = Float(j) / 16
    return V2(t, 0.44 * sin(3 * pi * t) * sin(pi * t))
  }
  func point(_ t: Float) -> V2 {
    let f = t * 16
    let j = min(15, max(0, Int(f)))
    let q = Self.turns[j] + (Self.turns[j + 1] - Self.turns[j]) * (f - Float(j))
    return peak.position + (axis * q.x + side * q.y) * peak.radius
  }
  func ramp(_ p: V2, _ height: Float) -> Float {
    let delta = p - peak.position
    let q = V2(dot(delta, axis), dot(delta, side))
    let r = peak.radius
    if q.x < -12 || q.x > r + 12 || abs(q.y) > 0.44 * r + 12 { return height }
    var total: Float = 0
    var sum: Float = 0
    var best: Float = 0
    for j in 0..<16 {
      let a = Self.turns[j] * r
      if abs(q.x - a.x - r / 32) > 12 + r / 32 { continue }
      let v = Self.turns[j + 1] * r - a
      let u = clamp(dot(q - a, v) / dot(v, v), 0, 1)
      let distance = length(q - a - v * u)
      if distance >= 12 { continue }
      let t = (Float(j) + u) / 16
      let b = 1 - easeStroke((distance - 3.3) / 8.7)
      let weight = b * b / (2 + distance * distance)
      best = max(best, b)
      total += weight
      sum += weight * (8 + peak.altitude * (1 - easeStroke(t + 0.038 * sin(6 * pi * t))))
    }
    if total == 0 { return height }
    let strength =
      best * (1 - easeStroke((q.x / r - 0.875) / 0.125)) * easeStroke((q.x / r + 0.09) / 0.185)
    return height + (sum / total - height) * strength
  }
  var course: [V2] { (0...90).map { point(Float($0) / 90) } }
}

extension Domain {
  // The three rivers drain away from existing towns and quest routes.
  static let basins: [[River]] = allCases.map { d in
    let n = d.i
    return [
      River(
        source: needle.position,
        axis: n == 0 ? V2(-0.3826834, -0.9238795) : V2(0.7071068, -0.7071068),
        phase: [1.2, 4.8, 0][n], start: 23, end: [326, 347, 347][n], drop: 58, descent: 61),
      River(
        source: volcano.position, axis: V2(0.9238795, 0.3826834), phase: [0, 3.6, 4.8][n],
        start: 29, end: [248, 206, 128][n], drop: 70, descent: 83),
      River(
        source: haven, axis: V2(-0.9238795, 0.3826834), phase: [0, 3.6, 0][n],
        start: 91, end: [232, 283, 301][n], drop: 71, descent: 75),
    ]
  }
  static let ascents = [
    Ascent(peak: needle, axis: V2(0, 1)), Ascent(peak: volcano, axis: V2(-1, 0)),
  ]
  var rivers: [River] { Self.basins[i] }
  func shaped(_ p: V2, _ h: Float) -> Float {
    if p.y < -225 && p.x > -136 {
      return rivers[0].bed(p, Self.ascents[0].ramp(p, h))
    }
    if p.y > 136 && p.x > 126 {
      return rivers[1].bed(p, Self.ascents[1].ramp(p, h))
    }
    if p.x < -303 && p.y < -82 {
      let v = p - Self.haven
      var ground = h
      if self == .kitsu && abs(v.y) < 20 && v.x > -73 {
        let t = -v.x
        let bench = 46 + 6 * easeStroke((t - 22) / 27)
        let blend =
          (1 - easeStroke((abs(v.y) - 8) / 12)) * easeStroke((t - 21) / 8)
          * (1 - easeStroke((t - 54) / 19))
        ground += (bench - h) * blend
      }
      return rivers[2].bed(p, ground)
    }
    return h
  }
  func rocky(_ p: V2) -> Bool {
    length_squared(p - Self.haven) < 185 * 185 || length_squared(p - Self.needle.position) < 95 * 95
      || length_squared(p - Self.volcano.position) < 126 * 126
  }
}

enum Jade {
  static let door = Domain.haven + V2(-48, 0)
  static let center = door - V2(94, 0)
  static let exit = center + V2(94, 0)
  static let radius: Float = 100
  static let ceiling: Float = 34
  static var title: String { tr("Peștera de Jad", "Jade Cavern") }
  static let deposits = [
    V2(73, 6), V2(61, -9), V2(32, 11), V2(12, -15), V2(-13, 16), V2(-31, -9),
    V2(-67, 12), V2(-73, -19), V2(23, 68), V2(24, -69), V2(-33, 64), V2(-34, -67),
  ]
  static let veins = deposits.indices.map { Vein(id: Vein.all.count + $0) }
  static func height(_ p: V2) -> Float {
    let q = p - center
    let pond = length(V2(q.x * 0.53, abs(q.y) - 41))
    let ridge = 2.8 + 0.84 * sin(q.x * 0.093) * cos(q.y * 0.13) + 10 * easeStroke((q.x - 51) / 44)
    return ridge * easeStroke((pond - 16) / 9)
  }
  // The tall pillars remain solid at flight height. Smaller shards around
  // each pool only deflect walking characters.
  static let pillars: [(V2, Float)] = [(V2(-55, 0), 11.8), (V2(0, 41), 6.4), (V2(0, -41), 6.4)]
  static let shards: [V2] = [-41, 41].flatMap { z in
    stride(from: 1, to: 37, by: 3).map { k in
      let a = tau * Float(k) / 37
      return V2(39 * cos(a), Float(z) + 20.6 * sin(a))
    }
  }
  static let garden: [V2] = (0..<20).compactMap { j in
    let q = dir(Float(j) * 2.4) * (81 + 7 * sin(Float(j) * 3.8))
    guard abs(q.y) > 22, !deposits.contains(where: { length($0 - q) < 9 }) else { return nil }
    return q
  }
  static func limit(_ p: V2, flying: Bool) -> V2 {
    var q = inside(p - center, radius - 3)
    func avoid(_ site: V2, _ r: Float) {
      if length_squared(q - site) < r * r { q = site + (q == site ? V2(1, 0) : unit(q - site)) * r }
    }
    for (site, r) in pillars { avoid(site, r) }
    if !flying {
      for v in veins {avoid(v.pos-center,1.12+v.scale*0.71)}
      for site in shards { avoid(site, 1.36) }
      for site in garden { avoid(site, 3.5) }
    }
    return center + q
  }
}

extension Arena {
  func caveCamera(_ back: V2, _ distance: Float) -> Float {
    let v = pos - Jade.center
    let projection = dot(v, back)
    let reach = sqrt(max(0, projection * projection + 101 * 101 - length_squared(v))) - projection
    var arm = min(distance, max(1.62, reach))
    if back.x > 0.01 && abs(v.y) < 15 && bodyLift < 14 {
      arm = min(arm, max(1.62, (97 - v.x) / back.x))
    }
    for (site, r) in Jade.pillars {
      let along = dot(site - v, back)
      let gap = length(site - v - back * along)
      if along > 0 && gap < r {
        arm = min(arm, max(1.62, along - sqrt(r * r - gap * gap) - 0.4))
      }
    }
    return arm
  }
  var inCave: Bool { caveFoes != nil }
  var flightCap: Float { inCave ? Jade.ceiling : 400 }
  var caveDoor: Bool { atHome && bodyLift < 2.5 && length_squared(pos - Jade.door) < 36 }
  var caveExit: Bool { inCave && bodyLift < 2.5 && length_squared(pos - Jade.exit) < 36 }
  var caveTarget: V2? {
    if inCave { return caveSelection.flatMap { $0 == 0 ? Jade.exit : Jade.veins[$0 - 1].pos } }
    return nil
  }
  func leaveCave() {
    if let foes = caveFoes { monsters = foes }
    caveFoes = nil
    caveSelection = nil
  }
  func crossThreshold() {
    stowPick()
    let leaving = inCave
    if leaving {
      leaveCave()
    } else {
      caveFoes = monsters
      monsters = []
    }
    clearInput()
    resetDragon()
    motion = Traversal()
    playerVelocity = .zero
    bolts = []
    bits = []
    messages = []
    links = []
    casts = []
    fieldHazards = []
    trails = []
    rings = []
    pendingStrike = nil
    extraction = nil
    dash = 0
    sprintTime = 0
    course = nil
    pin = nil
    gatePin = nil
    targetZone = nil
    pos = leaving ? Jade.door + V2(7, 0) : Jade.exit - V2(8, 0)
    cam = leaving ? pi / 2 : -pi / 2
    facing = cam
    sound(.reveal)
    say(leaving ? land.havenName : Jade.title + tr("   •   M   Hartă", "   •   M   Map"))
  }
  func caveKey(_ k: UInt16) -> Bool {
    if playing && k == 36 && (caveDoor || caveExit) {
      crossThreshold()
      return true
    }
    if atHome && mode == .map && !localMap && !trailPage && k == 8 {
      if met(3) { followCourse(22) } else { followCourse(15) }
      return true
    }
    guard inCave && mode == .map else { return false }
    switch k {
    case 46, 53: change(.battle)
    case 34: retry()
    case 51:
      caveSelection = nil
      change(.battle)
    case 18, 19, 20:
      let kind: Ore = k == 18 ? .jade : .glacier
      let available = Jade.veins.filter { $0.mineral == kind && oreCooldown[$0.id] <= 0 }
      if k == 20 {
        caveSelection = 0
      } else if let nearest = available.min(by: {
        length_squared(pos - $0.pos) < length_squared(pos - $1.pos)
      }) {
        caveSelection = nearest.id - Vein.all.count + 1
      } else {
        say(tr("Filoanele se refac.", "Deposits are replenishing."))
      }
      change(.battle)
    default: break
    }
    return true
  }
}
