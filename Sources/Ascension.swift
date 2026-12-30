import Foundation
import simd

enum Race: Int, Codable, CaseIterable {
  case human, zombie, mutant, demon, angel, divine, wolfkin, golem, sylph, vampire, ronin, oracle,
    phoenix, drake, kitsune, seraph, leviathan, primordial
  var i: Int { rawValue }
  var name: String {
    [
      tr("Om", "Human"), tr("Zombi", "Zombie"), "Mutant", "Demon", tr("Înger", "Angel"),
      tr("Divin", "Divine"), tr("Vârcolac", "Werewolf"), "Golem", tr("Silf", "Sylph"),
      tr("Vampir", "Vampire"), "Ronin", tr("Oracol", "Oracle"), tr("Fenix", "Phoenix"),
      tr("Draconian", "Drake"), "Kitsune", tr("Serafim", "Seraph"), tr("Leviatan", "Leviathan"),
      tr("Primordial", "Primordial"),
    ][i]
  }
  var color: Int {
    [
      0xffcb72, 0x91ee87, 0x55e2ff, 0xff6959, 0xf3eaff, 0xffdf68, 0x91b1ff, 0xe0a474, 0x74ffdd,
      0xeb3575, 0xff8b4d, 0xb6a0ff, 0xffcb36, 0x73ec70, 0xfa91e2, 0xfffad1, 0x5cf3ff, 0xff7cdf,
    ][i]
  }
  var benefit: String {
    [
      tr("Eschivă cu 15% mai des", "Dodge 15% more often"),
      tr("Recuperezi 8 viață la o eliminare", "Heal 8 HP per kill"),
      tr("Viteză de mers +25% și atac +10%", "+25% movement speed and +10% attack"),
      tr("Atac +32% când ai sub 60% viață", "+32% attack below 60% HP"),
      tr("Daune primite reduse cu 22%", "Take 22% less damage"),
      tr("Atac +35% și daune primite reduse cu 25%", "+35% attack and take 25% less damage"),
      tr("Ataci cu 25% mai des", "Attack 25% faster"),
      tr("Primești cu 32% mai puține daune", "Take 32% less damage"),
      tr("Alergi cu 35% mai repede", "Run 35% faster"),
      tr("Recuperezi 2 viață la fiecare impact", "Heal 2 HP per direct hit"),
      tr("+32% daune cu orice armă", "+32% weapon damage"),
      tr("+32% daune cu puterea", "+32% power damage"),
      tr("Refaci 5 viață pe secundă sub 50% HP", "Heal 5 HP per second below 50% HP"),
      tr("+40% daune contra boșilor", "+40% damage against bosses"),
      tr("Eschivă rapidă și abilități de armă mai dese", "Quick dodge and faster weapon skills"),
      tr("+45% atac, +6 viață pe secundă", "+45% attack, heal 6 HP per second"),
      tr("+50% atac, −35% daune primite", "+50% attack, take 35% less damage"),
      tr(
        "+70% atac, −40% daune primite, +25% viteză de atac",
        "+70% attack, 40% less damage taken, faster hits"),
    ][i]
  }
}
struct Progress: Codable {
  var rolls = 0, race = Race.human, awakened = false
}
extension Profile {
  var progress: Progress {
    get { journey ?? Progress() }
    set { journey = newValue }
  }
  var race: Race { progress.race }
  var price: Int { 100 + max(0, progress.rolls - 9) * 50 }
  func needed(_ p: Power) -> Int { 3 + ranks[p.i] }
  func evolved(_ p: Power) -> Bool { p == .aether && progress.awakened }
  func title(_ p: Power) -> String { evolved(p) ? tr("Eter Ω", "Aether Ω") : p.name }
  func skillUnlocks(_ p: Power) -> ArraySlice<Int> {
    // Dragon has flight in addition to the five main keys. Only Aether Ω gains Time Stop.
    p.skillLevels.prefix(p == .wyrm ? 6 : evolved(p) ? 5 : 4)
  }
  var readyForTrial: Bool {
    active == .aether && ranks[Power.aether.i] >= 20 && !progress.awakened
  }
}
let skillKeys: [UInt16] = [6, 7, 8, 9, 17]
let skillLabels = ["Z", "X", "C", "V", "T", "F"]
let skillTimers: [Float] = [14, 8, 17, 26, 11]
extension Power {
  var skillLevels: [Int] {
    switch tier {
    case .mythic: return [1, 50, 100, 200, 300, 400]
    case .divine: return [1, 100, 150, 250, 350, 450]
    default: return [1, 20, 40, 80, 120]
    }
  }
  func skill(_ slot: Int, _ evolved: Bool) -> String {
    if self == .wyrm, let skill = DragonSkill(rawValue: slot) { return skill.name }
    if evolved {
      return [
        tr("Aripi de foc", "Fire Wings"), tr("Sabie astrală", "Starblade"),
        tr("Nemurire", "Immortality"), tr("Supernovă", "Supernova"), tr("Timp oprit", "Time Stop"),
      ][slot]
    }
    if slot == 0 { return special }
    if i >= 10 {
      return [
        [
          tr("Sângerare", "Bleed"), tr("Transfuzie", "Transfusion"), tr("Lună roșie", "Blood Moon"),
        ],
        [tr("Dună", "Dune"), tr("Miraj", "Mirage"), tr("Deșert", "Desert")],
        [tr("Refracție", "Refraction"), tr("Oglindă", "Mirror"), tr("Catedrală", "Cathedral")],
        [tr("Cometă", "Comet"), tr("Satelit", "Satellite"), tr("Colaps", "Collapse")],
        [tr("Pană", "Quill"), tr("Aripi negre", "Black Wings"), tr("Cortegiu", "Procession")],
        [tr("Colți", "Fangs"), tr("Solzi", "Scales"), tr("Cataclism", "Cataclysm")],
        [tr("Lance polare", "Polar Lances"), tr("Văl", "Veil"), tr("Zori", "Dawn")],
        [tr("Torent", "Torrent"), tr("Bazalt", "Basalt"), tr("Potop", "Deluge")],
        [tr("Secundă", "Second"), tr("Buclă", "Loop"), tr("Eternitate", "Eternity")],
      ][i - 10][slot - 1]
    }
    return [
      [tr("Tăiș de aer", "Air Cutter"), tr("Vânt scut", "Wind Shield"), tr("Uragan", "Hurricane")],
      [tr("Lance de foc", "Fire Lance"), tr("Fenix", "Phoenix"), tr("Erupție", "Eruption")],
      [
        tr("Suliță polară", "Polar Spear"), tr("Armură rece", "Ice Armor"),
        tr("Avalanșă", "Avalanche"),
      ],
      [tr("Arc electric", "Arc Flash"), "Volt", tr("Potop electric", "Thunderfall")],
      [tr("Fisură", "Rift"), tr("Absorbție", "Drain"), tr("Eclipsă", "Eclipse")],
      [tr("Rază solară", "Sunbeam"), tr("Răsărit", "Sunrise"), tr("Flacără albă", "White Flame")],
      [tr("Spin uriaș", "Giant Thorn"), tr("Sevă", "Sap"), tr("Junglă", "Jungle")],
      [tr("Torpilă", "Torpedo"), tr("Spumă", "Foam"), "Tsunami"],
      [tr("Catapultă", "Catapult"), "Bastion", tr("Ruptură", "Rupture")],
      [tr("Săgeți sacre", "Holy Arrows"), tr("Sanctuar", "Sanctuary"), tr("Judecată", "Judgment")],
    ][i][slot - 1]
  }
  func hint(_ slot: Int, _ evolved: Bool) -> String {
    if self == .wyrm, let skill = DragonSkill(rawValue: slot) { return skill.detail }
    if evolved {
      return [
        tr("Aripi de lumină lovesc țintele din jur.", "Wings of light strike nearby enemies."),
        tr("Străpunge grupul și declanșează opt lovituri.", "Pierce a group with eight strikes."),
        tr("Invulnerabilitate timp de 5 secunde.", "Become invulnerable for 5 seconds."),
        tr("Opt explozii cosmice care urmăresc inamicii.", "Eight cosmic blasts chase enemies."),
        tr(
          "Oprește inamicii și le șterge proiectilele.", "Stop enemies and erase their projectiles."
        ),
      ][slot]
    }
    if slot == 0 { return detail }
    if i >= 10 {
      let prefix = [
        "", tr("Trei salve în linie", "Three volleys in a line"),
        tr("Aură defensivă", "Protective aura"), tr("Bombardament în zonă", "Area bombardment"),
      ][slot]
      return prefix + " • " + text
    }
    let extra = [
      tr("împinge", "knock enemies back"), tr("arde", "burn enemies"),
      tr("îngheață", "freeze enemies"), tr("electrocutează", "shock enemies"),
      tr("atrage", "pull enemies in"), tr("vindecă", "heal you"), tr("otrăvește", "poison enemies"),
      tr("respinge", "push enemies back"),
      tr("amețește", "stun enemies"), tr("lovește din cer", "strike from above"),
    ][i]
    if slot == 1 {
      return [
        tr("O lamă lată străpunge linia inamică.", "A broad blade pierces enemy ranks."),
        tr("Lancea explodează și lasă foc pe sol.", "A lance explodes and sets the ground ablaze."),
        tr("Sulița îngheață grupul lovit.", "The spear freezes a group on impact."),
        tr("O descărcare sare între ținte.", "Lightning arcs between targets."),
        tr("Deschide o fisură care atrage inamicii.", "Open a rift that draws enemies in."),
        tr("O rază îți reface viața la impact.", "A beam restores health on impact."),
        tr("Un spin uriaș lasă otravă în țintă.", "A giant thorn poisons its target."),
        tr("Un proiectil împinge grupurile înapoi.", "A projectile knocks groups back."),
        tr("Un bolovan amețește inamicii.", "A boulder stuns enemies."),
        tr("Trei salve de săgeți din înalt.", "Three arrow volleys rain down."),
      ][i]
    }
    if slot == 2 {
      return [
        tr(
          "Scutul risipește proiectilele din apropiere.", "Dispel nearby projectiles with a shield."
        ), tr("Te vindecă și arde inamicii de aproape.", "Heal yourself and burn nearby enemies."),
        tr("Blochează daune și îngheață atacatorii.", "Block damage and freeze attackers."),
        tr("Dublează ritmul atacurilor de bază.", "Double your basic attack speed."),
        tr("Drenează viața inamicilor din jur.", "Drain the health of nearby enemies."),
        tr(
          "Recuperare rapidă a vieții timp de 5 secunde.", "Rapidly restore health for 5 seconds."),
        tr("Spini otrăvitori și regenerare.", "Poison thorns and regeneration."),
        tr(
          "Un scut respinge țintele și proiectilele.",
          "Repel enemies and projectiles with a shield."),
        tr("Reduce cu 80% daunele primite.", "Reduce incoming damage by 80%."),
        tr("Scut sacru și vindecare continuă.", "Holy shield and steady healing."),
      ][i]
    }
    return tr("O serie de atacuri care ", "Repeated attacks ") + extra
      + tr(" în zonă.", " in the area.")
  }
}
struct Cast {
  var p: Power, slot: Int, point: V2, origin: V2, life: Float, duration: Float
  var pulse: Float = 0, step = 0
}
struct Danger {
  var center: V2, radius: Float, delay: Float, ring: Bool = false
}
struct Trial {
  var attack: Float = 1.55, pattern = 0, phase = 1, hazards = [Danger]()
  var saved: [Foe]
  var nadir = false, stars = [V2](), broken: Float = 0, starTime: Float = 0
}
extension Arena {
  var race: Race { profile.race }
  var etherUp: Bool { power == .aether && profile.progress.awakened }
  var challenge: Bool { trial != nil }
  var guardPower: Power? { casts.first { $0.slot == 2 }?.p }
  var maxAbilities: Int {
    guard let p = power else { return 4 }
    return min(profile.skillUnlocks(p).count, skillKeys.count)
  }
  var dashTime: Float { race == .kitsune ? 0.91 : race == .human ? 1.4 : 1.65 }
  func useSkill(_ slot: Int) {
    guard playing, let p = power, slot < maxAbilities else { return }
    if isDragon, let skill = DragonSkill(rawValue: slot) {
      dragonAction(skill)
      return
    }
    let threshold = p.skillLevels[slot]
    guard profile.ranks[p.i] >= threshold else {
      say(
        tr(
          "\(skillLabels[slot])   Se deblochează la nivelul \(threshold)",
          "\(skillLabels[slot])   Unlocks at level \(threshold)"))
      return
    }
    if slot == 0 && !etherUp {
      ultimate(p)
      return
    }
    guard cooldowns[slot] <= 0 else { return }
    let nearest = monsters.filter { $0.life > 0 && length($0.pos - pos) < 24 }.min {
      length($0.pos - pos) < length($1.pos - pos)
    }
    let point = nearest?.pos ?? pos + dir(cam) * 7
    let duration: Float = [4, etherUp ? 1.8 : 1.1, 5, 4.6, 3.6][slot]
    let center = slot == 2 || slot == 4 || slot == 0 ? pos : point
    var cast = Cast(
      p: p, slot: slot, point: center, origin: pos, life: duration, duration: duration)
    if slot == 2 && etherUp { safe = max(safe, 5) }
    if slot == 4 { bolts.removeAll { $0.hostile } }
    pulse(&cast)
    casts.append(cast)
    cooldowns[slot] = skillTimers[slot]
    say(p.skill(slot, etherUp))
    sound(.nova)
  }
  func pulse(_ spell: inout Cast) {
    let k = spell.slot
    let p = spell.p
    let asc = profile.evolved(p)
    let center = spell.point
    let amount = profile.dmg(p)
    let radius: Float =
      k == 2
      ? 6 : k == 4 ? 19 : k == 3 ? 13 : k == 0 ? 12 : p == .thunder ? 11 : p == .void ? 7 : 5.6
    let interval: Float = k == 1 ? (asc ? 0.22 : 0.36) : k == 3 ? 0.58 : 0.5
    spell.pulse = interval
    spell.step += 1
    let src = xyz(spell.origin, 1.28)
    if k == 1 {
      let s = Float(spell.step - 1)
      let start = p == .aether ? xyz(center + V2(cos(s * 2) * 4, sin(s * 2) * 4), 10) : src
      links.append(Link(a: start, b: xyz(center, 0.8), color: p.shade, time: 0.31))
    }
    if k == 2 {
      if [.sun, .fire, .nature, .aether].contains(p) { heal(p == .sun ? 6 : 3) }
      if [.wind, .tide].contains(p) {
        bolts.removeAll { $0.hostile && length(xz($0.pos) - pos) < 9 }
      }
    }
    rings.append(Pulse(pos: center, radius: radius, color: p.shade))
    let ray = unit(center - spell.origin)
    for j in monsters.indices where monsters[j].life > 0 {
      let e = monsters[j]
      let diff = e.pos - center
      let from = e.pos - spell.origin
      let along = dot(from, ray)
      let inline =
        k == 1 && along >= 0 && along <= 24 && length(from - ray * along) < (p == .wind ? 4 : 2.4)
      guard inline || length(diff) < radius else { continue }
      var multiplier: Float = [1.8, 1.22, 0.34, 1.9, 0.65][k]
      if k == 1 && asc { multiplier = 1.65 }
      if k == 3 || p == .thunder || p == .aether {
        let tip = xyz(e.pos, e.height)
        links.append(
          Link(a: tip + V3(sin(t * 6) * 2, 8, cos(t * 6) * 2), b: tip, color: p.shade, time: 0.29))
      }
      switch p {
      case .wind, .tide: monsters[j].push = unit(from) * (k == 3 ? 16 : 8)
      case .fire:
        multiplier *= 1.22
        spray(xyz(e.pos, 0.6), 0xff6c1c, 9, 4)
      case .frost, .stone: monsters[j].ice = e.kind.boss ? 0.18 : p == .frost ? 1.6 : 0.87
      case .void:
        monsters[j].push = -unit(diff) * 15
        if k == 2 { heal(3) }
      case .sun: heal(2)
      case .nature: monsters[j].poison = 3.2
      case .blood, .dune, .prism, .gravity, .raven, .wyrm, .aurora, .magma, .chrono:
        multiplier *= exotic(p, j, center, k)
      case .aether: if k == 4 { monsters[j].ice = 0.75 }
      case .thunder: if spell.step % 2 == 0 { multiplier *= 1.46 }
      }
      hit(j, (amount * multiplier).rounded(), p)
    }
    spray(xyz(center, 0.38), p.shade, k == 3 ? 28 : 10, k == 3 ? 9 : 4)
  }
  func tickSkills(_ dt: Float) {
    for i in cooldowns.indices { cooldowns[i] = max(0, cooldowns[i] - dt) }
    for i in casts.indices {
      var spell = casts[i]
      spell.life -= dt
      spell.pulse -= dt
      if [0, 2, 4].contains(spell.slot) { spell.point = pos }
      if spell.pulse <= 0 && spell.life > 0 {
        if spell.slot == 3,
          let enemy = monsters.filter({ $0.life > 0 && length($0.pos - pos) < 25 }).min(by: {
            length($0.pos - spell.point) < length($1.pos - spell.point)
          })
        {
          spell.point = enemy.pos
        }
        if spell.slot != 1 || spell.step < (profile.evolved(spell.p) ? 8 : 3) { pulse(&spell) }
      }
      casts[i] = spell
    }
    casts.removeAll { $0.life <= 0 }
  }
}
extension Arena {
  func startTrial() {
    guard mode == .gate, inTown, profile.readyForTrial else { return }
    retry()
    trial = Trial(saved: monsters)
    monsters = []
    targetZone = nil
    pos = V2(0, 9)
    addFoe(.aster, V2(0, -5))
    cooldowns = Array(repeating: 0, count: 5)
    specialCD = 0
    nova = 0
    dashCD = 0
    sound(.clear)
    say(tr("Evită cercurile roșii!", "Avoid the red circles!"))
  }
  func endTrial() {
    guard let raid = trial else { return }
    monsters = raid.saved
    trial = nil
  }
  func victory() {
    guard challenge, profile.readyForTrial else { return }
    profile.progress.awakened = true
    profile.ranks[Power.aether.i] = 1
    profile.xp[Power.aether.i] = 0
    profile.money += 50
    profile.kills += 1
    huntKill()
    battleReward(.aster)
    cooldowns = Array(repeating: 0, count: 5)
    save()
    sound(.clear)
    change(.victory)
  }
  func trialTick(_ dt: Float) {
    guard var raid = trial,
      let j = monsters.firstIndex(where: { $0.kind == .aster && $0.life > 0 }), fighting
    else { return }
    var foe = monsters[j]
    let percent = foe.life / foe.maxLife
    let phase = percent > 0.67 ? 1 : percent > 0.33 ? 2 : 3
    if raid.phase != phase {
      raid.phase = phase
      raid.attack = 0.38
      say(
        phase == 2
          ? tr("Faza II   •   Umbre gemene", "Phase II   •   Twin shadows")
          : tr("Faza III   •   Eclipsă totală", "Phase III   •   Total eclipse"))
      sound(.nova)
    }
    foe.flash = max(0, foe.flash - dt)
    foe.push = .zero
    let v = pos - foe.pos
    let d = length(v)
    foe.face = turn(foe.face, yaw(v), dt * 7)
    if d > 8 { foe.pos += unit(v) * dt * (3 + Float(phase)) }
    if d < 4 { foe.pos -= unit(v) * dt * 4 }
    foe.pos = inside(foe.pos, 11)
    foe.pace += dt * 4
    monsters[j] = foe
    raid.attack -= dt
    if raid.attack <= 0 {
      let n = raid.pattern
      let count = 8 + 4 * phase
      let delay: Float = 1.22 - Float(phase) * 0.13
      raid.attack = 1.98 - 0.3 * Float(phase)
      if n % 3 == 0 || phase == 3 {
        raid.hazards.append(Danger(center: pos, radius: 3.4 + 0.44 * Float(phase), delay: delay))
        if phase > 1 {
          for i in 0..<(phase + 2) {
            let p = inside(pos + dir(Float(i) * tau / Float(phase + 2) + t) * 7.4, 16)
            raid.hazards.append(Danger(center: p, radius: 2.6, delay: delay + 0.26))
          }
        }
      }
      if n % 3 == 1 || (phase > 1 && n % 2 == 0) {
        for i in 0..<count {
          let v = dir(Float(i) * tau / Float(count) + yaw(pos - foe.pos))
          bolts.append(
            Bolt(
              pos: xyz(foe.pos, 1), velocity: xyz(v) * (6.4 + Float(phase)), target: -1, power: nil,
              life: 4, source: .aster))
        }
      }
      if n % 3 == 2 {
        raid.hazards.append(Danger(center: .zero, radius: 10, delay: delay + 0.38, ring: true))
        for i in -2...2 {
          let v = dir(yaw(pos - foe.pos) + Float(i) * 0.19)
          bolts.append(
            Bolt(
              pos: xyz(foe.pos, 1), velocity: xyz(v) * 12, target: -1, power: nil, source: .aster))
        }
      }
      raid.pattern += 1
    }
    for i in raid.hazards.indices.reversed() {
      raid.hazards[i].delay -= dt
      if raid.hazards[i].delay <= 0 {
        let hazard = raid.hazards.remove(at: i)
        let r = length(pos - hazard.center)
        let contact = hazard.ring ? abs(r - hazard.radius) < 2.65 : r < hazard.radius
        if contact { hurt(35, from: .aster) }
        rings.append(Pulse(pos: hazard.center, radius: hazard.radius, color: 0xff2244))
        spray(xyz(hazard.center, 0.5), 0xff3435, 32, 6)
      }
    }
    trial = raid
  }
}
