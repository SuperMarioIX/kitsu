import Foundation
import simd

enum OutpostKind: CaseIterable {
  case village, watch, ruin, market, bell, grove
  var radius: Float {
    switch self {
    case .village: return 27
    case .grove: return 5
    default: return 12
    }
  }
  var charted: Bool { self == .village || self == .watch }
}
struct CoinChest {
  let id: Int, position: V2, heading: Float, coins: Int
  var trim: Int { coins >= 1750 ? 0xffac32 : coins >= 750 ? 0x62f3e5 : 0xffb088 }
}
struct Outpost {
  enum Part { case tower, home, hall, stall, pillar, belfry }
  struct Building {
    let part: Part, position: V2, angle: Float, radius: Float
  }
  let id: Int, kind: OutpostKind, center: V2, angle: Float, domain: Domain
  var buildings = [Building]()
  var loot = [CoinChest]()
  static let courseStart = 30
  static let keyStart: UInt16 = 600
  var gateWidth: Float { [9, 11, 8][(id + domain.i) % 3] }
  var title: String {
    switch kind {
    case .village:
      return [
        ["Akari", "Momiji", "Hoshino", "Suzume", "Kohaku", "Tsubaki"],
        ["Mira", "Nalua", "Iona", "Pelago", "Azura", "Selka"],
        ["Damar", "Aurum", "Shams", "Vesta", "Liora", "Soraya"],
      ][domain.i][id % 6]
    case .watch: return tr("Turn de veghe", "Watchtower")
    case .ruin: return tr("Curtea ruinată", "Broken Court")
    case .market: return tr("Bazarul călătorilor", "Travelers’ Market")
    case .bell: return tr("Clopotul din vale", "Valley Bell")
    case .grove: return tr("Poiana tainică", "Secret glade")
    }
  }
  func point(_ x: Float, _ z: Float) -> V2 {
    center + dir(angle - pi / 2) * x + dir(angle) * z
  }
  init(_ domain: Domain, _ kind: OutpostKind, _ id: Int, _ center: V2, _ angle: Float) {
    self.domain = domain
    self.kind = kind
    self.id = id
    self.center = center
    self.angle = angle
    func place(_ part: Part, _ x: Float, _ z: Float, _ radius: Float, _ turn: Float = 0) {
      let b = Building(part: part, position: point(x, z), angle: angle + turn, radius: radius)
      buildings.append(b)
    }
    // IDs are independent of the old town chests, sanctuaries and draw order.
    var rng = Random(UInt64(73401 + 1301 * domain.i + 17 * id))
    func chest(_ x: Float, _ z: Float, _ tier: Int) {
      let amount = [250, 750, 1750][tier] + 50 * Int(rng.next() * [9, 14, 26][tier])
      let p = point(x, z)
      let facing = x == 0 ? angle : yaw(center - p)
      let key = domain.i * 1000 + 10 * id + loot.count
      loot.append(CoinChest(id: key, position: p, heading: facing, coins: amount))
    }
    let sign: Float = id % 2 == 0 ? 1 : -1
    switch kind {
    case .village:
      for s: Float in [-1, 1] {
        place(.tower, s * gateWidth, 12, 3.47)
        if (id + domain.i) % 3 == 1 && s == -sign {
          place(.belfry, s * 14, 0, 3.15)
        } else {
          place(.home, s * 15, 0, 4.22, s * pi / 2)
        }
        place(.home, s * 13, -12, 4.22, s * pi / 4)
      }
      place(.hall, 0, -18, 5.02)
      place(.stall, 7 * sign, 1, 2.7, sign * pi / 2)
      chest(0, 6, 0)
      chest(-sign * 8, -6, 1)
      chest(sign * 6, -14, 2)
    case .watch:
      place(.tower, 0, -3, 3.47)
      chest(0, 3, 1)
    case .ruin:
      for s: Float in [-1, 1] {
        place(.pillar, s * 3.6, -4, 1.6)
        place(.pillar, s * 6.4, 3, 1.6)
      }
      chest(0, 0, 2)
    case .market:
      for s: Float in [-1, 1] { place(.stall, s * 5, 0, 2.7, s * pi / 2) }
      chest(0, -2, 0)
    case .bell:
      place(.belfry, 0, -3, 3.15)
      chest(0, 2, 1)
    case .grove: chest(0, 0, id % 4 == 0 ? 2 : 0)
    }
  }
}

extension Domain {
  // One deterministic survey per continent. Keep villages spread around the
  // compass. Smaller sites fill the gaps between roads and forest clearings.
  private static let surveys = allCases.map { $0.survey() }
  var outposts: [Outpost] { Self.surveys[i] }
  private func survey() -> [Outpost] {
    var result = [Outpost]()
    var rng = Random(UInt64(79337 + i * 1523))
    let hazards = guides + Self.shrines + patrols + stations + camps
    let tasks = (0..<12).flatMap { job($0).points }
    let paths = (routes + trails).flatMap { zip($0, $0.dropFirst()) }
    func clear(_ p: V2, _ r: Float) -> Bool {
      let radius = length(p)
      if radius < 255 + r || rim(p) - radius < 32 + 1.5 * r { return false }
      if length(p - Self.haven) < 175 + r || length(p - harbor) < 58 + r { return false }
      for peak in [Self.needle, Self.volcano] where length(p - peak.position) < peak.radius + r {
        return false
      }
      if hazards.contains(where: { length(p - $0) < 38 + r }) { return false }
      if tasks.contains(where: { length(p - $0) < 14 + r }) { return false }
      if result.contains(where: { length(p - $0.center) < $0.kind.radius + r + 46 }) {
        return false
      }
      for (a, b) in paths {
        let edge = b - a
        let t = clamp(dot(p - a, edge) / max(0.01, length_squared(edge)), 0, 1)
        if length(p - a - t * edge) < r + 6 { return false }
      }
      return true
    }
    for kind in OutpostKind.allCases {
      let count = kind == .watch || kind == .grove ? 12 : 6
      for j in 0..<count {
        let sector = (Float(j) + 0.5) * tau / Float(count)
        for trial in 0..<1200 {
          let spread: Float = trial < 80 ? pi / Float(count) : trial < 300 ? 0.9 : pi
          let axis = dir(sector + rng.range(-spread, spread))
          let minR = kind.radius + 255
          let maxR = rim(axis) - (32 + 1.5 * kind.radius)
          let distance = rng.range(
            minR, kind == .watch && j.isMultiple(of: 2) && trial < 40 ? min(337, maxR) : maxR)
          let p = axis * distance
          if !clear(p, kind.radius) { continue }
          let angle = yaw(-p) + rng.range(-0.75, 0.75)
          result.append(Outpost(self, kind, result.count, p, angle))
          break
        }
      }
    }
    return result
  }
}

extension Arena {
  func collected(_ chest: CoinChest) -> Bool { profile.outdoorLoot?.contains(chest.id) == true }
  func remaining(_ site: Outpost) -> Int { site.loot.filter { !collected($0) }.count }
  var nearbyChest: CoinChest? {
    guard surface, bodyLift < 2.5, length_squared(pos) > 240 * 240 else { return nil }
    for site in land.outposts where length_squared(site.center - pos) < 26 * 26 {
      if let chest = site.loot.first(where: {
        !collected($0) && length_squared($0.position - pos) < 16
      }) {
        return chest
      }
    }
    return nil
  }
  func openChest(_ chest: CoinChest) {
    guard nearbyChest?.id == chest.id else { return }
    if profile.outdoorLoot == nil { profile.outdoorLoot = [] }
    profile.outdoorLoot?.insert(chest.id)
    profile.money += chest.coins
    lastChest = (chest.id, t)
    save()
    sound(.coin)
    spray(xyz(chest.position, 1.25), 0xffc23e, 36, 5)
    rings.append(Pulse(pos: chest.position, radius: 3, color: chest.trim))
    messages.append(
      Message(pos: xyz(chest.position, 2.3), value: "+\(chest.coins)", color: 0xffde68))
    say(tr("Cufăr   +\(chest.coins) de bani", "Chest   +\(chest.coins) coins"))
  }
  func avoidBuildings(_ candidate: V2) -> V2 {
    guard !dragon.airborne else { return candidate }
    var q = candidate
    for site in land.outposts where length_squared(q - site.center) < 28 * 28 {
      for b in site.buildings {
        let v = q - b.position
        if length_squared(v) < b.radius * b.radius {
          q = b.position + (v == .zero ? dir(b.angle) : unit(v)) * b.radius
        }
      }
    }
    return q
  }
  // Shorten the third-person camera arm when a wall lies between the
  // player and the eye. Blend at the sides so a near miss stays smooth.
  func clearView(_ back: V2, _ distance: Float) -> Float {
    if inCave { return caveCamera(back,distance) }
    guard surface, !dragon.airborne, !transformed, length_squared(pos) > 220 * 220 else {
      return distance
    }
    var arm = distance
    for site in land.outposts where length_squared(site.center - pos) < 42 * 42 {
      for b in site.buildings {
        let v = b.position - pos
        let along = dot(v, back)
        if along <= 0 || along > distance + b.radius + 1 { continue }
        let side = length(v - back * along)
        if side >= b.radius + 1 { continue }
        let depth = sqrt(max(0, b.radius * b.radius - side * side))
        let clear = max(1.62, along - depth - 0.55)
        let weight = easeStroke(b.radius + 1 - side) * easeStroke(along / 1.5)
        arm = min(arm, distance + (clear - distance) * weight)
      }
    }
    return arm
  }
  var outpostCourse: Outpost? {
    guard let n = course, n >= Outpost.courseStart, surface else { return nil }
    let id = n - Outpost.courseStart
    return land.outposts.indices.contains(id) ? land.outposts[id] : nil
  }
  func outpostKey(_ k: UInt16) -> Bool {
    if playing && k == 36, let chest = nearbyChest {
      openChest(chest)
      return true
    }
    guard mode == .map, surface, !localMap, !trailPage else { return false }
    if k == 29 {
      let sites = land.outposts.filter { $0.kind.charted && remaining($0) > 0 }
      if let nearest = sites.min(by: {
        length_squared($0.center - pos) < length_squared($1.center - pos)
      }) {
        followCourse(Outpost.courseStart + nearest.id)
      } else {
        change(.battle)
        say(tr("Toate turnurile și satele au fost cercetate.", "All towers and villages searched."))
      }
      return true
    }
    let index = Int(k) - Int(Outpost.keyStart)
    guard land.outposts.indices.contains(index), land.outposts[index].kind.charted else {
      return false
    }
    followCourse(Outpost.courseStart + index)
    return true
  }
}
