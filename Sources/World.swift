import Foundation
import simd

let numberKeys: [UInt16] = [18, 19, 20, 21, 23, 22, 26, 28, 25, 29]
enum Weapon: Int, Codable, CaseIterable {
  case staff, bow, sword, hammer, twin, axe, crossbow, spear, scythe, trident, fan, cleaver, brand,
    fists, reaver, anchor, petals, inferno, hourglass, chain, zenith, falcon, coral, sunfall
  var i: Int { rawValue }
  var name: String {
    [
      tr("Toiag", "Staff"), tr("Arc de jad", "Jade Bow"), "Katana", tr("Ciocan", "Hammer"),
      tr("Discuri", "Discs"), tr("Topor", "Axe"), tr("Arbaletă", "Crossbow"),
      tr("Sulița polară", "Polar Spear"),
      tr("Coasa Lunii", "Moon Scythe"), tr("Trident astral", "Astral Trident"),
      tr("Evantai roz", "Rose Fan"), tr("Lama eclipsei", "Eclipse Blade"),
      tr("Colț de jad", "Jade Fang"), tr("Pumnii de jar", "Ember Fists"),
      tr("Barda boreală", "Boreal Axe"), tr("Ancora Zării", "Dawn Anchor"),
      tr("Gemenele", "Twin Roses"), tr("Naginata de foc", "Flame Glaive"),
      tr("Clepsidra", "Hourglass"), tr("Lanțul Nopții", "Night Chain"),
      tr("Zero Absolut", "Absolute Zero"), tr("Șoimul", "Falcon"),
      tr("Sabia de coral", "Coral Saber"), tr("Apus", "Sundown"),
    ][i]
  }
  var info: String {
    [
      tr("Împunge inamicii din apropiere", "Thrust at nearby enemies"),
      tr("Trage cu 35% mai des, de la distanță", "Fire 35% faster from a distance"),
      tr("+60% daune de aproape și +3 viață", "+60% damage up close and +3 HP"),
      tr("Impact în zonă, atac mai lent", "Area damage with slower attacks"),
      tr("Lovește simultan două ținte", "Strike two targets at once"),
      tr(
        "Spintecă grupurile și lovește mai tare de aproape", "Cleave groups and hit harder up close"
      ),
      tr("Bolțul străpunge inamicii aliniați", "Bolts pierce enemies in a line"),
      tr("Îngheață țintele și le străpunge", "Freeze and pierce enemies"),
      tr("Fură viață și lovește toți inamicii apropiați", "Drain life and hit nearby enemies"),
      tr("Trei fulgere sar pe inamici din apropiere", "Lightning leaps to three nearby enemies"),
      tr("Petale tăioase și vindecare la fiecare atac", "Sharp petals and healing on each attack"),
      tr("Impact de lavă pe o rază de șapte metri", "Lava impact within seven meters"),
      tr(
        "Sabie grea. +65% daune directe sub 7 metri.",
        "Greatsword. +65% direct damage within 7 meters."),
      tr(
        "A treia lovitură dă daune duble și +6 viață.",
        "Every third hit deals double damage and heals 6 HP."),
      tr(
        "Îngheață și lovește dușmanii pe o rază de 7,5 m.",
        "Freezes and strikes enemies within 7.5 meters."),
      tr("Trage ținta spre tine", "Reel in your target"),
      tr("Două lame care fură viață", "Twin blades drain life"),
      tr("Explozie la fiecare impact", "Blast on every hit"),
      tr("Arc ce încetinește timpul", "Bow that slows time"),
      tr("Curentul sare între ținte", "Current jumps between enemies"),
      tr("Spadă care sparge gheața", "Greatsword shatters ice"),
      tr("Arc dublu cu ecou", "Twin echo bow"),
      tr("Vindecare și lovituri marine", "Healing tidal strikes"),
      tr("Tăiș solar cu impact în zonă", "Solar cleave with area damage"),
    ][i]
  }
  var cost: Int {
    [
      0, 200, 300, 450, 600, 400, 350, 0, 0, 0, 0, 0, 0, 0, 0, 2400, 3200, 4400, 5800, 7200, 9500,
      0, 0, 0,
    ][i]
  }
  var damage: Float {
    [
      1, 1, 1.25, 1.85, 1.15, 2.28, 1.58, 1.89, 2.05, 2.28, 1.79, 3.2, 2.15, 1.32, 3.45, 2.65, 1.95,
      3.15, 2.54, 2.87, 4.25, 2.82, 3.85, 4.89,
    ][i]
  }
  var delay: Float {
    [
      1, 0.74, 0.88, 1.39, 1, 1.26, 0.85, 0.87, 1.04, 0.98, 0.65, 1.32, 1.06, 0.61, 1.34, 1.18,
      0.69, 1.17, 0.84, 0.91, 1.29, 0.81, 1.05, 1.14,
    ][i]
  }
  var isSword: Bool {
    switch self {
    case .sword, .cleaver, .brand, .petals, .zenith, .coral, .sunfall: return true
    default: return false
    }
  }
  var range: Float { baseRange + (isSword ? 1 : 0) }
  private var baseRange: Float {
    switch self {
    case .bow: return 23
    case .crossbow: return 26
    case .hourglass: return 32
    case .falcon: return 31
    case .fists: return 2.1
    case .twin, .petals, .coral: return 2.8
    case .staff: return 3.6
    case .spear, .trident, .inferno: return 4.5
    case .chain: return 4.3
    default: return style == .smash ? 3.55 : 3.45
    }
  }
  var hue: Int {
    [
      0x71dfff, 0x55edaf, 0xff8268, 0xffc548, 0xd6a2ff, 0xff8c44, 0x70e9ba, 0x91deff, 0xe594ff,
      0x55deff, 0xff81c2, 0xff9350, 0x45ffc0, 0xff6735, 0x65cbff, 0x58fff3, 0xff649f, 0xff641c,
      0xffdb63, 0xb57aff, 0x89deff, 0xffd15f, 0x5fffe8, 0xff5637,
    ][i]
  }
}
enum Breed: Int, CaseIterable {
  case oni, wing, brute, wolf, spider, wisp, king, drake, glacier, queen, titan, shade, aster, ray,
    moth, giant, nadir, sphinx, specter, hydra, roc, kraken, emperor
  var sovereign: Bool { rawValue >= Breed.roc.rawValue }
  var guardian: Bool { !sovereign && rawValue > Breed.aster.rawValue && self != .nadir }
  var boss: Bool { rawValue >= 6 }
  var flies: Bool {
    self == .wing || self == .drake || self == .wisp || self == .shade || self == .ray
      || self == .moth || self == .specter || self == .roc
  }
  var ranged: Bool { flies || self == .queen || sovereign }
  var name: String {
    [
      "Oni", tr("Liliac", "Bat"), tr("Brută", "Brute"), tr("Lup", "Wolf"), tr("Păianjen", "Spider"),
      tr("Duh", "Spirit"), tr("Regele Oni", "Oni King"), tr("Ryu de Foc", "Flame Ryu"), "Ymir",
      tr("Regina Pânzei", "Web Queen"), tr("Colosul", "Colossus"), tr("Umbra Lunii", "Moon Shadow"),
      "Asterion", "Raijin", "Mirea", "Vulkar", "Nadir", "Khepra", "Noctis", "Skadi", "Orin",
      "Thalassa", "Aurex",
    ][rawValue]
  }
  var life: Float {
    [
      68, 56, 122, 78, 92, 74, 490, 710, 950, 1170, 1550, 1950, 45000, 4800, 9800, 16900, 900000,
      22500, 31000, 41000, 16500, 52000, 132000,
    ][
      rawValue]
  }
  var size: Float {
    [
      1, 0.83, 1.35, 1.03, 0.93, 0.96, 1.86, 1.65, 2.17, 2.03, 2.24, 1.82, 2.48, 2.22, 2.14, 2.65,
      2.27, 2.55, 2.33, 2.7, 2.6, 2.95, 3.21,
    ][
      rawValue]
  }
  var speed: Float {
    [
      2.65, 3, 2, 5, 3.85, 3, 2.9, 3.5, 2.4, 3.1, 2.7, 4.1, 4.8, 5, 5, 4, 6, 4.9, 5.6, 5.15, 4.3,
      5.1, 5.7,
    ][
      rawValue]
  }
  var hue: Int {
    [
      0x513179, 0x216674, 0x922935, 0x566587, 0x604264, 0x068897, 0x481736, 0xa82823, 0x4f94ca,
      0x852366, 0x9e5b26, 0x5730ac, 0x561967, 0x1483c6, 0xd54596, 0xa73b22, 0xbb8eff, 0xc69324,
      0x752ecb, 0x318fbe, 0xffac43, 0x52ffd8, 0xff5c37,
    ][rawValue]
  }
}
struct Region {
  var name: String, tint: Int, ground: Int, accent: Int, boss: Breed, mobs: [Breed]
}
struct Obstacle {
  var pos: V2, radius: Float, style: Int, scale: Float
}
struct World {
  static let spawn = V2(0, 6)
  static var regions: [Region] { Language.english ? enList : roList }
  private static let roList = entries(false)
  private static let enList = entries(true)
  private static func entries(_ english: Bool) -> [Region] {
    func tr(_ ro: String, _ en: String) -> String { english ? en : ro }
    return [
      Region(
        name: tr("Valea Arțarilor", "Maple Valley"), tint: 0xffa74c, ground: 0xa4b547,
        accent: 0xffc43c, boss: .king,
        mobs: [.oni, .brute, .wing]),
      Region(
        name: tr("Caldera Roșie", "Red Caldera"), tint: 0xff6249, ground: 0x674b54,
        accent: 0xff4d17, boss: .drake,
        mobs: [.wing, .wolf, .brute]),
      Region(
        name: tr("Culmea de Gheață", "Ice Ridge"), tint: 0x70e7ff, ground: 0xa6cbdc,
        accent: 0x6cdfff, boss: .glacier,
        mobs: [.wolf, .wisp, .brute]),
      Region(
        name: tr("Pădurea de Jad", "Jade Forest"), tint: 0x59edac, ground: 0x469c71,
        accent: 0x96ff6e, boss: .queen,
        mobs: [.spider, .wolf, .oni]),
      Region(
        name: tr("Dunele de Aur", "Golden Dunes"), tint: 0xffd762, ground: 0xe3ac60,
        accent: 0xffdd76, boss: .titan,
        mobs: [.brute, .spider, .wisp]),
      Region(
        name: tr("Abisul Violet", "Violet Abyss"), tint: 0xca91ff, ground: 0x674689,
        accent: 0xe17dff, boss: .shade,
        mobs: [.wisp, .spider, .wing]),
    ]
  }
  static func axis(_ i: Int) -> V2 { dir(Float(i) * tau / 6) }
  static func lateral(_ i: Int) -> V2 {
    let v = axis(i)
    return V2(-v.y, v.x)
  }
  static func index(_ p: V2) -> Int { (Int(round(yaw(p) * 6 / tau)) + 6) % 6 }
  static func gallery(_ i: Int) -> V2 {
    // Center the tunnel on the walking line from spawn to the boss.
    let side = lateral(i)
    let fraction: Float = (104 - 32) / (104 - dot(spawn, axis(i)))
    return side * (dot(spawn, side) * fraction)
  }
  static func boss(_ i: Int) -> V2 { axis(i) * 104 }
  static func chest(_ i: Int) -> V2 {
    let z = i % 6
    return axis(z) * (i < 6 ? 56 : 98) + lateral(z) * (i < 6 ? 18 : -37)
  }
  static func rim(_ p: V2) -> Float {
    Domain.kitsu.rim(p)
  }
  // A rolling shelf supports every region. The village rests on a flat central plateau.
  static func height(_ p: V2) -> Float {
    let d = length(p)
    return clamp((d - 20) / 34, 0, 1)
      * (2.2 * sin(p.x * 0.068) * cos(p.y * 0.074) + 1.6 * sin(d * 0.106) + 0.033 * d)
  }
  static let props: [Obstacle] = {
    var list = [
      Obstacle(pos: Smithy.forge+V2(0.65,0), radius: 2.58, style: -5, scale: 1),
      Obstacle(pos: V2(-5.95, -9.36), radius: 3.4, style: -1, scale: 1),
      Obstacle(pos: V2(5.95, -9.36), radius: 3.4, style: -2, scale: 1),
    ]
    for v in Vein.all { list.append(Obstacle(pos: v.pos, radius: 1.12+v.scale*0.71, style: -5, scale: 1)) }
    var rng = Random(125)
    for i in 0..<6 {
      let along = axis(i)
      let side = lateral(i)
      for sign: Float in [-1, 1] {
        for k in 0...4 {
          let p = gallery(i) + along * (24 + 4 * Float(k)) + side * 8.02 * sign
          let clearance = Quest.clearings.map { length($0 - p) }.min() ?? 5
          list.append(Obstacle(pos: p, radius: min(4.58, clearance - 0.2), style: -4, scale: 1))
        }
        list.append(
          Obstacle(pos: along * 13.6 + side * 6.9 * sign, radius: 0.82, style: 0, scale: 1.26))
      }
      // Collision around the large landmarks and gate pillars leaves the radial paths clear.
      let radius: Float = [4.6, 10.4, 3.9, 4.6, 3.9, 3.9][i]
      list.append(Obstacle(pos: along * 120, radius: radius, style: -3, scale: 1))
      for k in 0..<12 {
        let a = dir(Float(k) * tau / 12)
        if dot(a, along) > -0.91 {
          list.append(Obstacle(pos: boss(i) + a * 12.3, radius: 1.15, style: -3, scale: 1))
        }
      }
      for _ in 0..<84 {
        let p = dir(Float(i) * tau / 6 + rng.range(-0.51, 0.51)) * sqrt(rng.range(575, 16400))
        if (20...45).contains(length(p)) && abs(dot(p - gallery(i), side)) < 12.8 { continue }
        if Realm.all.contains(where: { length($0.door - p) < 4 })
          || Quest.clearings.contains(where: { length($0 - p) < 3.4 }) || length(p) > rim(p) - 2
          || abs(dot(p, side)) < 4.3 || abs(length(p) - 71) < 4
          || length(p - boss(i)) < 14 || length(p - chest(i)) < 5 || length(p - chest(i + 6)) < 5
        {
          continue
        }
        let size = rng.range(0.68, 1.64)
        let type = rng.next() < 0.22 ? 6 : i
        if abs(dot(p - spawn, normalize(V2((boss(i) - spawn).y, -(boss(i) - spawn).x)))) < 3.2
          || list.contains(where: { length($0.pos - p) < 3.8 })
        {
          continue
        }
        list.append(
          Obstacle(
            pos: p,
            radius: (type == 6 ? 1.36 : type == 1 || type == 5 || type == 4 ? 1.06 : 0.68) * size,
            style: type, scale: size))
      }
    }
    // Clear the original pair of gate trees and their collision at the new east stall.
    return list.filter { $0.style != 0 || length_squared($0.pos - Smithy.forge) > 36 }
  }()
  static func limit(_ p: V2) -> V2 {
    var q = inside(p, rim(p) - 1.1)
    for b in props {
      let gap = q - b.pos
      if length_squared(gap) < b.radius * b.radius {
        q = b.pos + (length(gap) < 0.0001 ? V2(1, 0) : unit(gap)) * b.radius
      }
    }
    // Landing behind a vein can put the player between its collider and
    // the tunnel wall. Resolve that overlap toward the clear rail bed.
    if length_squared(q) < 43*43 && length_squared(q)>22*22 {
      for v in Vein.all {
        let r:Float=1.12+v.scale*0.71
        if length_squared(q-v.pos)<r*r-0.001 {
          q=v.pos+lateral(v.zone)*(v.id.isMultiple(of:2) ? -r:r)
          break
        }
      }
    }
    return inside(q, rim(q) - 0.85)
  }
}
struct Special {
  var p: Power, center: V2, velocity: V2, life: Float = 4, delay: Float = 0
}
struct Respawn { var foe: Foe, time: Float }
struct Foe {
  var id: Int, kind: Breed, pos: V2, life: Float, maxLife: Float, home: V2
  var face: Float = pi, pace: Float = 0, push = V2.zero, focus = V2.zero
  var wind: Float = 0, wait: Float = 0, flash: Float = 0, ice: Float = 0, poison: Float = 0,
    poisonTick: Float = 0
  var size: Float { kind.size }
  var radius: Float { kind.boss ? (kind == .titan ? 5.4 : 4.2) : (kind == .brute ? 2.5 : 1.95) }
  var height: Float { (kind.flies ? 1.62 : 0.85) * size }
  var strike: Float { kind == .wolf ? 0.42 : kind.boss ? 1 : 0.75 }
}
