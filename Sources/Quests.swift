import Foundation
import simd

struct Quest {
  let i: Int, npc: String, role: String, title: String, line: String, goal: String, color: Int,
    coins: Int, weapon: Weapon?, count: Int
  init(
    _ i: Int, _ name: String, _ role: String, _ title: String, _ story: String, _ goal: String,
    _ color: Int, _ coins: Int, _ count: Int = 1, _ reward: Weapon? = nil
  ) {
    self.i = i
    self.npc = name
    self.role = role
    self.title = title
    line = story
    self.goal = goal
    self.color = color
    self.coins = coins
    self.count = count
    weapon = reward
  }
  static var all: [Quest] { Language.english ? enList : roList }
  private static let roList = entries(false)
  private static let enList = entries(true)
  private static func entries(_ english: Bool) -> [Quest] {
    func tr(_ ro: String, _ en: String) -> String { english ? en : ro }
    return [
      Quest(
        0, "Hina", tr("Paznica satului", "Village guard"),
        tr("Lumini în noapte", "Lights in the night"),
        tr(
          "Vântul a stins trei felinare. Aprinde-le înainte să pleci din sat.",
          "The wind blew out three lanterns. Light them before leaving town."),
        tr(
          "Apropie-te de cele trei flăcări aurii din sat.",
          "Approach the three golden flames in town."), 0xffbf54, 400, 3),
      Quest(
        1, "Daigo", tr("Fierar", "Blacksmith"), tr("Două tăișuri", "Two blades"),
        tr(
          "Adu-mi o armă făcută din două piese și te plătesc pentru prima lucrare.",
          "Bring me a weapon made from two others. I'll pay for your first piece."),
        tr(
          "Combină două arme la armurărie cu B, apoi 6 sau 7.",
          "Combine two weapons at the armory with B then 6 or 7."), 0xff8152, 650),
      Quest(
        2, "Kaede", tr("Cercetașă", "Scout"), tr("Patrula arțarilor", "Maple patrol"),
        tr(
          "Umbrele au prins curaj. Eliberează drumul de sub arțari.",
          "The shadows are getting bolder. Clear the path beneath the maples."),
        tr("Învinge cinci monștri din Valea Arțarilor.", "Defeat five monsters in Maple Valley."),
        0xffa647, 650, 5),
      Quest(
        3, "Enji", tr("Vânător de dragoni", "Dragon hunter"), tr("Solzul de jar", "Ember scale"),
        tr(
          "Ryu păzește gura vulcanului. Când își deschide aripile, mișcă-te lateral.",
          "Ryu guards the volcano. Move sideways when he spreads his wings."),
        tr(
          "Învinge-l pe Ryu de Foc după ce accepți misiunea.",
          "Defeat Flame Ryu after accepting the quest."), 0xff6956, 950),
      Quest(
        4, "Yuki", tr("Meșteră de cristal", "Crystal smith"), tr("Inima gheții", "Heart of ice"),
        tr(
          "Am ascuns fragmentele unei sulițe în zăpadă. Îți dau arma dacă le aduni.",
          "I hid pieces of a spear in the snow. Collect them and the weapon is yours."),
        tr(
          "Adună cele trei cristale albastre de pe culme.",
          "Collect the three blue crystals on the ridge."), 0x66dcff, 500, 3, .spear),
      Quest(
        5, "Ren", tr("Curier", "Courier"), tr("Cursa de jad", "Jade rush"),
        tr(
          "Treci prin porți în ordine. Prima poartă pornește cronometrul.",
          "Pass through the gates in order. The first gate starts the clock."),
        tr(
          "Treci prin cele cinci porți verzi în 30 de secunde.",
          "Pass through all five green gates in 30 seconds."), 0x61e8b9, 900, 5),
      Quest(
        6, "Sora", tr("Cititoare în stele", "Stargazer"), tr("Ceasul de piatră", "The stone clock"),
        tr(
          "Mai întâi răsare Soarele, apoi Luna. Steaua vine ultima.",
          "The Sun rises first, then the Moon. The Star comes last."),
        tr(
          "Apasă Enter la altare în ordinea Soare, Lună, Stea.",
          "Press Enter at the altars in order. Sun, Moon, Star."), 0xffdc73, 1200, 3),
      Quest(
        7, "Nox", tr("Păstrătorul abisului", "Keeper of the abyss"),
        tr("Jurământ sub lună", "Moonlit oath"),
        tr(
          "Coasa mea ascultă doar de cel care a înfrânt Umbra și deține șase sigilii.",
          "Only a hero with six seals who has defeated the Shadow can wield my scythe."),
        tr(
          "Obține cele șase sigilii și învinge Umbra după acceptare.",
          "Collect all six seals and defeat the Shadow after accepting."), 0xd298ff, 1250, 1,
        .scythe),
    ]
  }
  var zone: Int { max(0, i - 2) }
  var place: String { i < 2 ? tr("Satul Kitsu", "Kitsu Village") : World.regions[zone].name }
  var pos: V2 {
    if i == 0 { return V2(-3.6, 0.6) }
    if i == 1 { return V2(4.2, -4.5) }
    return World.axis(zone) * 48 - World.lateral(zone) * 8
  }
  var prize: String {
    weapon.map { tr("\(coins) de bani + ", "\(coins) coins + ") + $0.name }
      ?? tr("\(coins) de bani", "\(coins) coins")
  }
  var spots: [V2] {
    if i == 0 { return [V2(-9, 4), V2(0, -13), V2(9, 4)] }
    let axis = World.axis(zone)
    let side = World.lateral(zone)
    func path(_ pairs: [(Float, Float)]) -> [V2] { pairs.map { axis * $0.0 + side * $0.1 } }
    switch i {
    case 4: return path([(43, 8), (67, -22), (86, 14)])
    case 5: return path([(51, 0), (66, 5), (78, -13), (83, 8), (66, 19)])
    case 6: return path([(68, 13), (65, -14), (77, 0)])
    default: return []
    }
  }
  var source: String {
    weapon == nil ? tr("Recompensă", "Reward") : tr("Armă secretă", "Secret weapon")
  }
  static var switches: [String] { [tr("Soare", "Sun"), tr("Lună", "Moon"), tr("Stea", "Star")] }
  static func shrine(_ i: Int) -> V2 { World.axis(i) * 48 - World.lateral(i) * 4.3 }
  static let clearings: [V2] = all.flatMap { [$0.pos] + $0.spots } + (0..<6).map(shrine)
}
extension Arena {
  var activeQuest: Quest? { profile.log.active.map { Quest.all[$0] } }
  var closestNPC: Quest? {
    guard atHome else { return nil }
    return Quest.all.first { length(pos - $0.pos) < 3.4 }
  }
  var altar: Int? {
    guard atHome, profile.log.quests[6].started && !complete(Quest.all[6]) else { return nil }
    return Quest.all[6].spots.firstIndex { length(pos - $0) < 2.9 }
  }
  func complete(_ q: Quest) -> Bool {
    let s = profile.log.quests[q.i]
    if !s.started { return false }
    if q.i == 1 { return profile.owned.contains(.axe) || profile.owned.contains(.crossbow) }
    if q.i == 7 && profile.crests.count < 6 { return false }
    return s.points >= q.count
  }
  func status(_ q: Quest) -> String {
    let s = profile.log.quests[q.i]
    if s.claimed { return tr("Încheiată", "Completed") }
    if !s.started { return tr("Disponibilă", "Available") }
    if complete(q) { return tr("Recompensă", "Reward") }
    if q.i == 7 && s.points > 0 {
      return tr("\(profile.crests.count)/6 sigilii", "\(profile.crests.count)/6 seals")
    }
    return "\(s.points) / \(q.count)"
  }
  func objective(_ q: Quest) -> V2 {
    let i = q.i
    let state = profile.log.quests[i]
    if !state.started || complete(q) || state.claimed { return q.pos }
    let spots = q.spots
    switch i {
    case 0, 4:
      return spots.indices.filter { !state.objects.contains($0) }.map { spots[$0] }.min {
        length($0 - pos) < length($1 - pos)
      } ?? q.pos
    case 1: return q.pos
    case 2:
      return monsters.filter { World.index($0.home) == 0 && $0.life > 0 }.min {
        length($0.pos - pos) < length($1.pos - pos)
      }?.pos ?? World.boss(0)
    case 3: return World.boss(1)
    case 5, 6: return spots[min(spots.count - 1, state.points)]
    default:
      if state.points > 0, let z = (0..<6).first(where: { !profile.crests.contains($0) }) {
        return World.boss(z)
      }
      return World.boss(5)
    }
  }
  var trackedPoint: V2? {
    if inCave { return caveTarget }
    if challenge { return nil }
    if realm != nil || gatePin != nil { return nextGoal?.0 }
    if let coursePoint { return coursePoint }
    if !atHome { return nil }
    return pin ?? waypoint ?? activeQuest.map(objective)
  }
  var trackedName: String {
    if inCave, let i = caveSelection { return i == 0 ? land.havenName : Jade.veins[i-1].mineral.title }
    if let goal = nextGoal { return goal.1 }
    if coursePoint != nil { return courseName }
    if let vein = minedTarget { return tr("Mină • ", "Mine • ") + vein.mineral.title }
    if pin != nil { return tr("Cufăr", "Chest") }
    if let z = targetZone { return World.regions[z].boss.name }
    guard let q = activeQuest else { return "" }
    if !profile.log.quests[q.i].started || complete(q) { return q.npc }
    if q.i == 5 && timer > 0 {
      return tr(
        "Poarta \(nextArch+1) • \(Int(ceil(timer))) s", "Gate \(nextArch+1) • \(Int(ceil(timer))) s"
      )
    }
    return q.title
  }
  func interact() {
    if let q = closestNPC {
      dialogue = q.i
      change(.talk)
      sound(.choose)
      return
    }
    if let index = altar {
      let quest = Quest.all[6]
      let state = profile.log.quests[6]
      guard state.started && !complete(quest) else {
        say(
          state.started
            ? tr("Altare activate", "Altars lit") : tr("Vorbește cu Sora.", "Talk to Sora."))
        return
      }
      if index == state.points {
        advance(6)
      } else {
        profile.log.quests[6].points = 0
        say(tr("Ordine greșită. Începe cu Soarele.", "Wrong order. Start with the Sun."))
        sound(.hurt)
        save()
      }
      return
    }
    say(tr("J   Alege o misiune și urmează săgeata.", "J   Choose a quest and follow the arrow."))
  }
  func respond() {
    guard let i = dialogue, mode == .talk, !challenge else { return }
    let q = Quest.all[i]
    guard length(pos - q.pos) < 3.55 else {
      change(.battle)
      return
    }
    let state = profile.log.quests[i]
    change(.battle)
    dialogue = nil
    if state.claimed { return }
    if complete(q) {
      profile.log.quests[i].claimed = true
      if profile.log.active == i { profile.log.active = nil }
      if let weapon = q.weapon, !profile.owned.contains(weapon) {
        profile.owned.append(weapon)
        equip(weapon)
      }
      profile.money += q.coins
      sound(.clear)
      questReward(q.heroXP, q.prize)
      spray(xyz(pos, 1.2), q.color, 40, 6)
    } else {
      profile.log.quests[i].started = true
      profile.log.active = i
      pin = nil
      targetZone = nil
      say(q.title + "   •   " + status(q))
      sound(.choose)
    }
    save()
  }
  func advance(_ i: Int, _ object: Int? = nil) {
    let q = Quest.all[i]
    let state = profile.log.quests[i]
    guard state.started, !state.claimed, state.points < q.count else { return }
    if let object {
      guard !state.objects.contains(object) else { return }
      profile.log.quests[i].objects.insert(object)
    }
    profile.log.quests[i].points += 1
    say(complete(q) ? tr("Întoarce-te la ", "Return to ") + q.npc : q.title + "   •   " + status(q))
    sound(.coin)
    save()
  }
  func questKill(_ enemy: Foe) {
    if World.index(enemy.home) == 0 { advance(2) }
    if enemy.kind == .drake { advance(3) }
    if enemy.kind == .shade { advance(7) }
  }
  func resetRace() {
    timer = 0
    nextArch = 0
    if profile.log.quests[5].points < 5 { profile.log.quests[5].points = 0 }
  }
  func questsTick(_ dt: Float) {
    if let pin, length(pin - pos) < 2.3 { self.pin = nil }
    for z in 0..<6 where !profile.log.shrines.contains(z) && length(pos - Quest.shrine(z)) < 6.5 {
      profile.log.shrines.insert(z)
      sound(.reveal)
      say(
        tr(
          "Portal activat   •   Călătorie rapidă pe hartă",
          "Portal activated   •   Fast travel on the map"))
      save()
    }
    for id in [0, 4] where profile.log.quests[id].started && !complete(Quest.all[id]) {
      for (i, p) in Quest.all[id].spots.enumerated() where length(pos - p) < 2.2 { advance(id, i) }
    }
    if profile.log.quests[5].started && !complete(Quest.all[5]) {
      if timer > 0 {
        timer -= dt
        if timer <= 0 {
          resetRace()
          say(
            tr(
              "Timp expirat. Reia cursa la prima poartă.", "Time's up. Try again at the first gate."
            ))
          save()
          return
        }
      }
      if nextArch < 5 && length(Quest.all[5].spots[nextArch] - pos) < 2.55 {
        if nextArch == 0 { timer = 30 }
        nextArch += 1
        advance(5)
        if nextArch == 5 { timer = 0 }
      }
    }
  }
  func travel(_ zone: Int) {
    guard mode == .map, !challenge, profile.log.shrines.contains(zone) else { return }
    retry()
    pos = Quest.shrine(zone) + World.axis(zone) * 2.6
    cam = Float(zone) * pi / 3
    facing = cam
    safe = 3
    say(tr("Portal   •   3 secunde de protecție", "Portal   •   3 seconds of protection"))
    sound(.reveal)
  }
}
