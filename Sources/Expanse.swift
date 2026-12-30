import Foundation
import simd

struct Summit {
  let position: V2
  let radius: Float
  let altitude: Float
  var vector: V4 { V4(position.x, position.y, radius, altitude) }
  func height(_ v: V2) -> Float {
    let u = max(0, 1 - length_squared(position - v) / (radius * radius))
    return altitude * u * u
  }
}
enum Domain: Int, CaseIterable {
  case kitsu, coral, solar
  var i: Int { rawValue }
  var name: String {
    [
      tr("Kitsu", "Kitsu"), tr("Marea de Perle", "Pearl Sea"), tr("Imperiul Solar", "Solar Empire"),
    ][i]
  }
  var city: String {
    [
      tr("Satul Kitsu", "Kitsu Village"), tr("Portul Iris", "Iris Harbor"),
      tr("Cetatea Helion", "Helion Citadel"),
    ][i]
  }
  var color: Int { [0xffbe54, 0x55ffe0, 0xff8160][i] }
  var enemy: Breed { [.roc, .kraken, .emperor][i] }
  var trophy: Weapon { [.falcon, .coral, .sunfall][i] }
  var aspect: String { [tr("Rasă", "Race"), tr("Armă", "Weapon"), tr("Magie", "Magic")][i] }
  var activeName: String {
    [
      tr("Inimă pură", "Pure Heart"), tr("Tăiș spectral", "Spectral Edge"),
      tr("Apoteoză", "Apotheosis"),
    ][i]
  }
  var people: [String] {
    [["Mika", "Rin", "Taro"], ["Neris", "Kai", "Luma"], ["Asha", "Darius", "Sol"]][i]
  }
  var locals: [V2] {
    [
      [V2(-9, 8), V2(9, 8), V2(0, 13)], [V2(-7, -4), V2(7, -4), V2(0, -11)],
      [V2(-6, -4), V2(6, -4), V2(0, -10)],
    ][i]
  }
  var sites: [String] {
    [
      [
        tr("Creasta Vulturului", "Eagle Ridge"), tr("Piscul de Bronz", "Bronze Peak"),
        tr("Muntele Alb", "White Mountain"), tr("Cuibul lui Orin", "Orin's Nest"),
      ],
      [
        tr("Piscul Scoicilor", "Shell Peak"), tr("Stânca Sirenei", "Siren Rock"),
        tr("Colții Mării", "Sea Fangs"), tr("Tronul Coralilor", "Coral Throne"),
      ],
      [
        tr("Muntele de Jar", "Ember Mount"), tr("Dinții Soarelui", "Solar Teeth"),
        tr("Piscul Regal", "Royal Peak"), tr("Arena Soarelui", "Solar Arena"),
      ],
    ][i]
  }
  var throne: V2 { [V2(-182, -81), V2(25, -201), V2(179, 77)][i] }
  static let peaks: [[Summit]] = [
    [
      Summit(position: V2(-69, -169), radius: 62, altitude: 34),
      Summit(position: V2(166, -70), radius: 63, altitude: 30),
      Summit(position: V2(65, 171), radius: 61, altitude: 38),
    ],
    [
      Summit(position: V2(-138, -93), radius: 78, altitude: 35),
      Summit(position: V2(135, -63), radius: 69, altitude: 26),
      Summit(position: V2(-74, 143), radius: 72, altitude: 32),
    ],
    [
      Summit(position: V2(-111, -143), radius: 84, altitude: 35),
      Summit(position: V2(112, -130), radius: 65, altitude: 33),
      Summit(position: V2(-138, 86), radius: 77, altitude: 41),
    ],
  ]
  var peaks: [Summit] { Self.peaks[i] }
  var stations: [V2] { peaks.map { $0.position } + [throne] }
  var camps: [V2] {
    [
      [V2(-97, -114), V2(58, -134), V2(132, 19), V2(-133, 58)],
      [V2(-96, -29), V2(61, -112), V2(68, 62), V2(-38, 88)],
      [V2(30, -100), V2(-104, 6), V2(103, 67), V2(-20, 123)],
    ][i]
  }
  var routes: [[V2]] {
    switch self {
    case .kitsu:
      return [
        [World.boss(0), V2(-25, -135), V2(-42, -133), stations[0], V2(-139, -129), throne],
        [World.boss(1), V2(119, -29), V2(141, -36), stations[1]],
        [World.boss(3), V2(23, 132), V2(50, 142), stations[2]],
        [World.boss(5), V2(-119, -38), V2(-154, -43), throne],
        [World.chest(10), V2(-137, 48), V2(-140, 6), V2(-119, -38)],
        [World.boss(2), V2(132, 19), V2(119, -29)],
      ]
    case .coral:
      return [
        [V2(-14, 0), V2(-43, -19), camps[0], V2(-114, -69), stations[0]],
        [V2(0, -15), V2(-17, -57), V2(24, -92), camps[1], V2(44, -169), throne],
        [V2(14, 0), V2(82, -9), V2(94, -47), stations[1], camps[1]],
        [V2(2, 14), V2(11, 60), camps[3], stations[2]],
        [camps[3], V2(13, 113), camps[2], V2(82, -9)],
      ]
    case .solar:
      return [
        [V2(-12, -9), V2(-29, -66), V2(-74, -79), stations[0]],
        [V2(9, -12), V2(46, -37), camps[0], V2(82, -97), stations[1]],
        [V2(-14, 0), V2(-44, 16), camps[1], V2(-96, 58), stations[2]],
        [V2(14, 0), V2(57, 15), camps[2], V2(132, 92), throne],
        [V2(0, 15), V2(5, 60), camps[3], V2(-96, 58)],
      ]
    }
  }
  // Distances to the coast, clockwise from north. Interpolate between surveyed points.
  private static let shelves: [[Float]] = [
    [
      181, 154, 169, 212, 186, 244, 205, 164, 192, 152, 168, 239, 206, 262, 184, 170, 149, 199, 170,
      231, 254, 193, 246, 222,
    ],
    [
      242, 212, 157, 177, 214, 183, 134, 173, 140, 115, 149, 193, 178, 216, 198, 114, 104, 158, 193,
      154, 216, 220, 135, 188,
    ],
    [
      156, 208, 222, 191, 149, 189, 235, 244, 188, 144, 178, 217, 196, 156, 114, 173, 227, 188, 168,
      215, 162, 244, 236, 186,
    ],
  ]
  func oldRim(_ p: V2) -> Float {
    let a = yaw(p)
    let t = (a / tau + 1) * 24
    let k = Int(floor(t))
    let f = t - Float(k)
    let s = Self.shelves[i]
    return s[k % 24] + (s[(k + 1) % 24] - s[k % 24]) * f + 3 * sin(a * 37) + 2 * cos(a * 55)
  }
  func elevation(_ p: V2) -> Float {
    let d = length(p)
    let base =
      clamp((d - 20) / 34, 0, 1)
      * (2.2 * sin(p.x * 0.068) * cos(p.y * 0.074) + 1.6 * sin(d * 0.106) + 0.033 * d)
    return highlandHeight(p,base + peaks.reduce(Float(0)) { $0 + $1.height(p) },d)
  }
  func region(_ p: V2) -> Int {
    let x = p.x + 13 * sin(p.y * 0.049) + 8 * cos(p.x * 0.064)
    let z = p.y + 16 * cos(p.x * 0.043) - 8 * sin(p.y * 0.085)
    switch self {
    case .kitsu:
      if z < -53 && x < 48 { return x < -119 ? 5 : 0 }
      if x > 57 && z < 10 { return 1 }
      if z > 73 && x > 15 || x > 60 { return 2 }
      if x < -45 && z < -6 { return 5 }
      if x < -24 && z > 14 { return 4 }
      return 3
    case .coral: return z < -76 ? (x > 0 ? 0 : 2) : x > 52 ? 4 : (z > 85 ? 5 : x < -40 ? 1 : 3)
    case .solar: return x < -62 ? (z > 25 ? 5 : 0) : z < -60 ? 1 : z > 79 ? 3 : x > 50 ? 4 : 2
    }
  }
  func place(_ p: V2) -> String {
    if let k = stations.firstIndex(where: { length(p - $0) < 36 }) { return sites[k] }
    let zone = region(p)
    if self == .kitsu { return World.regions[zone].name }
    return
      (self == .coral
      ? [
        tr("Reciful Regal", "Royal Reef"), tr("Pădurea de Alge", "Kelp Forest"),
        tr("Laguna Albastră", "Blue Lagoon"), tr("Coasta Iris", "Iris Coast"),
        tr("Golful Zorilor", "Dawn Bay"), tr("Grădina Perlei", "Pearl Garden"),
      ]
      : [
        tr("Stânci de Cupru", "Copper Cliffs"), tr("Canionul de Foc", "Fire Canyon"),
        tr("Câmpia Helion", "Helion Plain"), tr("Pustia de Sare", "Salt Flats"),
        tr("Valea Astrală", "Star Valley"), tr("Câmpia de Sticlă", "Glass Plain"),
      ])[zone]
  }
  var palette: [Int] {
    switch self {
    case .kitsu: return World.regions.map { $0.ground }
    case .coral: return [0x376998, 0x267871, 0x42a7ae, 0x78ba85, 0xdfb07c, 0x6371a6]
    case .solar: return [0xb65739, 0x773e48, 0xce8353, 0xebc48e, 0x984f56, 0x704265]
    }
  }
  var houses: [V2] {
    switch self {
    case .kitsu: return []
    case .coral:
      return [V2(-9, -10), V2(9, -10), V2(-14, 4), V2(14, 4), V2(0, -17), V2(11, 12), V2(-11, 12)]
    case .solar:
      return [V2(0, -16), V2(-11, -8), V2(11, -8), V2(-14, 7), V2(14, 7), V2(-6, 15), V2(6, 15)]
    }
  }
  func limit(_ p: V2) -> V2 {
    if self == .kitsu { return World.limit(p) }
    var q = inside(p, rim(p) - 1)
    if length(q) < 24 {
      for v in houses where length(q - v) < 3.3 { q = v + (q == v ? V2(0, 1) : unit(q - v)) * 3.3 }
    }
    return q
  }
}
struct Saga: Codable {
  var home = 0
  var beacons = Set<Int>(), begun = Set<Int>(), claimed = Set<Int>(), defeated = Set<Int>()
  var hunted = [0, 0, 0]
  var races = Set<Int>(), weapons = Set<Int>(), powers = Set<Int>()
}
extension Profile {
  var saga: Saga {
    get { expansion9 ?? Saga() }
    set { expansion9 = newValue }
  }
  var ascRace: Bool { saga.races.contains(race.i) }
  var ascArm: Bool { saga.weapons.contains(weapon.i) }
  func ascSpell(_ p: Power) -> Bool { saga.powers.contains(p.i) }
  func awakened(_ k: Int) -> Bool {
    k == 0 ? ascRace : k == 1 ? ascArm : k == 3 ? ascArmor : active.map(ascSpell) ?? false
  }
  var dimension: Domain { Domain(rawValue: saga.home) ?? .kitsu }
}
extension Arena {
  var land: Domain { profile.dimension }
  var surface: Bool { realm == nil && !challenge && !inCave }
  var atHome: Bool { land == .kitsu && surface }
  func boundary(_ v: V2) -> V2 {
    if inCave { return Jade.limit(v, flying: false) }
    return realm?.limit(v) ?? (challenge ? inside(v, 16.7) : land.limit(v))
  }
  func sail(_ d: Domain) {
    guard !challenge else { return }
    retry()
    if d != land {
      profile.saga.home = d.i
      monsters = []
      respawns = []
      spawn()
    }
    targetZone = nil
    gatePin = nil
    pin = nil
    course = nil
    save()
    say(d.city + "   •   J   " + tr("Misiuni", "Quests"))
  }
  func wildSpawn() {
    let d = land
    let types: [[Breed]] = [
      [.oni, .brute, .wolf], [.wisp, .wing, .spider], [.brute, .oni, .wolf],
    ]
    let nodes =
      d.camps + d.stations.prefix(3) + [V2(-32, -37), V2(44, -22), V2(-22, 40), V2(29, 32)]
    for (n, center) in nodes.enumerated() {
      if d == .kitsu && n >= 7 { continue }
      for j in 0..<(d == .kitsu ? 3 : 5) {
        addFoe(types[d.i][(n + j) % 3], center + dir(Float(j) * 2.4) * Float(7 + j))
      }
      if d != .kitsu && n < 4 { addFoe(([Breed.queen, .glacier, .drake, .titan])[n], center) }
    }
  }
  func contractID(_ k: Int) -> Int { land.i * 3 + k }
  var pilgrimages: Int { (0..<3).filter { profile.saga.beacons.contains(contractID($0)) }.count }
  var dawn: Bool { surface && profile.saga.claimed.contains(contractID(2)) }
  func summitTravel(_ i: Int) {
    guard mode == .map, dawn, (0...2).contains(i), profile.saga.beacons.contains(contractID(i))
    else { return }
    retry()
    let v = land.peaks[i].position
    pos = land.limit(v - unit(v) * 4.3)
    cam = yaw(-pos)
    facing = cam
    safe = 3
    course = nil
    gatePin = nil
    pin = nil
    targetZone = nil
    say(land.sites[i] + tr("   •   Scut 3 s", "   •   Shield 3 s"))
    sound(.reveal)
  }
  var huntQuota: Int { [6, 10, 14][land.i] }
  func done(_ k: Int) -> Bool {
    k == 0
      ? pilgrimages == 3
      : k == 1 ? profile.saga.hunted[land.i] >= huntQuota : profile.saga.defeated.contains(land.i)
  }
  var local: Int? { surface ? land.locals.firstIndex { length(pos - $0) < 2.95 } : nil }
  var station: Int? { surface ? land.stations.firstIndex { length(pos - $0) < 3.6 } : nil }
  var worldPrompt: String? {
    if let j = local { return land.people[j] + "   •   " + task(j) }
    if let j = station {
      if j == 3 {
        if monsters.contains(where: { $0.kind == land.enemy && $0.life > 0 }) { return nil }
        if land == .solar && done(2) { return tr("Revanșă cu Aurex", "Aurex rematch") }
        return tr("Invocă ", "Summon ") + land.enemy.name
      }
      return profile.saga.beacons.contains(contractID(j))
        ? tr("Focar activ", "Lit beacon") : tr("Aprinde focarul", "Light beacon")
    }
    return nil
  }
  func task(_ k: Int) -> String {
    [tr("Pe culmi", "Peaks"), tr("Vânătoare", "Hunt"), tr("Trezire", "Awakening")][k]
  }
  func guide(_ k: Int) -> V2 {
    if done(k) || !profile.saga.begun.contains(contractID(k)) { return land.locals[k] }
    if k == 0, let j = (0..<3).first(where: { !profile.saga.beacons.contains(contractID($0)) }) {
      return land.stations[j]
    }
    if k == 1 {
      return monsters.filter { !$0.kind.boss && $0.life > 0 }.min {
        length($0.pos - pos) < length($1.pos - pos)
      }?.pos ?? land.camps[0]
    }
    if !done(0) { return guide(0) }
    if !done(1) { return guide(1) }
    return land.throne
  }
  var coursePoint: V2? {
    guard let n = course, surface else { return nil }
    if n == 22 { return Jade.door }
    if let site = outpostCourse { return site.center }
    if n >= 15 { return trailTarget(n-15).0 }
    if n == 14 {
      if profile.training.hunt?.done != false {
        return land.locals.min { length($0 - pos) < length($1 - pos) }
      }
      return monsters.filter { $0.life > 0 && !$0.kind.boss }.min {
        length($0.pos - pos) < length($1.pos - pos)
      }?.pos ?? land.camps[0]
    }
    if n >= 11 { return land.locals[n - 11] }
    if n < 3 { return guide(n) }
    if n < 7 { return land.stations[n - 3] }
    return land.camps[n - 7]
  }
  var courseName: String {
    guard let n = course, let v = coursePoint else { return "" }
    if n == 22 { return Jade.title }
    if let site = outpostCourse { return site.title }
    if n >= 15 { return trailTarget(n-15).1 }
    if let j = land.locals.firstIndex(of: v) { return land.people[j] }
    if let j = land.stations.firstIndex(of: v) { return land.sites[j] }
    return n == 1 || n == 2 || n == 14 ? task(1) : tr("Tabără", "Camp")
  }
  func followCourse(_ n: Int) {
    course = n
    pin = nil
    targetZone = nil
    gatePin = nil
    change(.battle)
    sound(.choose)
  }
  func continentAction() {
    if let j = local {
      boardChoice = j
      change(.contracts)
      return
    }
    guard let j = station else { return }
    if j == 3 {
      guard done(0) && done(1) else {
        say(tr("J   •   Termină traseul și vânătoarea", "J   •   Finish the climb and hunt"))
        return
      }
      guard !monsters.contains(where: { $0.kind == land.enemy && $0.life > 0 }) else { return }
      course = nil
      stormClock = 1.6
      addFoe(land.enemy, land.throne + V2(0, -6))
      say(land.enemy.name)
      sound(.nova)
      return
    }
    if course == j + 3 {
      profile.saga.begun.insert(contractID(0))
      course = 0
    }
    if profile.saga.beacons.insert(contractID(j)).inserted {
      profile.money += 550
      spray(xyz(pos, 2), land.color, 50, 6)
      say(tr("Focar aprins", "Beacon lit") + "   \(pilgrimages)/3   •   +550")
      sound(.clear)
    }
    save()
  }
  func contractAction() {
    let k = boardChoice
    let id = contractID(k)
    if profile.saga.claimed.contains(id) {
      course = nil
      if k == 2 {
        boardChoice = land.i
        change(.awaken)
      } else {
        change(.battle)
      }
      return
    }
    if local != k {
      followCourse(k)
      return
    }
    profile.saga.begun.insert(id)
    if done(k) {
      profile.saga.claimed.insert(id)
      let reward = [2500, 4000, 8500][k]
      profile.money += reward
      if k == 2 { spray(xyz(pos, 2.3), land.color, 82, 9) }
      if k == 0 {
        let weapon = land.trophy
        if !profile.owned.contains(weapon) { profile.owned.append(weapon) }
        equip(weapon)
      }
      course = nil
      change(.battle)
      sound(.clear)
      let prize =
        k == 0
        ? land.trophy.name + "   •   +2500"
        : k == 2
          ? tr(
            "Lume trezită!   M   Salt   •   K apoi Tab",
            "Awakened world!   M   Warp   •   K then Tab") : "+4000"
      questReward(storyXP(k), prize)
    } else {
      followCourse(k)
    }
    save()
  }
  func frontierTick(_ dt: Float) {
    if let site = outpostCourse, length(site.center - pos) < 6 { course = nil }
    if let n = course, (7...10).contains(n), let p = coursePoint, length(p - pos) < 5 {
      course = nil
    }
    if land == .kitsu { questsTick(dt) }
    if let boss = monsters.first(where: { $0.kind == land.enemy && $0.life > 0 }),
      dragon.grab?.id != boss.id, length(pos - boss.pos) < 32
    {
      stormClock -= dt
      if stormClock <= 0 {
        let rage = boss.life < boss.maxLife * 0.5
        stormClock = rage ? 1.45 : 2.45
        let rays = 8 + land.i * 4
        for j in 0..<rays {
          let focus = yaw(pos - boss.pos)
          let arc = land == .coral ? Float(j - rays / 2) * 0.163 : Float(j) * tau / Float(rays)
          let a = (land == .coral ? focus : t) + arc
          bolts.append(
            Bolt(
              pos: xyz(boss.pos, 1), velocity: xyz(dir(a)) * (rage ? 14 : 10), target: -1,
              power: nil, source: boss.kind))
        }
        for j in -land.i...land.i {
          let across = dir(yaw(pos - boss.pos) + pi / 2)
          let along = dir(yaw(pos - boss.pos))
          let axis = land == .solar && abs(j) == 2 ? along : across
          let v = pos + axis * Float(j == 0 ? 0 : j > 0 ? 1 : -1) * 5.8
          fieldHazards.append(
            Danger(center: v, radius: land == .kitsu ? 4.1 : 3.4, delay: 1 + Float(abs(j)) * 0.12))
        }
      }
    }
    for j in fieldHazards.indices.reversed() {
      fieldHazards[j].delay -= dt
      let h = fieldHazards[j]
      if h.delay <= 0 {
        if length(pos - h.center) < h.radius { hurt(24 + Float(land.i) * 7, from: land.enemy) }
        spray(xyz(h.center, 0.5), land.color, 29, 8)
        fieldHazards.remove(at: j)
      }
    }
  }
}
