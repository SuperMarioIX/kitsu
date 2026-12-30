import Foundation
import simd

typealias V2 = SIMD2<Float>
typealias V3 = SIMD3<Float>
typealias V4 = SIMD4<Float>
typealias M4 = simd_float4x4
let pi = Float.pi
let tau = 2 * pi
let up = V3(0, 1, 0)
func clamp(_ x: Float, _ a: Float, _ b: Float) -> Float { min(b, max(a, x)) }
func xyz(_ p: V2, _ y: Float = 0) -> V3 { V3(p.x, y, p.y) }
func xz(_ p: V3) -> V2 { V2(p.x, p.z) }
func dir(_ a: Float) -> V2 { V2(sin(a), -cos(a)) }
func yaw(_ v: V2) -> Float { atan2(v.x, -v.y) }
func turn(_ from: Float, _ to: Float, _ k: Float) -> Float {
  from + atan2(sin(to - from), cos(to - from)) * min(1, k)
}
func unit(_ v: V2) -> V2 { v / max(0.00001, length(v)) }
func inside(_ v: V2, _ r: Float = 16.1) -> V2 { v * (r / max(r, length(v))) }
func rgb(_ n: Int) -> V3 { V3(Float((n >> 16) & 255), Float((n >> 8) & 255), Float(n & 255)) / 255 }
struct Random {
  var state: UInt64
  init(_ seed: UInt64) { state = seed }
  mutating func next() -> Float {
    state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
    return Float(state >> 40) / 16_777_216
  }
  mutating func range(_ a: Float, _ b: Float) -> Float { a + (b - a) * next() }
}
enum Power: Int, CaseIterable, Codable {
  case wind, fire, frost, thunder, void, sun, nature, tide, stone, aether, blood, dune, prism,
    gravity, raven, wyrm, aurora, magma, chrono
  var i: Int { rawValue }
  var name: String {
    [
      tr("Vânt", "Wind"), tr("Foc", "Fire"), tr("Gheață", "Ice"), tr("Fulger", "Lightning"),
      tr("Abis", "Void"), tr("Soare", "Sun"), tr("Natură", "Nature"), "Ocean",
      tr("Piatră", "Stone"), tr("Eter", "Aether"), tr("Sânge", "Blood"), tr("Nisip", "Sand"),
      tr("Prismă", "Prism"), tr("Gravitație", "Gravity"), tr("Corb", "Raven"),
      tr("Dragon", "Dragon"), tr("Auroră", "Aurora"), tr("Magmă", "Magma"), tr("Timp", "Time"),
    ][i]
  }
  var hasCombo: Bool { self != .wind && self != .fire }
  var rarity: String { tier.name }
  var special: String {
    [
      tr("Taifun", "Typhoon"), tr("Ciclon de foc", "Fire Cyclone"), tr("Viscol", "Blizzard"),
      tr("Furtună", "Tempest"), tr("Singularitate", "Singularity"), tr("Auroră", "Aurora"),
      tr("Rădăcini", "Roots"),
      tr("Maree", "Tidal Wave"), tr("Cutremur", "Earthquake"), tr("Constelație", "Constellation"),
      tr("Puls roșu", "Red Pulse"), tr("Sirocco", "Sirocco"), tr("Geodă", "Geode"),
      tr("Orbită", "Orbit"), tr("Stol", "Flock"), DragonSkill.toss.name,
      tr("Voal polar", "Polar Veil"), tr("Falie", "Fault"), tr("Paradox", "Paradox"),
    ][i]
  }
  var detail: String {
    [
      tr("Rafale care aruncă inamicii înapoi", "Gusts knock enemies back"),
      tr("Un vârtej aprins atrage și arde inamicii", "A burning vortex pulls enemies in"),
      tr("Îngheață zona din jurul țintei", "Freezes the area around your target"),
      tr("Fulgeră toate țintele din jur", "Strikes nearby targets with lightning"),
      tr("Atrage inamicii spre un nucleu", "Pulls enemies into a vortex"),
      tr("Te vindecă și arde țintele din jur", "Heals you and burns nearby targets"),
      tr("Imobilizează țintele cu spini otrăviți", "Pins enemies with poisonous thorns"),
      tr("Un val care trece prin grupuri", "A wave surges through groups"),
      tr("Armură și unde seismice în jurul tău", "Armor and seismic waves surround you"),
      tr("Stele căzătoare lovesc zona țintei", "Falling stars strike the target area"),
      tr("Un puls care îți redă viața", "A pulse that restores health"),
      tr("Furtuna împinge și orbește", "A storm pushes and blinds"),
      tr("Cioburile țintuiesc inamicii", "Shards pin enemies down"),
      tr("O planetă atrage și strivește", "A planet draws in and crushes foes"),
      tr("Corbii execută țintele slăbite", "Ravens execute weakened foes"),
      DragonSkill.toss.detail,
      tr("Vindecă și îngheață", "Heals and freezes"),
      tr("Spulberă inamicii slăbiți", "Shatters wounded foes"),
      tr("Oprește țintele în timp", "Suspends targets in time"),
    ][i]
  }
  var text: String {
    [
      tr("Lame rapide care împing ținta.", "Fast blades knock targets back."),
      tr("Meteori care explodează la impact.", "Meteors explode on impact."),
      tr("Sulițe care îngheață monștrii.", "Spears freeze monsters."),
      tr("Sare între trei monștri.", "Arcs between three monsters."),
      tr("Vârtej care atrage grupuri.", "A vortex draws enemies in."),
      tr("Recuperezi viață la impact.", "Restore health on impact."),
      tr("Spini care otrăvesc inamicii.", "Thorns poison enemies."),
      tr("Valuri care resping grupuri.", "Waves knock groups back."),
      tr("Bolovani care amețesc ținta.", "Boulders stun your target."),
      tr(
        "Raze astrale. La nivelul 20, apasă H în sat.", "Astral rays. At level 20, press H in town."
      ), tr("Furi viață la impact.", "Drain life on hit."),
      tr("Împingi și încetinești.", "Push and slow enemies."),
      tr("Fragmentele ricoșează.", "Crystal shards ricochet."),
      tr("Strângi inamicii într-un punct.", "Collapse enemies into a point."),
      tr("Daune duble sub 35% viață.", "Double hits below 35% HP."),
      tr(
        "Nv. \(DragonSkill.alpha.level)   •   T   Alfa    /    T × 2   Hibrid",
        "Lv. \(DragonSkill.alpha.level)   •   T   Alpha    /    T × 2   Hybrid"),
      tr("Refaci viață și îngheți ținte.", "Heal and freeze targets."),
      tr("Arzi mai tare sub 50% viață a țintei.", "Scorch foes below half health."),
      tr("Încetinești și câștigi timp la eschivă.", "Slow foes and refresh dodge faster."),
    ][i]
  }
  var shade: Int {
    [
      0x57f3bc, 0xff7750, 0x69dfff, 0xffd65b, 0xca93ff, 0xffb347, 0xa3f952, 0x5aafff, 0xeaac83,
      0xffde84, 0xff345d, 0xffc04f, 0x68ffe5, 0x9982ff, 0xd17dff, 0xff572b, 0x87ffdf, 0xff4524,
      0xe3adff,
    ][i]
  }
  var odds: Int { [13, 14, 8, 7, 5, 2, 7, 6, 8, 1, 7, 6, 5, 4, 3, 1, 1, 1, 1][i] }
  var rate: Float {
    [
      0.245, 0.51, 0.43, 0.46, 0.58, 0.34, 0.33, 0.44, 0.63, 0.32, 0.38, 0.44, 0.41, 0.53, 0.30,
      0.47, 0.36, 0.49, 0.32,
    ][i]
  }
  var strength: Float {
    [14, 31, 24, 31, 44, 37, 20, 32, 46, 52, 28, 34, 32, 47, 33, 68, 58, 79, 56][i]
  }
}
struct Profile: Codable {
  var hero10: HeroProgress? = HeroProgress()
  var solar91: SolarLedger?
  var expansion9: Saga?
  var voyages: SideLog?
  var outdoorLoot: Set<Int>?
  var weaponMode: Bool?
  var oreStock: [Int]?
  var mining121: MineLedger?
  var equipment: Wardrobe?
  var expansion: Journey?
  var chronicles: Chronicles? = Chronicles()
  static let cap = 500
  var droppedPowers: Set<Power>?
  var journey: Progress? = Progress()
  var money = 1000, kills = 0
  var ranks = [Int](repeating: 0, count: Power.allCases.count)
  var xp = [Int](repeating: 0, count: Power.allCases.count)
  var active: Power?
  var muted = false
  var owned = [Weapon.staff], weapon = Weapon.staff
  var crests = Set<Int>(), treasures = Set<Int>()
  var discovered: Int { ranks.filter { $0 > 0 }.count }
  var eligible: [Power] { Power.allCases.filter { $0 != .aether } + [.aether] }
  var totalWeight: Int { powerPool.total }
  func chance(_ p: Power) -> String { powerPool.chance(p) }
  // Compare each power to its own level-one attack, including Aether Ω after its reset.
  func masteryMultiplier(_ p: Power) -> Float {
    let level = min(Self.cap, max(1, ranks[p.i]))
    let rank = Float(min(20, level) - 1)
    let early: Float =
      evolved(p)
      ? 1 + 1.6 * rank / 12.75 : (1 + 0.15 * rank) * (1 + 0.115 * rank)
    return early * (1 + Float(max(0, level - 20)) * 0.01)
  }
  func dmg(_ p: Power) -> Float {
    let base = p.strength * (evolved(p) ? 12.75 : 1)
    return
      (base * masteryMultiplier(p) * (ascSpell(p) ? 1.72 : 1)
      * commonAttack * (race == .oracle ? 1.32 : 1))
      .rounded()
  }
  var commonAttack: Float {
    let mult: Float =
      race == .seraph
      ? 1.45
      : race == .leviathan
        ? 1.5 : race == .primordial ? 1.7 : race == .mutant ? 1.1 : race == .divine ? 1.35 : 1
    let trophies = journey5.defeated.intersection([3, 4, 5]).count
    return trainedAttack * (ascRace ? 1.25 : 1) * suitAttack * mult * (1 + 0.05 * Float(trophies))
  }
  var weaponDamage: Float {
    (weaponBase * (weapon.isSword ? 1.5 : 1)).rounded() * tigerBonus
  }
  // Arts and awakening attacks have their own multipliers. Only basic strikes get the sword bonus.
  var weaponTechniqueDamage: Float { weaponBase * tigerBonus }
  private var weaponBase: Float {
    let base =
      Float(24 + 9 * (min(10, level(weapon)) - 1)) * highLevelBonus(level(weapon), after: 10)
      * (ascArm ? 1.8 : 1)
    let specialization: Float = weapon.melee ? 1 + fraction(.melee) * 1.5 : 1
    return
      (base * specialization * weapon.damage * weaponBonus(weapon) * commonAttack
      * (race == .ronin ? 1.32 : 1))
      .rounded()
  }
  mutating func roll(_ ticket: Int? = nil) -> Power? {
    guard money >= price else { return nil }
    let p = powerPool.pick(ticket)
    money -= price
    progress.rolls += 1
    if ranks[p.i] == 0 { ranks[p.i] = 1 } else { _ = earn(p, 4) }
    active = p
    weaponMode = false
    if ranks[p.i] == Self.cap { xp[p.i] = 0 }
    return p
  }
  mutating func earn(_ p: Power, _ points: Int = 1) -> Bool {
    guard ranks[p.i] > 0, ranks[p.i] < Self.cap else { return false }
    xp[p.i] += points
    let cost = needed(p)
    if xp[p.i] >= cost {
      xp[p.i] -= cost
      ranks[p.i] += 1
      if ranks[p.i] == Self.cap { xp[p.i] = 0 }
      return true
    }
    return false
  }
  static var url: URL {
    FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
      .appendingPathComponent("Kitsu/ascension.json")
  }
  struct Legacy: Decodable { var money: Int, kills: Int, ranks: [Int], active: Power?, muted: Bool }
  static func load(_ url: URL) -> Profile {
    let old = url.deletingLastPathComponent().appendingPathComponent("arena.json")
    let world = url.deletingLastPathComponent().appendingPathComponent("world.json")
    let source = FileManager.default.fileExists(atPath: url.path) ? url : world
    var profile = Profile()
    if let data = try? Data(contentsOf: source),
      let p = try? JSONDecoder().decode(Self.self, from: data)
    {
      profile = p
    } else if !FileManager.default.fileExists(atPath: url.path),
      let data = try? Data(contentsOf: old),
      let p = try? JSONDecoder().decode(Legacy.self, from: data)
    {
      profile.money = p.money
      profile.kills = p.kills
      profile.ranks = p.ranks.map { min(20, $0) }
      profile.active = p.active
      profile.muted = p.muted
    }
    if profile.log.levels.count < Weapon.allCases.count {
      profile.log.levels += Array(
        repeating: 1, count: Weapon.allCases.count - profile.log.levels.count)
    }
    let count = Power.allCases.count
    profile.ranks = Array((profile.ranks + Array(repeating: 0, count: count)).prefix(count)).map {
      min(Self.cap, max(0, $0))
    }
    profile.xp = Array((profile.xp + Array(repeating: 0, count: count)).prefix(count)).map {
      min(Self.cap + 2, max(0, $0))
    }
    if profile.active.map({ profile.ranks[$0.i] == 0 }) ?? true {
      profile.active = Power.allCases.first { profile.ranks[$0.i] > 0 }
    }
    profile.prepareTraining()
    return profile
  }
  func save(_ url: URL) throws {
    try FileManager.default.createDirectory(
      at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try JSONEncoder().encode(self).write(to: url, options: .atomic)
  }
}
enum Mode {
  case battle, gacha, shop, map, pause, fallen, races, book, gate, victory, slots, settings,
    journal, talk, secret, market, realms, rename, armor, abyss, risk, merchant, worlds, camera,
    contracts, awaken, hero, workshop
}
struct Bolt {
  var pos: V3, velocity: V3, target: Int, power: Power?, life: Float = 3
  var weapon: Weapon? = nil, finisher = false
  // A missile can outlive the enemy that fired it.
  var source: Breed? = nil
  var hostile: Bool { weapon == nil && power == nil }
}
struct Spark {
  var pos: V3, velocity: V3, color: Int, size: Float, time: Float, gravity: Float
}
struct Pulse {
  var pos: V2, radius: Float, color: Int, time: Float = 0.42
}
struct Link { var a: V3, b: V3, color: Int, time: Float = 0.16 }
struct Message { var pos: V3, value: String, color: Int, time: Float = 0.94, foe: Int? = nil }
enum SoundFX: Int, CaseIterable {
  case shot, hit, coin, roll, reveal, hurt, dash, nova, choose, clear, lose, heave, chisel, fracture
}
final class Arena {
  var dragon = DragonState()
  var rewardInfo = "", rewardTime: Float = 0
  var confirmDrop: Power?
  var vaultSelection = 0, statRow = 0, stepSize = 1, replacing = false, heroMessage = ""
  var stamina: Float = 100, rest: Float = 0, tired: Float = 0
  var pendingStrike: Strike?
  var caveFoes: [Foe]?
  var caveSelection: Int?
  var voyage = Passage()
  var trailPage = false, trailSelection = 0
  var sprintTime: Float = 0
  var lastChest: (id: Int, time: Float)?
  var course: Int?, boardChoice = 0, cursorRow = 0, localMap = false
  var stormClock: Float = 1.6, fieldHazards = [Danger]()
  var shieldHP: Float = 0, shieldTime: Float = 0
  var awakeningTimers = [Float](repeating: 0, count: Arena.recoveryTimes.count)
  var trails = [WeaponTrail]()
  var combo = 0, comboWindow: Float = 0
  var weaponTimers: [Float] = [0, 0]
  var digging = MineState()
  var extraction: Extraction?
  var oreCooldown = [Float](repeating: 0, count: Vein.total)
  var forgeFlash: Float = 0
  var punches = 0, swing = 0
  var expedition: Expedition?, gatePin: Realm?
  var draft = "", marketMessage = "", boostInfo = ""
  var realmChoice = 0, marketChoice = 0
  var potionCD: Float = 0, ward: Float = 0, fury: Float = 0
  var languageChanged: (() -> Void)?
  var forgeIndex = 0, riskReturn = Mode.gacha
  var profile: Profile
  var url: URL?
  var files: GameFiles?, slot = 0, selection = 0, previews = [Profile?](), lockedSlots = Set<Int>()
  var menuReturn = Mode.battle, secretReturn = Mode.battle
  var input = "", codeResponse = ""
  var pin: V2?, dialogue: Int?, logSelection = 0, nextArch = 0
  var timer: Float = 0
  var saveFailed = false
  var play: ((SoundFX) -> Void)?
  var mode = Mode.battle
  var keys = Set<UInt16>(), mouse = false, attackTap = false
  var nearCombat: Float = 0, guardianView: Float = 0
  var age: Float = 0, t: Float = 0, facing: Float = 0, cam: Float = 0, manual: Float = 0
  var pos = World.spawn, playerVelocity = V2.zero, step: Float = 0, hp: Float = 100
  var aimID: Int?, shot: Float = 0, cast: Float = 0, safe: Float = 0, damage: Float = 0
  var motion = Traversal()
  var dash: Float = 0, dashCD: Float = 0, dashVector = V2.zero, nova: Float = 0
  var monsters = [Foe](), bolts = [Bolt](), bits = [Spark](), rings = [Pulse](), links = [Link](),
    messages = [Message]()
  var id = 0
  var reveal: Float = 0, result: Power?, preview: Power?, rollTime: Float = 0
  var rng = Random(3167)
  var power: Power? { profile.active }
  var fighting: Bool { mode == .battle }
  var playing: Bool { fighting }
  init(_ url: URL? = nil) {
    self.url = url
    profile = url.map(Profile.load) ?? Profile()
    hp = profile.healthLimit
    stamina = profile.staminaLimit
    reloadRocks()
    spawn()
  }
  func save() {
    guard let url else { return }
    do {
      try profile.save(url)
      saveFailed = false
    } catch { saveFailed = true }
  }
  func sound(_ fx: SoundFX) { if !profile.muted && opts.effects { play?(fx) } }
  var trial: Trial?
  var choice = Race.human
  var cooldowns = [Float](repeating: 0, count: 5), casts = [Cast]()
  var lastRollInfo = ""
  var inTown: Bool { !challenge && realm == nil && length(pos) <= 16.9 }
  var location: String {
    if inCave { return Jade.title }
    if surface, let name = outerLocation { return name }
    return realm?.title
      ?? (inTown ? land.city : land.place(pos))
  }
  var targetZone: Int?
  var waypoint: V2? { targetZone.map(World.boss) }
  var shopIndex = 0
  var special: Special?, specialCD: Float = 0
  var respawns = [Respawn]()
  var notice = "", noticeTime: Float = 0
  func say(_ s: String) {
    notice = s
    noticeTime = 2.45
  }
  func addFoe(_ kind: Breed, _ p: V2) {
    let location = boundary(p)
    let life =
      kind.life * profile.difficulty * (kind == .aster ? 1 : profile.healthFactor)
      * (surface && !kind.sovereign ? [Float(1), 2.3, 5][land.i] : 1)
      * (kind.boss ? 1 : 1 + Float(World.index(p)) * 0.21)
    id += 1
    monsters.append(
      Foe(
        id: id, kind: kind, pos: location, life: life, maxLife: life, home: location,
        face: yaw(-location), pace: Float(id), wait: 0.42))
  }
  func spawn() {
    if land != .kitsu {
      wildSpawn()
      return
    }
    for i in 0..<6 {
      let zone = World.regions[i]
      let v = World.axis(i)
      let u = World.lateral(i)
      addFoe(zone.boss, World.boss(i))
      for n in 0..<4 {
        let point = v * [Float(35), 61, 81, 104][n] + u * [Float(0), 12, -19, 25][n]
        for j in 0..<3 {
          addFoe(zone.mobs[(j + n) % 3], point + v * Float(j * 3) + u * Float((j - 1) * 4))
        }
      }
      addFoe(zone.mobs[1], World.chest(i + 6) + u * 3)
    }
    wildSpawn()
  }
  func retry() {
    stowPick()
    digging.display=0
    leaveCave()
    voyage = Passage()
    lastChest = nil
    sprintTime = 0
    resetDragon()
    motion = Traversal()
    rewardTime = 0
    pendingStrike = nil
    stamina = profile.staminaLimit
    rest = 0
    tired = 0
    fieldHazards = []
    stormClock = 1.6
    shieldHP = 0
    shieldTime = 0
    awakeningTimers = [Float](repeating: 0, count: Arena.recoveryTimes.count)
    extraction = nil
    punches = 0
    swing = 0
    exitRealm()
    resetRace()
    dialogue = nil
    endTrial()
    casts = []
    pos = World.spawn
    facing = 0
    cam = 0
    manual = 0
    hp = profile.healthLimit
    safe = 0
    damage = 0
    cast = 0
    dash = 0
    shot = 0
    trails = []
    combo = 0
    comboWindow = 0
    weaponTimers = [0, 0]
    playerVelocity = .zero
    nearCombat = 0
    guardianView = 0
    aimID = nil
    reveal = 0
    result = nil
    special = nil
    bolts = []
    bits = []
    rings = []
    links = []
    messages = []
    change(.battle)
    sound(.choose)
    say(land.city + tr("   •   Viață refăcută", "   •   Health restored"))
  }
  #if KITSU_TOUCH
  var stick = V2.zero
  #endif
  func clearInput() {
    #if KITSU_TOUCH
    stick = .zero
    #endif
    keys.removeAll()
    motion.buffered = 0
    mouse = false
    attackTap = false
  }
  func change(_ mode: Mode) {
    confirmDrop = nil
    dragon.tapWindow = 0
    if mode != .battle {
      extraction = nil
      digging.queued=0
      if digging.dirty {save();digging.dirty=false}
    }
    if mode != .shop { forgeFlash = 0 }
    if mode != .map { trailPage = false }
    self.mode = mode
    clearInput()
  }
  func gacha() {
    guard inTown else {
      say(tr("I   Întoarce-te în sat pentru Gacha", "I   Return to town for Gacha"))
      return
    }
    result = nil
    preview = power
    reveal = 0
    change(mode == .gacha ? .battle : .gacha)
    sound(.choose)
  }
  func roll(_ ticket: Int? = nil) {
    let old = profile.ranks
    guard mode == .gacha, inTown, reveal <= 0, profile.totalWeight > 0,
      let p = profile.roll(ticket)
    else { return }
    resetDragon()
    confirmDrop = nil
    lastRollInfo =
      old[p.i] == 0
      ? tr("Nouă", "New")
      : old[p.i] == Profile.cap
        ? tr("Nivel maxim", "Max level")
        : profile.ranks[p.i] > old[p.i] ? tr("Nivel crescut", "Level up") : "+4 XP"
    result = p
    preview = p
    reveal = 1
    rollTime = age
    save()
    sound(.roll)
  }
  func inspect(_ i: Int) {
    guard mode == .gacha, reveal <= 0, let p = Power(rawValue: i) else { return }
    confirmDrop = nil
    preview = p
    result = nil

    sound(.choose)
  }
  var selected: Weapon { Weapon.allCases[shopIndex] }
  var canBuy: Bool {
    profile.owned.contains(selected) || (selected.crafted && profile.hasOre(selected))
      || (!selected.secret && selected.ingredients.allSatisfy { profile.owned.contains($0) }
        && profile.money >= selected.cost
        && (power != nil || profile.money - selected.cost >= profile.price))
  }
  func purchase() {
    guard mode == .shop, inTown, canBuy else { return }
    if !profile.owned.contains(selected) {
      if selected.crafted {
        for ore in Ore.allCases { profile.stock[ore.i] -= selected.recipe[ore.i] }
        forgeFlash = 1.32
        sound(.reveal)
      }
      profile.money -= selected.cost
      profile.owned.append(selected)
      sound(.coin)
    }
    punches = 0
    cast = 0
    equip(selected)
    save()
    sound(.choose)
  }
  func requestRoll() {
    if inTown {
      gacha()
    } else {
      say(
        tr("I   Întoarce-te în sat pentru prima putere", "I   Return to town for your first power"))
    }
  }
  func key(_ k: UInt16, _ pressed: Bool = true) {
    if !pressed {
      keys.remove(k)
      return
    }
    if k == 17 && (mode == .settings || mode == .slots) {
      Language.english.toggle()
      noticeTime = 0
      languageChanged?()
      sound(.choose)
      return
    }
    if mode == .shop && forgeFlash > 0 && k != 53 && k != 11 && k != 34 { return }
    if workshopKey(k) {return}
    if caveKey(k) || outpostKey(k) || trailKey(k) { return }
    if progressionKey(k) || navigationKey(k) || legendKey(k) || mineKey(k) || riskKey(k)
      || regaliaKey(k)
      || expansionKey(k) || extraKey(k)
    {
      return
    }
    if k == 34 {
      retry()
      return
    }
    if k == 45 {
      profile.muted.toggle()
      save()
      return
    }
    if mode == .fallen || mode == .victory {
      if k == 36 { retry() }
      return
    }
    if k == 53 {
      if playing {
        change(.pause)
      } else {
        change(.battle)
        reveal = 0
      }
      return
    }
    if mode == .gate {
      if k == 36 { if profile.progress.awakened { change(.battle) } else { startTrial() } }
      if k == 4 { change(.battle) }
      return
    }
    if mode == .book {
      if k == 40 || k == 36 { change(.battle) }
      return
    }
    if mode == .races {
      if k == 15 || k == 36 {
        draw()
        return
      }
      if reveal <= 0, let n = numberKeys.firstIndex(of: k),
        let selected = Race(rawValue: raceOffset + n), n < 6
      {
        choice = selected
        sound(.choose)
      }
      return
    }
    if playing && k == 40 {
      change(.book)
      return
    }
    if playing && k == 15 {
      if inTown {
        choice = race
        reveal = 0
        change(.races)
      } else {
        say(tr("I   Întoarce-te în sat pentru rase", "I   Return to town to roll a race"))
      }
      return
    }
    if playing && k == 4 {
      if inTown {
        change(.gate)
      } else {
        say(tr("I   Portalul e în sat", "I   The portal is in town"))
      }
      return
    }
    if k == 46 && !challenge && (playing || mode == .map) {
      change(mode == .map ? .battle : .map)
      return
    }
    let n = numberKeys.firstIndex(of: k)
    if mode == .map {
      if let n, n < 6 {
        targetZone = n
        change(.battle)
        sound(.choose)
      }
      if k == 51 {
        targetZone = nil
        change(.battle)
      }
      return
    }
    if k == 5 && (playing || mode == .shop || mode == .gacha) {
      gacha()
      return
    }
    if k == 11 && (playing || mode == .gacha || mode == .shop) {
      if !inTown {
        say(tr("I   Întoarce-te în sat pentru arme", "I   Return to town for weapons"))
        return
      }
      shopIndex = profile.weapon.i
      reveal = 0
      change(mode == .shop ? .battle : .shop)
      sound(.choose)
      return
    }
    if mode == .gacha {
      if k == 14 { claimMagic() }
      if k == 15 { draw() }
      if k == 36 { gacha() }
      if let n { inspect(powerOffset + n) }
      return
    }
    if mode == .shop {
      if let n = weaponKeys.firstIndex(of: k), n + weaponOffset < Weapon.allCases.count {
        shopIndex = weaponOffset + n
        sound(.choose)
      }
      if k == 36 { purchase() }

      return
    }
    if mode == .pause && k == 36 {
      change(.battle)
      return
    }
    guard playing else { return }
    if k == jumpKey { startJump(); return }
    if k == 59 || k == 62 { startSlide(); return }
    keys.insert(k)
    if k == 56 || k == 60 { dodge() }
    if k == 3 { burst() }
    if let i = skillKeys.firstIndex(of: k) { useSkill(i) }
    if k == attackKey { attackTap = true }
  }
  func shoot(_ down: Bool) {
    if !down {
      mouse = false
      return
    }
    guard playing else { return }
    mouse = true
    attackTap = true
  }
  func walk() -> V2 {
    #if KITSU_TOUCH
    if stick != .zero { return dir(cam) * stick.y + dir(cam + pi / 2) * stick.x }
    #endif
    let x: Float =
      (keys.contains(2) || keys.contains(124) ? 1 : 0)
      - (keys.contains(0) || keys.contains(123) ? 1 : 0)
    let y: Float =
      (keys.contains(13) || keys.contains(126) ? 1 : 0)
      - (keys.contains(1) || keys.contains(125) ? 1 : 0)
    return unit(dir(cam) * y + dir(cam + pi / 2) * x)
  }
  func dodge() {
    guard !dragon.diving, dragon.rush <= 0, dashCD <= 0, spendStamina(20) else { return }
    motion.slide = 0
    motion.launch = 0
    extraction = nil
    pendingStrike = nil
    cast = 0
    let move = walk()
    dashVector = length(move) > 0 ? move : dir(facing)
    dashCD = dashTime
    dash = Traversal.dashDuration
    safe = max(safe, 0.36)
    sound(.dash)
  }
  func spray(_ at: V3, _ color: Int, _ count: Int, _ speed: Float = 4) {
    for _ in 0..<count {
      let vel = xyz(dir(rng.range(0, tau)) * rng.range(0.2, speed), rng.range(0.5, speed * 1.3))
      bits.append(
        Spark(
          pos: at, velocity: vel, color: color, size: rng.range(0.035, 0.13),
          time: rng.range(0.2, 0.65), gravity: 13))
    }
  }
  func hit(_ index: Int, _ amount: Float, _ p: Power?, groupDamage: Bool = false) {
    guard monsters[index].life > 0, mode != .victory, mode != .fallen else { return }
    if monsters[index].kind == .nadir && trial?.stars.isEmpty == false { return }
    let exposure: Float =
      (apex && (trial?.broken ?? 0) > 0 ? 3 : 1)
      * (race == .drake && monsters[index].kind.boss ? 1.4 : 1)
    let amount =
      (exposure * (race == .demon && hp < profile.healthLimit * 0.6 ? amount * 1.32 : amount)
      * (fury > 0 ? 1.6 : 1))
      .rounded()
    let priorHealth = monsters[index].life
    if monsters[index].kind == .nadir, let raid = trial {
      monsters[index].life = max(
        monsters[index].maxLife * (1 - Float(raid.phase) * 0.25), monsters[index].life - amount)
    } else {
      monsters[index].life -= amount
    }
    monsters[index].flash = 0.135
    let m = monsters[index]
    let reported = m.kind == .nadir ? priorHealth - m.life : amount
    let spot = xyz(m.pos, m.height + altitude(of: m))
    let label = spot + up * (m.size * 0.65)
    // Keep a running total over each target during a sustained fire shower.
    if let k = messages.lastIndex(where: { $0.foe == m.id && (groupDamage || $0.time > 0.71) }) {
      messages[k].value = String((Int(messages[k].value) ?? 0) + Int(reported))
      messages[k].pos = label
      messages[k].time = 0.94
    } else {
      messages.append(
        Message(
          pos: label, value: String(Int(reported)), color: p?.shade ?? profile.weapon.hue, foe: m.id
        ))
    }
    spray(spot, p?.shade ?? profile.weapon.hue, 8)
    if m.life <= 0 {
      advanceTiger(.defeat(m.kind))
      if m.kind == .nadir {
        claimThrone()
        return
      }
      if m.kind == .aster {
        victory()
        return
      }
      if race == .zombie { heal(8) }
      profile.money += 50
      profile.kills += 1
      huntKill()
      let before = sqrt(Float(profile.kills - 1) + 25) - 5
      let grow = profile.healthFactor / (1 + before * 0.114)
      for j in monsters.indices where monsters[j].life > 0 && monsters[j].kind != .aster {
        monsters[j].life *= grow
        monsters[j].maxLife *= grow
      }
      if realm == nil {
        if !m.kind.boss {
          let key = land.i
          let current = profile.saga.hunted[key]
          if current < huntQuota { profile.saga.hunted[key] = current + 1 }
        }
        trailKill(m)
        if land == .kitsu && !m.kind.sovereign { questKill(m) }
        if !m.kind.sovereign {
          respawns.append(Respawn(foe: m, time: m.kind.boss ? 90 : 26))
        }
      }
      battleReward(m.kind)
      if let land = realm, m.kind.guardian {
        defeatGuardian(land)
      } else if m.kind.sovereign {
        let first = profile.saga.defeated.insert(land.i).inserted
        profile.money += first ? 4950 : 1450
        fieldHazards = []
        course = profile.saga.claimed.contains(contractID(2)) ? nil : 2
        sound(.clear)
        if m.kind == .emperor && !first && profile.grantSolarCore() {
          say(
            tr(
              "+1500   •   Nucleu solar   •   K → Tab → 4",
              "+1500   •   Solar core   •   K → Tab → 4"))
          spray(spot, Self.solarTint, 64, 8)
        } else {
          say(m.kind.name + "   •   " + (first ? "+5000" : "+1500"))
        }
      } else if m.kind.boss && land == .kitsu {
        let z = World.index(m.home)
        profile.crests.insert(z)
        if targetZone == z { targetZone = nil }
        say(
          profile.crests.count == 6
            ? tr("Ai cucerit toate cele 6 ținuturi!", "You conquered all 6 regions!")
            : tr(
              "\(m.kind.name) învins   •   Sigilii \(profile.crests.count) / 6",
              "\(m.kind.name) defeated   •   Seals \(profile.crests.count) / 6"))
        sound(.clear)
      }
      save()
      spray(spot, 0xffcf55, 30, 5)
      messages.append(Message(pos: spot + V3(0, 1.5, 0), value: "+50", color: 0xffdf70, time: 1.3))
      sound(.coin)
    } else {
      if p == .frost { monsters[index].ice = max(monsters[index].ice, m.kind.boss ? 0.24 : 0.85) }
      if p == .wind { monsters[index].push += unit(m.pos - pos) * (3.6 / m.size) }
      sound(.hit)
    }
  }
  func weaponImpact(_ index: Int, finisher: Bool = false) {
    let p: Power? = nil
    if race == .vampire { heal(2) }
    let m = monsters[index]
    let close = (profile.weapon == .sword || profile.weapon == .axe) && length(m.pos - pos) < 6
    let d = (profile.weaponDamage * (close ? 1.6 : 1)).rounded() * (finisher ? 2 : 1)
    if close && profile.weapon == .sword { heal(3) }
    hit(index, d, p)
    if profile.weapon.hasArts { legendImpact(index, d) }
    if profile.weapon.crafted { smithImpact(index, p, d) }
    enchantImpact(index, p, d)
    if profile.weapon == .trident {
      let candidates = monsters.indices.filter {
        $0 != index && monsters[$0].life > 0 && length(monsters[$0].pos - m.pos) < 15
      }
      for j in candidates.prefix(3) {
        let at = xyz(monsters[j].pos, 1)
        links.append(Link(a: at + up * 8, b: at, color: profile.weapon.hue))
        hit(j, d * 0.81, p)
      }
    }
    if profile.weapon == .fan || profile.weapon == .cleaver {
      let fan = profile.weapon == .fan
      if fan { heal(4) }
      rings.append(Pulse(pos: m.pos, radius: fan ? 5 : 7, color: profile.weapon.hue))
      spray(xyz(m.pos, m.height), profile.weapon.hue, 16, 7)
      for j in monsters.indices where j != index && length(monsters[j].pos - m.pos) < (fan ? 5 : 7)
      {
        hit(j, d * (fan ? 0.6 : 0.86), p)
      }
    }
    if profile.weapon == .spear || profile.weapon == .crossbow {
      let ray = unit(m.pos - pos)
      if profile.weapon == .spear { monsters[index].ice = m.kind.boss ? 0.15 : 0.55 }
      links.append(
        Link(
          a: xyz(pos, 1.3), b: xyz(pos + ray * profile.weapon.range, 1), color: profile.weapon.hue))
      for j in monsters.indices where j != index && monsters[j].life > 0 {
        let to = monsters[j].pos - pos
        let t = dot(to, ray)
        if t > 0 && t < profile.weapon.range + 0.51 * monsters[j].size
          && length(to - ray * t) < 1.62
        {
          hit(j, (d * 0.85).rounded(), p)
        }
      }
    }
    if profile.weapon == .scythe {
      heal(4)
      rings.append(Pulse(pos: pos, radius: 6, color: 0xec73ff))
      for j in monsters.indices where j != index && length(monsters[j].pos - pos) < 6 {
        hit(j, (d * 0.72).rounded(), p)
      }
    }
    if profile.weapon == .hammer || profile.weapon == .axe {
      rings.append(Pulse(pos: m.pos, radius: 3.9, color: 0xffbd54))
      for j in monsters.indices where j != index && length(monsters[j].pos - m.pos) < 3.9 {
        hit(j, (d * 0.54).rounded(), p)
      }
    }
  }
  func impact(_ index: Int, _ p: Power, _ finisher: Bool = false) {
    let m = monsters[index]
    var d = powerDamage(p)
    if race == .vampire { heal(2) }
    if finisher {
      d *= 1.75
      rings.append(Pulse(pos: m.pos, radius: 5.4, color: p.shade))
      spray(xyz(m.pos, 1.5), p.shade, 28, 7)
      for j in monsters.indices where j != index && length(monsters[j].pos - m.pos) < 5.4 {
        hit(j, d * 0.48, p)
      }
    }
    if p.i >= 10 { d *= exotic(p, index, m.pos, -1) }
    hit(index, d, p)
    switch p {
    case .blood, .dune, .prism, .gravity, .raven, .wyrm, .aurora, .magma, .chrono: break
    case .aether:
      links.append(Link(a: xyz(m.pos, 8), b: xyz(m.pos, m.height), color: p.shade))
      if profile.progress.awakened {
        for j in monsters.indices where j != index && length(monsters[j].pos - m.pos) < 6 {
          hit(j, (d * 0.61).rounded(), p)
        }
      }
    case .wind, .frost: break
    case .nature: monsters[index].poison = 2.4
    case .stone: monsters[index].ice = max(monsters[index].ice, m.kind.boss ? 0.17 : 0.43)
    case .tide:
      rings.append(Pulse(pos: m.pos, radius: 4, color: p.shade))
      for j in monsters.indices where length(monsters[j].pos - m.pos) < 4 {
        monsters[j].push = unit(monsters[j].pos - pos) * 10
        if j != index { hit(j, (d * 0.64).rounded(), p) }
      }
    case .sun: heal(4)
    case .thunder:
      var prev = m
      var used: Set<Int> = [index]
      for _ in 0..<2 {
        guard
          let j = monsters.indices.filter({
            !used.contains($0) && monsters[$0].life > 0 && length(monsters[$0].pos - prev.pos) < 7
          }).min(by: { length(monsters[$0].pos - prev.pos) < length(monsters[$1].pos - prev.pos) })
        else { break }
        let next = monsters[j]
        links.append(
          Link(a: xyz(prev.pos, prev.height), b: xyz(next.pos, next.height), color: p.shade))
        used.insert(j)
        prev = next
        hit(j, (d * 0.8).rounded(), p)
      }
    case .fire, .void:
      let r: Float = p == .fire ? 3.2 : 5
      rings.append(Pulse(pos: m.pos, radius: r, color: p.shade))
      for j in monsters.indices where j != index && length(monsters[j].pos - m.pos) < r {
        if p == .void { monsters[j].push = unit(m.pos - monsters[j].pos) * 12 }
        hit(j, (d * 0.77).rounded(), p)
      }
    }
  }
  func burst() {
    if isDragon {
      dragonAction(.flight)
      return
    }
    guard let p = power, nova <= 0 else { return }
    nova = 7
    safe = max(safe, 0.4)
    rings.append(Pulse(pos: pos, radius: 7, color: p.shade))
    sound(.nova)
    for j in monsters.indices where length(monsters[j].pos - pos) < 7 {
      monsters[j].push = unit(monsters[j].pos - pos) * 13
      hit(j, (profile.dmg(p) * 2.3).rounded(), p)
    }
    spray(xyz(pos, 1), p.shade, 60, 9)
  }
  func hurt(_ amount: Float, from source: Breed? = nil) {
    guard fighting, !inTown, safe <= 0, hp > 0 else { return }
    let armor: Float =
      guardPower == .stone
      ? 0.2
      : guardPower == .frost
        ? 0.36 : guardPower == .aether ? 0.43 : (guardPower?.i ?? 0) >= 10 ? 0.5 : 1
    let incoming =
      profile.enemyDamage(amount, boss: source?.boss == true, trial: challenge)
      * (1 - dragonReduction) * armor * (ward > 0 ? 0.45 : 1) * (special?.p == .stone ? 0.24 : 1)
    let absorbed = min(incoming, shieldHP)
    if absorbed > 0 {
      shieldHP -= absorbed
      if shieldHP <= 0 { shieldTime = 0 }
      rings.append(Pulse(pos: pos, radius: 1.62, color: Self.solarTint))
    }
    hp = max(0, hp - (incoming - absorbed))
    safe = 0.68
    damage = absorbed >= incoming ? 0 : 0.45
    sound(.hurt)
    spray(xyz(pos, 1), 0xff5343, 14)
    if hp == 0 {
      change(.fallen)
      sound(.lose)
    }
  }
  func projectiles(_ dt: Float) {
    var moving = [Bolt]()
    for var b in bolts {
      b.life -= dt
      if b.life <= 0 { continue }
      if !b.hostile {
        guard let j = monsters.firstIndex(where: { $0.id == b.target && $0.life > 0 }) else {
          continue
        }
        let m = monsters[j]
        let to = xyz(m.pos, m.height + altitude(of: m)) - b.pos
        let speed: Float = b.power == .thunder || b.weapon != nil ? 52 : 25
        if length(to) < speed * dt + 0.44 * m.size {
          if let p = b.power {
            impact(j, p, b.finisher)
          } else if b.weapon == profile.weapon {
            weaponImpact(j)
          }
          continue
        }
        b.velocity = normalize(to) * speed
      } else {
        let height = b.pos.y - bodyLift
        let hitHeight: Float = 1.95 - motion.crouch * (transformed ? 0 : 0.94)
        if length(xz(b.pos) - pos) < 0.8 && height > 0 && height < hitHeight {
          hurt(apex ? 32 + Float(trial?.phase ?? 1) * 4 : challenge ? 21 : 12, from: b.source)
          continue
        }
        if !challenge && realm == nil && length(xz(b.pos)) < 17 { continue }
      }
      b.pos += b.velocity * dt
      moving.append(b)
    }
    bolts = moving
  }
  func tick(_ dt: Float) {
    age += dt
    forgeFlash = max(0, forgeFlash - dt)
    noticeTime -= dt
    if mode == .gacha || mode == .races {
      if reveal > 0 {
        reveal = max(0, reveal - dt)
        if reveal == 0 { sound(.reveal) }
      }
      return
    }
    guard playing else { return }
    t += dt
    rewardTime = max(0, rewardTime - dt)
    groundMotion(dt)
    dragonMove(dt)
    recoverStamina(dt)
    ward = max(0, ward - dt)
    fury = max(0, fury - dt)
    potionCD = max(0, potionCD - dt)
    heal(dt * (profile.recovery + (profile.relic == 1 ? 2 : 0)))
    let spin: Float = (keys.contains(14) ? 1 : 0) - (keys.contains(12) ? 1 : 0)
    if spin != 0 {
      cam += spin * dt * 2.7 * Float(opts.lens.turnSpeed) / 100
      manual = 1
    }
    manual -= dt
    let p = power ?? .wind
    shot -= dt
    for i in trails.indices { trails[i].age += dt }
    trails.removeAll { $0.age >= 0.78 }
    if race == .seraph { heal(dt * 6) }
    if race == .phoenix && hp < profile.healthLimit * 0.5 {
      hp = min(profile.healthLimit * 0.5, hp + 5 * dt)
    }
    comboWindow -= dt
    if comboWindow <= 0 { combo = 0 }
    shieldTick(dt)
    for i in awakeningTimers.indices { awakeningTimers[i] = max(0, awakeningTimers[i] - dt) }
    for i in weaponTimers.indices { weaponTimers[i] = max(0, weaponTimers[i] - dt) }
    cast = max(0, cast - dt)
    damage = max(0, damage - dt)
    safe -= dt
    dashCD = max(0, dashCD - dt)
    nova = max(0, nova - dt)
    miningTick(dt)
    let attacking = !holdingPick && !dragon.diving && extraction == nil && (attackTap || mouse || keys.contains(attackKey))
    if attacking { motion.slide = 0 }
    attackTap = false
    let move = walk()
    let previous = pos
    travel(dt, move)
    let next = pos + playerVelocity * dt
    if !dragon.diving {
      if surface { pos = coastalMove(next) }
      else { pos = dragon.airborne ? flyLimit(next) : (challenge ? inside(next, 16.7) : boundary(next)) }
    }
    seaTick(dt)
    if surface { trailTick(dt) }
    if realm != nil {
      realmTick(dt)
      if !playing { return }
    } else if surface {
      worldTick(dt)
      frontierTick(dt)
    }
    tickDragon(dt, previous: previous)
    if !playing { return }
    magic(dt)
    tickSkills(dt)
    if !playing { return }
    resolveStrike(dt)
    if !playing { return }
    step += dt * length(playerVelocity) * 2.0
    let target = combatTarget(attackRange, melee: closeCombat)
    if profile.autoAim && (dragon.beam > 0 || dragon.barrage > 0) {
      aimID = combatTarget(dragon.beam > 0 ? 44 : 33)?.id
    } else {
      aimID = target?.id
    }
    let proximity = target.map { clamp((7 - length($0.pos - pos)) / 5, 0, 1) } ?? 0
    nearCombat += (proximity - nearCombat) * (1 - exp(-3.9 * dt))
    // Ease the camera out approaching a world boss, with no jump at the aggro edge.
    let distance =
      surface
      ? monsters.first { $0.kind.sovereign && $0.life > 0 }.map { length($0.pos - pos) } : nil
    let wide = easeStroke(((distance ?? 48) - 30) / 16)
    guardianView += ((1 - wide) - guardianView) * (1 - exp(-5.2 * dt))
    if profile.autoAim && (attacking || pendingStrike != nil), let target {
      facing = yaw(target.pos - pos)
    } else if locked && extraction == nil && !(profile.autoAim && cast > 0) {
      facing = cam
    }
    if transformed && attacking {
      dragonStrike()
    } else if closeCombat && attacking {
      startSwing(target)
    } else if let m = target, attacking {
      let toward = yaw(m.pos - pos)
      if !locked { facing = turn(facing, toward, dt * 21) }
      if !locked && dragon.beam <= 0 && dragon.barrage == 0 && opts.follow && manual <= 0
        && dot(dir(cam), dir(toward)) < 0.86
      {
        cam = turn(cam, toward, dt * 3.1)
      }
      if shot <= 0 {
        let chained = !useWeapon && p.hasCombo
        if chained {
          combo = (combo + 1) % 3
          comboWindow = 1.75
        }
        let start =
          pos + dir(facing + pi / 2) * (useWeapon ? 0.64 : 0.73) + dir(facing)
          * (useWeapon ? 0.69 : 0.35)
        bolts.append(
          Bolt(
            pos: xyz(start, bodyLift + (useWeapon ? 1.21 : 1.84)),
            velocity: xyz(dir(toward)) * 25, target: m.id,
            power: useWeapon ? nil : p, weapon: useWeapon ? profile.weapon : nil,
            finisher: chained && combo == 0))
        shot =
          attackInterval
          * (guardPower == .thunder ? 0.5 : 1)
        swing = (swing + 1) % 2
        cast = strikeDuration
        sound(.shot)
      }
    } else if attacking && cast <= 0 {
      swing = (swing + 1) % 2
      cast = strikeDuration
    } else if pendingStrike == nil && !locked && length(move) > 0 {
      facing = turn(facing, yaw(move), dt * 14)
    }
    if let slam = dragon.slam, !slam.impacted {
      facing = slam.heading
    } else if dragon.beam > 0 || dragon.rush > 0 || dragon.barrage > 0 {
      facing = dragonAim
    } else if motion.slide > 0 {
      facing = yaw(motion.heading)
    } else if (flight || (transformed && length(move) > 0)) && !(profile.autoAim && cast > 0) {
      facing = cam
    }
    projectiles(dt)
    monsters.removeAll { $0.life <= 0 }
    if apex { nadirTick(dt) } else if challenge { trialTick(dt) } else { monstersTick(dt) }
    for i in bits.indices {
      bits[i].time -= dt
      bits[i].pos += bits[i].velocity * dt
      bits[i].velocity.y -= bits[i].gravity * dt
    }
    bits.removeAll { $0.time <= 0 || $0.pos.y < 0 }
    for i in messages.indices {
      messages[i].time -= dt
      messages[i].pos.y += dt * 1.6
    }
    messages.removeAll { $0.time <= 0 }
    for i in rings.indices { rings[i].time -= dt }
    rings.removeAll { $0.time <= 0 }
    for i in links.indices { links[i].time -= dt }
    links.removeAll { $0.time <= 0 }
  }
}
