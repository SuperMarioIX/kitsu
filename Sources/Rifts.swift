import Foundation
import simd

let weaponKeys = numberKeys + [UInt16(27), 24, 12, 13, 14]
let weaponLabels = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "–", "=", "Q", "W", "E"]
var elixirs: [String] { [tr("Vindecare", "Healing"), tr("Furie", "Fury"), "Aegis"] }
let tinctures = [0xfc6777, 0xffbe4d, 0x72defe]
let prices = [90, 160, 190]
var runes: [String] { [tr("Jar", "Ember"), tr("Vampir", "Vampire"), tr("Fulger", "Lightning")] }
let runeColors = [0xff7951, 0xff68b1, 0x7feaff]
enum Difficulty: String, Codable, CaseIterable {
  case baby, normal, hard, hardcore, doomsday

  var multiplier: Float {
    switch self {
    case .baby: return 0.5
    case .normal: return 1
    case .hard: return 4
    case .hardcore: return 8
    case .doomsday: return 20
    }
  }
  var label: String {
    let name: String
    switch self {
    case .baby: name = tr("Mod bebe", "Baby Mode")
    case .normal: name = "Normal"
    case .hard: name = tr("Greu", "Hard")
    case .hardcore: name = "Hardcore"
    case .doomsday: name = tr("Apocalipsa infernului", "Hell's Doomsday")
    }
    return name + "  " + String(format: "%g×", multiplier)
  }
  func next(backwards: Bool) -> Difficulty {
    let modes = Self.allCases
    let i = modes.firstIndex(of: self)!
    return modes[(i + (backwards ? modes.count - 1 : 1)) % modes.count]
  }
}

struct Journey: Codable {
  var name = "Kitsu", lock = false
  var hard = false  // Pre-11.3 saves store only this switch.
  var difficulty: Difficulty?
  var opened = Set<Int>(), defeated = Set<Int>()
  var relic: Int?
  var potions = [0, 0, 0]
  var runes = [Int: Int]()
}
extension Profile {
  var journey5: Journey {
    get { expansion ?? Journey() }
    set { expansion = newValue }
  }
  var difficultyMode: Difficulty {
    get { journey5.difficulty ?? (journey5.hard ? .hard : .normal) }
    set {
      journey5.difficulty = newValue
      journey5.hard = newValue.multiplier >= Difficulty.hard.multiplier
    }
  }
  var difficulty: Float { difficultyMode.multiplier }
  var autoAim: Bool { difficultyMode == .baby }
  var rune: Int? { journey5.runes[weapon.i] }
  var relic: Int? { journey5.relic }
  var hero: String { journey5.name }
  mutating func boostEquipped() -> String {
    let w = weapon
    let old = level(w)
    let next = min(Self.cap, old + 5)
    log.levels[w.i] = next
    let wResult = w.name + (old == Self.cap ? " MAX" : " +\(next-old)")
    guard let p = active else { return wResult + tr("   •   Fără putere", "   •   No power") }
    let rank = ranks[p.i]
    ranks[p.i] = min(Self.cap, rank + 5)
    if ranks[p.i] == Self.cap { xp[p.i] = 0 }
    return wResult + "   •   " + title(p) + (rank == Self.cap ? " MAX" : " +\(ranks[p.i]-rank)")
  }
}
struct Realm {
  let i: Int
  static let all = (0..<6).map { Realm(i: $0) }
  var title: String {
    [
      tr("Atolul Furtunii", "Storm Atoll"), tr("Livada de Vis", "Dream Orchard"),
      tr("Forja Eclipsei", "Eclipse Forge"), tr("Sori de Chihlimbar", "Amber Suns"),
      tr("Turnurile Nopții", "Night Spires"), tr("Coroana Polară", "Polar Crown"),
    ][i]
  }
  var hue: Int { [0x55deff, 0xff81c2, 0xff9350, 0xffc449, 0xc789ff, 0x78fff3][i] }
  var zone: Int { [2, 3, 5, 4, 0, 1][i] }
  var door: V2 {
    World.axis(zone) * [Float(82), 87, 76, 80, 80, 80][i] + World.lateral(zone)
      * [Float(30), -32, 28, 26, 26, 26][i]
  }
  var clue: String {
    [
      tr("La est de podul de gheață", "East of the ice bridge"),
      tr("Printre ciupercile de jad", "Among the jade mushrooms"),
      tr("La marginea stâncilor mov", "At the violet cliffs"),
      tr("Pe culmea dunelor", "Across the dune ridge"),
      tr("În spatele arțarilor", "Beyond the maples"),
      tr("Printre rocile vulcanice", "Between volcanic rocks"),
    ][i]
  }
  var prize: Weapon { [.trident, .fan, .cleaver, .hourglass, .chain, .zenith][i] }
  var boss: Breed { [.ray, .moth, .giant, .sphinx, .specter, .hydra][i] }
  var relic: String {
    [
      tr("Inima furtunii", "Storm Heart"), tr("Lotus etern", "Eternal Lotus"),
      tr("Soare negru", "Black Sun"), "+5% ATK", "+5% ATK", "+5% ATK",
    ][i]
  }
  var effect: String {
    [
      tr("Ataci cu 25% mai des", "Attack 25% more often"),
      tr("Refaci 2 viață pe secundă", "Recover 2 HP per second"),
      tr("Daune primite reduse cu 30%", "Take 30% less damage"), "+5% ATK", "+5% ATK", "+5% ATK",
    ][i]
  }
  var cache: V2 {
    [V2(31, 15), V2(-31, -13), V2(24, -27), V2(-26, -19), V2(30, 13), V2(-29, 16)][i]
  }
  var secret: String {
    [
      tr("Sub cele trei ace de cristal", "Beneath the three crystal spires"),
      tr("În spatele cireșului alb", "Behind the white cherry tree"),
      tr("Lângă coarnele de obsidian", "Beside the obsidian horns"),
      tr("Caută nisipul de aur", "Look for golden sand"),
      tr("Urmează umbrele", "Follow the shadows"), tr("Sub ghețuri", "Under the ice"),
    ][i]
  }
  var locks: [V2] {
    [
      [V2(-22, 10), V2(15, -9)], [V2(24, 12), V2(-16, -7)], [V2(-25, -8), V2(21, 10)],
      [V2(27, 4), V2(-18, -15)], [V2(-23, 19), V2(18, -19)], [V2(24, -9), V2(-24, -10)],
    ][i]
  }
  var shrine: V2 { V2(0, -21) }
  static let camp = V2(0, 29)
  static let shop = V2(-5, 26)
  var shopName: String {
    [
      tr("Ceainăria Norilor", "Cloud Teahouse"), tr("Casa Petalelor", "House of Petals"),
      tr("Elixirele Nopții", "Night Elixirs"), tr("Oaza", "Oasis"), tr("Lampa stinsă", "Dark Lamp"),
      tr("Izvorul polar", "Polar Spring"),
    ][i]
  }
  var beasts: [Breed] {
    [
      [.wing, .wisp, .wolf], [.spider, .oni, .wisp], [.brute, .wolf, .oni],
      [.brute, .spider, .wisp], [.wing, .wisp, .oni], [.wolf, .brute, .wing],
    ][i]
  }
  var rocks: [V2] {
    if i == 3 {
      return [V2(-14, 11), V2(14, 11), V2(-14, -9), V2(14, -9), V2(-23, 0), V2(23, 0), V2(0, -34)]
    }
    if i == 4 {
      return [V2(-9, 19), V2(9, 19), V2(-17, 4), V2(17, 4), V2(-23, -12), V2(25, -11), V2(0, -34)]
    }
    if i == 5 {
      return [V2(-10, 11), V2(11, 5), V2(-9, -8), V2(21, 18), V2(-20, 22), V2(-30, -6), V2(31, -4)]
    }
    return [V2(-11, 14), V2(13, 18), V2(-12, -17), V2(11, -23), V2(2, 4), V2(-31, 2), V2(33, -4)]
  }
  func limit(_ v: V2) -> V2 {
    var p = inside(v, 39.5)
    for rock in rocks where length(p - rock) < 2 {
      p = rock + 2 * (v == rock ? V2(1, 0) : unit(p - rock))
    }
    return p
  }
}
struct Expedition {
  let land: Realm
  var saved: [Foe]
  var initialFactor: Float = 1
  var switches = Set<Int>()
  var fighting = false, won = false
  var cooldown: Float = 1.25, pattern = 0
  var hazards = [Danger]()
}
extension Arena {
  var realm: Realm? { expedition?.land }
  var locked: Bool { profile.journey5.lock }
  var nearStore: Bool { inTown || (realm != nil && length(pos - Realm.shop) < 9) }
  var nearDoor: Realm? {
    guard atHome else { return nil }
    guard realm == nil && !challenge else { return nil }
    return Realm.all.first { length(pos - $0.door) < 3.7 }
  }
  var newPrompt: String? {
    if let title=workshopPrompt {return title}
    if tigerSeal {return tr("Sigiliul Tigrului","Tiger seal")}
    if caveDoor { return Jade.title }
    if caveExit { return tr("Ieși spre Senka","Exit to Senka") }
    if let title = trailPrompt { return title }
    if let title = worldPrompt { return title }
    if let land = nearVendor { return land.vendorName + " • " + land.signature.name }
    if let v = nearestVein, !holdingPick {
      let s=Int(ceil(oreCooldown[v.id]))
      return s>0 ? "\(v.mineral.title)  •  \(s) s":tr("B   Târnăcop","B   Equip pickaxe")
    }
    if let land = realm, let trip = expedition {
      if land.i < 3 && length(pos - land.cache) < 3.5 && !profile.owned.contains(land.prize) {
        return tr("Deschide tezaurul", "Open treasure")
      }
      if length(pos - Realm.shop) < 4.5 { return tr("Alchimist", "Alchemist") }
      if trip.switches.count == 2 && !trip.fighting && !trip.won && length(pos - land.shrine) < 5 {
        return tr("Invocă gardianul", "Summon guardian")
      }
      return nil
    }
    if let land = nearDoor { return land.title }
    if inTown && length(pos - V2(-10.4, -2.7)) < 3.5 { return tr("Alchimist", "Alchemist") }
    return nil
  }
  var nextGoal: (V2, String)? {
    if let r = expedition {
      let land = r.land
      if r.fighting { return nil }
      if let n = (0..<2).first(where: { !r.switches.contains($0) }) {
        return (land.locks[n], tr("Rună \(n+1)/2", "Rune \(n+1)/2"))
      }
      if !r.won { return (land.shrine, tr("Altarul gardianului", "Guardian altar")) }
      if land.i < 3 && !profile.owned.contains(land.prize) {
        return (land.cache, tr("Tezaur ascuns", "Hidden treasure"))
      }
      return nil
    }
    return gatePin.map { ($0.door, $0.title) }
  }
  func enterRealm(_ land: Realm) {
    guard !challenge, realm == nil else { return }
    retry()
    gatePin = nil
    pin = nil
    targetZone = nil
    expedition = Expedition(land: land, saved: monsters, initialFactor: profile.healthFactor)
    monsters = []
    profile.journey5.opened.insert(land.i)
    pos = Realm.camp
    safe = 4
    for (j, point) in [V2(-19, 9), V2(-24, 6), V2(17, 3), V2(24, 5), V2(-17, -9), V2(9, -13)]
      .enumerated()
    {
      addFoe(land.beasts[j % 3], point)
    }
    sound(.reveal)
    save()
    say(tr("Activează cele două rune de pe insulă.", "Activate both runes on the island."))
  }
  func exitRealm() {
    if let trip = expedition {
      monsters = trip.saved
      let growth = profile.healthFactor / trip.initialFactor
      for j in monsters.indices {
        monsters[j].life *= growth
        monsters[j].maxLife *= growth
      }
      expedition = nil
    }
  }
  func realmInteract() {
    if nearVendor != nil {
      change(.merchant)
      sound(.choose)
      return
    }
    guard let land = realm, let trip = expedition else { return }
    if land.i < 3 && length(pos - land.cache) < 3.5 && !profile.owned.contains(land.prize) {
      profile.owned.append(land.prize)
      equip(land.prize)
      spray(xyz(pos, 1), land.hue, 58, 6)
      say(tr("Armă secretă   •   ", "Secret weapon   •   ") + land.prize.name)
      save()
      sound(.clear)
    } else if nearStore {
      openMarket()
    } else if trip.switches.count == 2 && !trip.fighting && !trip.won
      && length(pos - land.shrine) < 5
    {
      expedition?.fighting = true
      addFoe(land.boss, land.shrine - V2(0, 6))
      sound(.nova)
      say(land.boss.name + tr("   •   Evită semnele roșii!", "   •   Dodge the red marks!"))
    } else {
      say(trip.won ? tr("I   Înapoi în sat", "I   Back to town") : land.secret)
    }
  }
  func realmTick(_ dt: Float) {
    guard let land = realm, let trip = expedition else { return }
    for (i, p) in land.locks.enumerated() where !trip.switches.contains(i) && length(pos - p) < 2.8
    {
      expedition?.switches.insert(i)
      sound(.reveal)
      spray(xyz(p, 1), land.hue, 38, 6)
      say(
        trip.switches.isEmpty
          ? tr("Prima rună s-a aprins", "First rune lit")
          : tr(
            "Enter la altar pentru a invoca gardianul",
            "Press Enter at the altar to summon the guardian")
      )
    }
    guard trip.fighting else { return }
    for i in trip.hazards.indices.reversed() {
      let hazard = trip.hazards[i]
      expedition?.hazards[i].delay -= dt
      if hazard.delay <= dt {
        expedition?.hazards.remove(at: i)
        let distance = length(pos - hazard.center)
        if hazard.ring ? abs(distance - hazard.radius) < 1.8 : distance < hazard.radius {
          hurt(land.i == 2 ? 26 : 19, from: land.boss)
        }
        rings.append(Pulse(pos: hazard.center, radius: hazard.radius, color: land.hue))
        spray(xyz(hazard.center, 0.25), land.hue, 22, 4)
      }
    }
  }
  func bossTick(_ j: Int, _ dt: Float) {
    guard var trip = expedition, trip.fighting else { return }
    var e = monsters[j]
    e.ice = max(0, e.ice - dt)
    e.flash = max(0, e.flash - dt)
    e.push = .zero
    let land = trip.land
    let delta = pos - e.pos
    let rage = e.life < e.maxLife * 0.5
    e.face = turn(e.face, yaw(delta), dt * 7)
    e.pace += dt
    if e.ice == 0 {
      trip.cooldown -= dt
      if length(delta) > [Float(9), 7, 3, 8, 11, 5][land.i] {
        e.pos = land.limit(e.pos + unit(delta) * dt * (rage ? 6.3 : 4.5))
      }
    }
    if trip.cooldown <= 0 {
      let a = yaw(delta)
      let n = trip.pattern
      let delay: Float = rage ? 0.72 : 1.12
      func missile(_ angle: Float, _ speed: Float) {
        bolts.append(
          Bolt(
            pos: xyz(e.pos, 1.1), velocity: xyz(dir(angle)) * speed, target: -1, power: nil,
            life: 4, source: e.kind
          ))
      }
      switch land.i {
      case 0:
        let count = rage ? 18 : 12
        for k in 0..<count { missile(tau * Float(k) / Float(count) + Float(n) * 0.36, 9) }
        trip.hazards.append(Danger(center: pos, radius: 3.6, delay: delay))
        if n % 3 == 2 { e.pos = land.limit(pos + dir(a + 1.6) * 9) }
      case 1:
        for k in -2...2 {
          let p = pos + dir(a + pi / 2) * Float(k) * 4.5
          trip.hazards.append(Danger(center: p, radius: 2.6, delay: delay + abs(Float(k)) * 0.16))
        }
        if n % 2 == 0 { for k in -3...3 { missile(a + Float(k) * 0.24, 11) } }
        if rage {
          trip.hazards.append(Danger(center: pos, radius: 8, delay: delay + 0.35, ring: true))
        }
      case 3:
        for k in 0..<8 {
          let angle = Float(k) * pi / 4 + Float(n) * 0.39
          missile(angle, 12)
          trip.hazards.append(
            Danger(
              center: pos + dir(angle) * Float(k % 2 == 0 ? 6 : 3), radius: 2.4,
              delay: delay + Float(k) * 0.09))
        }
        if rage { trip.hazards.append(Danger(center: pos, radius: 4, delay: delay)) }
      case 4:
        for k in -3...3 {
          missile(a + Float(k) * 0.29, 14)
          trip.hazards.append(
            Danger(
              center: pos + dir(a + Float(n % 2) * pi / 2) * Float(k) * 3.8, radius: 2.75,
              delay: delay))
        }
        e.pos = land.limit(pos + dir(a + pi / 2) * 10)
      case 5:
        for k in -1...1 {
          for s in -2...2 { missile(a + Float(k) * 2.09 + Float(s) * 0.14, Float(10 + abs(s) * 2)) }
          trip.hazards.append(
            Danger(
              center: pos, radius: Float(8 + k * 5), delay: delay + Float(k + 1) * 0.27,
              ring: k != -1))
        }
      default:
        if n % 2 == 0 {
          trip.hazards.append(Danger(center: pos, radius: 5.6, delay: delay))
          e.pos = land.limit(pos + dir(a) * 3.4)
        } else {
          for k in 1...3 {
            trip.hazards.append(
              Danger(
                center: e.pos, radius: Float(k) * 5, delay: delay + Float(k) * 0.32, ring: true))
          }
          for k in -2...2 { missile(a + Float(k) * 0.21, 14) }
        }
      }
      trip.pattern += 1
      trip.cooldown = rage ? 1.19 : 1.83
    }
    monsters[j] = e
    expedition = trip
  }
  func defeatGuardian(_ land: Realm) {
    let first = profile.journey5.defeated.insert(land.i).inserted
    expedition?.won = true
    expedition?.fighting = false
    expedition?.hazards = []
    profile.money += first ? 1950 : 450
    if land.i >= 3 {
      safe = 4
      sound(.clear)
      if first { profile.money += 2000 }
      say(first ? land.boss.name + "   •   +4000   •   +5% ATK" : land.boss.name + "   •   +500")
      return
    }
    if first { profile.journey5.relic = land.i }
    safe = 4
    sound(.clear)
    say(
      first
        ? tr("Relicvă echipată   •   ", "Relic equipped   •   ") + land.relic
        : tr("Gardian învins   •   +500", "Guardian defeated   •   +500"))
  }
}
extension Arena {
  func openMarket() {
    if !nearStore {
      say(
        tr("Y   În sat sau lângă alchimistul insulei", "Y   In town or near the island alchemist"))
      return
    }
    marketMessage = ""
    marketChoice = 0
    change(.market)
  }
  var priceForItem: Int {
    if marketChoice < 3 { return prices[marketChoice] }
    if marketChoice < 6 { return 450 }
    return 0
  }
  func buyItem() {
    guard mode == .market, nearStore else { return }
    let i = marketChoice
    let cost = priceForItem
    guard profile.money >= cost + (power == nil && cost > 0 ? profile.price : 0) else {
      marketMessage =
        profile.money >= cost
        ? tr("Păstrează banii pentru prima putere.", "Keep enough coins for your first power.")
        : tr("Fonduri insuficiente.", "Not enough coins.")
      return
    }
    if i < 3 {
      guard profile.journey5.potions[i] < 99 else {
        marketMessage = tr("Ai deja 99 de poțiuni.", "You already have 99 potions.")
        return
      }
      profile.journey5.potions[i] += 1
      marketMessage =
        elixirs[i] + tr("   •   Tasta ", "   •   Key ") + String(i + 1)
        + tr(" în luptă", " in battle")
    } else if i < 6 {
      guard profile.rune != i - 3 else {
        marketMessage = tr("Deja aplicat.", "Already applied.")
        return
      }
      profile.journey5.runes[profile.weapon.i] = i - 3
      marketMessage = profile.weapon.name + "   •   " + runes[i - 3]
    } else {
      guard profile.journey5.defeated.contains(i - 6) else {
        marketMessage =
          tr("Învinge gardianul din ", "Defeat the guardian of ") + Realm(i: i - 6).title
        return
      }
      profile.journey5.relic = i - 6
      marketMessage = tr("Relicvă echipată   •   ", "Relic equipped   •   ") + Realm(i: i - 6).relic
    }
    profile.money -= cost
    save()
    sound(.coin)
  }
  func drink(_ i: Int) {
    guard playing && (0..<3).contains(i) else { return }
    guard profile.journey5.potions[i] > 0 else {
      say(tr("Cumpără poțiuni cu Y la alchimist.", "Buy potions with Y at the alchemist."))
      return
    }
    if potionCD > 0 {
      say(tr("Așteaptă \(Int(ceil(potionCD))) s", "Wait \(Int(ceil(potionCD))) s"))
      return
    }
    if (i == 0 && hp >= profile.healthLimit) || (i == 1 && fury > 0) || (i == 2 && ward > 0) {
      say(tr("Nu ai nevoie de această poțiune acum.", "You don't need that potion right now."))
      return
    }
    profile.journey5.potions[i] -= 1
    if i == 0 { heal(65) }
    if i == 1 { fury = 22 }
    if i == 2 { ward = 20 }
    potionCD = 4
    sound(.reveal)
    spray(xyz(pos, 1), tinctures[i], 24)
    save()
    say(elixirs[i])
  }
  func enchantImpact(_ j: Int, _ power: Power?, _ dmg: Float) {
    guard let rune = profile.rune else { return }
    let point = monsters[j].pos
    if rune == 0 { rings.append(Pulse(pos: point, radius: 2.1, color: runeColors[0])) }
    if rune == 1 {
      heal(3)
      spray(xyz(pos, 1.2), runeColors[1], 5)
    }
    if rune == 2 {
      let others = monsters.indices.filter {
        $0 != j && monsters[$0].life > 0 && length(monsters[$0].pos - point) < 10
      }
      for k in others.prefix(2) {
        links.append(
          Link(a: xyz(point, 1), b: xyz(monsters[k].pos, 1), color: runeColors[2], time: 0.33))
        hit(k, dmg * 0.65, power)
      }
    }
  }
  func changeLock() {
    profile.journey5.lock.toggle()
    if locked { facing = cam }
    save()
  }
  func editHero(_ characters: String) {
    guard mode == .rename else { return }
    let text = characters.filter {
      !$0.unicodeScalars.contains {
        CharacterSet.controlCharacters.contains($0) || (0xf700...0xf8ff).contains($0.value)
      }
    }
    if !text.isEmpty { draft = String((draft + text).prefix(18)) }
  }
  func expansionKey(_ k: UInt16) -> Bool {
    let n = numberKeys.firstIndex(of: k)
    if mode == .rename {
      if k == 53 { change(.settings) }
      if k == 51 && !draft.isEmpty { draft.removeLast() }
      if k == 36 || k == 76 {
        let s = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        if !s.isEmpty {
          profile.journey5.name = s
          save()
          change(.settings)
        }
      }
      return true
    }
    if mode == .secret || k == 122 { return false }
    if mode == .settings {
      if k == 45 {
        draft = ""
        change(.rename)
        return true
      }
      if k == 29 {
        changeLock()
        return true
      }
      if k == 3 || k == 123 || k == 124 {
        guard inTown else { return true }
        let next = profile.difficultyMode.next(backwards: k == 123)
        let ratio = next.multiplier / profile.difficulty
        for j in monsters.indices {
          monsters[j].life *= ratio
          monsters[j].maxLife *= ratio
        }
        profile.difficultyMode = next
        aimID = nil
        sound(.choose)
        save()
        return true
      }
    }
    if k == 34 { return false }
    if mode == .market {
      if k == 53 || k == 16 { change(.battle) }
      if let n, n < 9 {
        marketChoice = n
        marketMessage = ""
        sound(.choose)
      }
      if k == 36 { buyItem() }
      return true
    }
    if mode == .realms {
      if k == 53 || k == 31 || k == 46 { change(.battle) }
      if let n, n < 3 {
        realmChoice = realmOffset + n
        sound(.choose)
      }
      if k == 36 {
        let land = Realm(i: realmChoice)
        change(.battle)
        if realm != nil { retry() }
        course = nil
        if self.land != .kitsu { sail(.kitsu) }
        if profile.journey5.opened.contains(land.i) {
          enterRealm(land)
        } else {
          gatePin = land
          targetZone = nil
          pin = nil
          say(land.clue)
        }
      }
      return true
    }
    if mode == .map && realm != nil {
      if k == 53 || k == 46 { change(.battle) }
      return true
    }
    if k == 31 && (playing || mode == .map) && !challenge {
      realmChoice = realm?.i ?? gatePin?.i ?? 0
      change(.realms)
      return true
    }
    if mode == .map && (k == 51 || n != nil || k >= 200) { gatePin = nil }
    if (mode == .journal || mode == .talk) && k == 36 {
      gatePin = nil
      course = nil
    }
    guard playing else { return false }
    if k == 48 {
      changeLock()
      say(
        locked
          ? tr("Shift Lock activ   •   Tab pentru eliberare", "Shift Lock on   •   Tab to release")
          : tr("Cameră liberă", "Free camera"))
      return true
    }
    if let n, n < 3 {
      drink(n)
      return true
    }
    if k == 16 && !challenge {
      openMarket()
      return true
    }
    if realm != nil {
      if k == 36 {
        realmInteract()
        return true
      }
      if k == 46 {
        change(.map)
        return true
      }
      if k == 38 {
        realmChoice = realm!.i
        change(.realms)
        return true
      }
    }
    if k == 36 && inTown && length(pos - V2(-10.4, -2.7)) < 3.5 {
      openMarket()
      return true
    }
    if k == 36, let door = nearDoor {
      enterRealm(door)
      return true
    }
    return false
  }
}
