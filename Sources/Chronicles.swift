import Foundation
import simd

struct Options: Codable {
  var camera9: CameraSettings?
  // Retain the 11.6 JSON key so an explicit performance preference survives migration.
  var experimentalMeshes: Bool?
  var classicSpace: Bool?
  #if KITSU_TOUCH
  var detailedMeshes: Bool { experimentalMeshes == true }
  #else
  var detailedMeshes: Bool { experimentalMeshes != false }
  #endif
  var vibrant = true, sky = 0, music = true, effects = true, shake = true, follow = true,
    showRadar = true, showHits = true
  var frames = 60
  var skyName: String {
    [tr("Zi", "Day"), tr("Apus", "Sunset"), tr("Noapte", "Night"), tr("Ciclu", "Cycle")][sky]
  }
  func value(_ n: Int) -> String {
    if n == 1 { return skyName }
    if n == 8 { return "\(frames) FPS" }
    return [vibrant, false, music, effects, shake, follow, showRadar, showHits][n]
      ? tr("Pornit", "On") : tr("Oprit", "Off")
  }
  mutating func adjust(_ i: Int) {
    switch i {
    case 0: vibrant.toggle()
    case 1: sky = (sky + 1) % 4
    case 2: music.toggle()
    case 3: effects.toggle()
    case 4: shake.toggle()
    case 5: follow.toggle()
    case 6: showRadar.toggle()
    case 7: showHits.toggle()
    case 8: frames = frames == 60 ? 120 : frames == 120 ? 30 : 60
    default: break
    }
  }
}
struct Chronicles: Codable {
  var options = Options()
  var levels = [Int](repeating: 1, count: Weapon.allCases.count)
  var quests = [QuestState](repeating: QuestState(), count: Quest.all.count)
  var active: Int?
  var shrines = Set<Int>()
}
struct QuestState: Codable {
  var started = false, claimed = false, points = 0
  var objects = Set<Int>()
}
extension Profile {
  var log: Chronicles {
    get { chronicles ?? Chronicles() }
    set { chronicles = newValue }
  }
  func level(_ weapon: Weapon) -> Int { log.levels[weapon.i] }
  func weaponBonus(_ w: Weapon) -> Float {
    (1 + 0.12 * Float(min(10, level(w)) - 1)) * (journey5.runes[w.i] == 0 ? 1.3 : 1)
  }
  func upgradeCost(_ w: Weapon) -> Int { 100 + level(w) * 50 }
  var threat: Float { sqrt(Float(kills) + 25) - 5 }
  var healthFactor: Float { 1 + threat * 0.114 }
  var attackFactor: Float { 1 + threat * 0.024 }
  var completed: Int { log.quests.filter { $0.claimed }.count }
}
extension Weapon {
  var ingredients: [Weapon] {
    switch self {
    case .axe: return [.sword, .hammer]
    case .crossbow: return [.bow, .sword]
    default: return []
    }
  }
  var secret: Bool { i >= Weapon.spear.i }
  var source: String {
    if let d = rewardLand { return d.people[0] + "   •   " + d.name }
    if let v = vendor { return v.vendorName + "   •   " + v.title }
    switch self {
    case .brand, .fists, .reaver: return materials
    case .trident, .fan, .cleaver:
      return tr("Tezaur    •    ", "Treasure    •    ") + Realm(i: i - 9).title
    case .spear: return tr("Secret   •   Misiunea lui Yuki", "Secret   •   Yuki's quest")
    case .scythe: return tr("Secret   •   Misiunea lui Nox", "Secret   •   Nox's quest")
    case .axe, .crossbow: return ingredients.map { $0.name }.joined(separator: " + ")
    default: return tr("Armurăria lui Daigo", "Daigo's Armory")
    }
  }
}
struct GameFiles {
  let directory: URL
  func path(_ i: Int) -> URL { directory.appendingPathComponent("slot-\(i+1).json") }
  func valid(_ i: Int) -> Profile? {
    let file = path(i)
    guard let data = try? Data(contentsOf: file),
      var p = try? JSONDecoder().decode(Profile.self, from: data),
      p.mine.valid, p.ledger.valid, p.ledger.awakened.isSubset(of: p.wardrobe.suits), p.saga.hunted.count == 3,
      Domain(rawValue: p.saga.home) != nil, p.log.options.lens.valid,
      p.wardrobe.suits.contains(p.suit), p.wardrobe.victories >= 0,
      p.wardrobe.victories < Int.max / 2,
      p.wardrobe.sockets.allSatisfy({ key, crest in
        guard let suit = Suit(rawValue: key) else { return false }
        return p.wardrobe.suits.contains(suit) && p.wardrobe.crests.contains(crest)
      }),
      [10, 16, Power.allCases.count].contains(p.ranks.count), p.xp.count == p.ranks.count,
      p.stock.count == 3, p.stock.allSatisfy({ $0 >= 0 && $0 < Int.max / 2 }),
      [9, 12, 15, 21, Weapon.allCases.count].contains(p.log.levels.count),
      p.journey5.potions.count == 3,
      p.journey5.runes.values.allSatisfy({ (0..<3).contains($0) }),
      p.journey5.relic.map({ (0..<3).contains($0) }) ?? true, p.log.quests.count == Quest.all.count,
      p.log.levels.allSatisfy({ (1...Profile.cap).contains($0) }),
      (0...3).contains(p.log.options.sky), [30, 60, 120].contains(p.log.options.frames),
      p.log.shrines.allSatisfy({ World.regions.indices.contains($0) }),
      p.kills >= 0, p.kills < Int.max / 2, p.money >= 0, p.money < Int.max / 2,
      p.progress.rolls >= 0, p.progress.rolls < Int.max / 100,
      p.ranks.allSatisfy({ (0...Profile.cap).contains($0) }),
      Quest.all.allSatisfy({ (0...$0.count).contains(p.log.quests[$0.i].points) }),
      p.log.active.map({ Quest.all.indices.contains($0) }) ?? true
    else { return nil }
    let padding = Array(repeating: 0, count: Power.allCases.count - p.ranks.count)
    p.ranks += padding
    p.xp += padding
    if p.log.levels.count < Weapon.allCases.count {
      p.log.levels += Array(repeating: 1, count: Weapon.allCases.count - p.log.levels.count)
    }
    p.prepareTraining()
    guard p.training.valid(p) else { return nil }
    return p
  }
  func exists(_ i: Int) -> Bool { FileManager.default.fileExists(atPath: path(i).path) }
  func migrate() throws {
    guard !exists(0) else { return }
    let old = directory.appendingPathComponent("ascension.json")
    if FileManager.default.fileExists(atPath: old.path) {
      let data = try Data(contentsOf: old)
      _ = try JSONDecoder().decode(Profile.self, from: data)
    }
    var p = Profile.load(old)
    p.chronicles = Chronicles()
    try p.save(path(0))
  }
}
extension Arena {
  var opts: Options { profile.log.options }
  func configureSlots(_ directory: URL) throws {
    let storage = GameFiles(directory: directory)
    try storage.migrate()
    files = storage
    slot = -1
    openSlots()
  }
  func openSlots() {
    guard let files else { return }
    if slot >= 0 && saveFailed {
      save()
      if saveFailed { return }
    }
    previews = (0..<3).map { files.valid($0) }
    lockedSlots = Set((0..<3).filter { files.exists($0) && previews[$0] == nil })
    selection = max(slot, 0)
    change(.slots)
  }
  func loadSlot(_ index: Int) {
    guard mode == .slots, (0..<3).contains(index), let files else { return }
    guard !lockedSlots.contains(index) else { return }
    if index == slot {
      change(menuReturn)
      return
    }
    let file = files.path(index)
    let incoming: Profile
    if files.exists(index) {
      guard let read = files.valid(index) else {
        lockedSlots.insert(index)
        return
      }
      incoming = read
    } else {
      var fresh = Profile()
      fresh.chronicles = Chronicles()
      do { try fresh.save(file) } catch {
        saveFailed = true
        return
      }
      incoming = fresh
    }
    endTrial()
    leaveCave()
    exitRealm()
    gatePin = nil
    fury = 0
    ward = 0
    potionCD = 0
    boostInfo = ""
    draft = ""
    course = nil
    localMap = false
    boardChoice = 0
    profile = incoming
    reloadRocks()
    vaultSelection = 0
    statRow = 0
    stepSize = 1
    url = file
    slot = index
    respawns = []
    monsters = []
    id = 0
    step = 0
    t = 0
    manual = 0
    targetZone = nil
    pin = nil
    shopIndex = 0
    result = nil
    preview = nil
    choice = race
    cooldowns = Array(repeating: 0, count: 5)
    specialCD = 0
    nova = 0
    dashCD = 0
    timer = 0
    nextArch = 0
    input = ""
    codeResponse = ""
    dialogue = nil
    logSelection = profile.log.active ?? 0
    attackTap = false
    lastRollInfo = ""
    rng = Random(3167)
    saveFailed = false
    menuReturn = .battle
    retry()
    spawn()
    #if KITSU_TOUCH
    say(tr("Mișcă-te cu joystickul. Trage pe ecran pentru a privi.",
           "Move with the stick. Drag the view to turn."))
    #else
    say(
      tr(
        "P apoi N   Nume     •     O   Lumi     •     Y   Poțiuni",
        "P then N   Name     •     O   Worlds     •     Y   Potions"))
    #endif
  }
  func upgradeWeapon() {
    let w = selected
    let price = profile.upgradeCost(w)
    guard mode == .shop, inTown, profile.owned.contains(w), profile.level(w) < Profile.cap,
      profile.money >= price + (power == nil ? profile.price : 0)
    else { return }
    profile.money -= price
    profile.log.levels[w.i] += 1
    sound(.reveal)
    save()
  }
  func redeem() {
    guard mode == .secret, input.count == 3 else { return }
    if input == "777" {
      profile.money += 10000
      boostInfo = profile.boostEquipped()
      save()
      sound(.coin)
      codeResponse = tr(
        "+10.000   •   Sold nou  \(profile.money)", "+10,000   •   New balance  \(profile.money)")
    } else {
      sound(.hurt)
      boostInfo = ""
      codeResponse = tr("Cod incorect", "Invalid code")
    }
    input = ""
  }
  func extraKey(_ k: UInt16) -> Bool {
    let n = numberKeys.firstIndex(of: k)
    if mode == .slots {
      if let n, n < 3 {
        selection = n
        loadSlot(n)
      }
      if k == 125 || k == 124 { selection = (selection + 1) % 3 }
      if k == 126 || k == 123 { selection = (selection + 2) % 3 }
      if k == 36 { loadSlot(selection) }
      if (k == 53 || k == 37) && slot >= 0 { change(menuReturn) }
      return true
    }
    if mode == .secret {
      if k == 53 || k == 122 {
        change(secretReturn)
      } else if k == 36 || k == 76 {
        redeem()
      } else if k == 51 {
        input = String(input.dropLast())
        codeResponse = ""
      } else if let digit = n.map({ ($0 + 1) % 10 })
        ?? [UInt16(82), 83, 84, 85, 86, 87, 88, 89, 91, 92].firstIndex(of: k), input.count < 3
      {
        input += String(digit)
        codeResponse = ""
        sound(.choose)
      }
      return true
    }
    if k == 122 {
      input = ""
      codeResponse = ""
      boostInfo = ""
      secretReturn = mode
      change(.secret)
      sound(.choose)
      return true
    }
    if mode == .settings {
      if k == 49 {
        profile.log.options.classicSpace = opts.classicSpace != true
        sound(.choose)
        save()
        return true
      }
      if k == 5 {
        profile.log.options.experimentalMeshes = !opts.detailedMeshes
        sound(.choose)
        save()
        return true
      }
      if k == 53 || k == 35 { change(menuReturn) }
      if let n, n < 9 {
        profile.log.options.adjust(n)
        sound(.choose)
        save()
      }
      return true
    }
    if (playing || mode == .pause) && (k == 35 || k == 37) {
      menuReturn = mode
      if k == 35 {
        change(.settings)
      } else if !challenge {
        openSlots()
      } else {
        say(
          tr(
            "Ieși din duel cu I înainte de schimbare.",
            "Press I to leave the duel before switching."))
      }
      return true
    }
    if k == 34 { return false }
    if mode == .journal {
      if k == 53 || k == 38 { change(.battle) }
      if let n, n < Quest.all.count {
        logSelection = n
        sound(.choose)
      }
      if k == 36 {
        if profile.log.active == logSelection {
          profile.log.active = nil
        } else {
          profile.log.active = logSelection
        }
        pin = nil
        targetZone = nil
        save()
        change(.battle)
      }
      return true
    }
    if mode == .talk {
      if k == 53 {
        change(.battle)
        dialogue = nil
      }
      if k == 36 { respond() }
      return true
    }
    if (playing || mode == .map || mode == .pause) && k == 38 && !challenge {
      logSelection = profile.log.active ?? 0
      change(.journal)
      return true
    }
    if mode == .map {
      if k == 3, let z = targetZone, profile.log.shrines.contains(z) {
        travel(z)
        return true
      }
      if (200..<206).contains(k) {
        travel(Int(k - 200))
        return true
      }
      if (220..<228).contains(k) {
        let i = Int(k - 220)
        profile.log.active = i
        targetZone = nil
        pin = nil
        save()
        change(.battle)
        return true
      }
      if (230..<242).contains(k) {
        pin = World.chest(Int(k - 230))
        targetZone = nil
        change(.battle)
        return true
      }
      if k == 51 {
        pin = nil
        profile.log.active = nil
        save()
      }
      if let n, n < 6 { pin = nil }
    }
    if mode == .shop && k == 32 {
      upgradeWeapon()
      return true
    }
    if playing && !challenge && k == 36 {
      interact()
      return true
    }
    return false
  }
}
