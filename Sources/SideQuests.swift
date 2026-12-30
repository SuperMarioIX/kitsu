import Foundation
import simd

struct SideLog: Codable {
  var accepted = Set<Int>(), finished = Set<Int>()
  var counts = [Int: Int]()
  var discovered = Set<Int>(), plundered = Set<Int>()
}
extension Profile {
  var voyagesLog: SideLog {
    get { voyages ?? SideLog() }
    set { voyages = newValue }
  }
}

enum TrailAction { case use, swim, race, hunt, jump, slide, dash }
struct Errand {
  let title: String, hint: String
  let action: TrailAction
  let points: [V2]
  var total: Int { action == .hunt ? 4 : points.count }
  init(_ name: String, _ hint: String, _ spots: [V2], _ action: TrailAction = .use) {
    title = name
    self.hint = hint
    points = spots
    self.action = action
  }
}

extension Domain {
  var harbor: V2 { V2(rim(V2(1, 0)) - 25, 0) }
  var guides: [V2] { [V2(-141, -253), harbor, V2(44, 296), Self.haven + V2(0, -5)] }
  static let shrines = [V2(286, 80), V2(-175, 290), V2(-341, -139)]
  static let trailColors = [0xffc153, 0x58ecff, 0xa6ef78, 0xff91ba]
  var guidesByName: [String] {
    [
      ["Ren", "Mio", "Jin", "Sora"], ["Iro", "Omi", "Raku", "Nami"],
      ["Ari", "Devi", "Kiran", "Tala"],
    ][i]
  }
  func vaultName(_ n: Int) -> String {
    [
      tr("Sanctuarul Mareelor", "Tide Sanctuary"), tr("Livada de Jad", "Jade Orchard"),
      tr("Bolta Astrală", "Astral Vault"),
    ][n]
  }
  var patrols: [V2] {
    [
      harbor + V2(-42, 12), V2(123, 259), V2(128, -246), V2(-224, 221), V2(-285, 127), V2(315, 154),
      V2(-312, 8), V2(316, -116),
    ]
  }
  func job(_ n: Int) -> Errand {
    let v = Self.haven
    let h = harbor
    switch n {
    case 0:
      return Errand(
        tr("Felinarul din ceață", "Lanterns in the mist"),
        tr(
          "Aprinde trei felinare spre trecătoare.",
          "Light the three lanterns leading into the pass."),
        [V2(-177, -278), V2(-229, -278), v + V2(17, 0)])
    case 1:
      return Errand(
        tr("Curierul crestei", "Ridge runner"),
        tr(
          "Treci pe jos prin porți în 18 s.", "Run through all four gates in 18 s. Stay grounded."),
        [V2(-125, -257), V2(-85, -259), V2(-49, -262), V2(-5, -271)], .race)
    case 2:
      return Errand(
        tr("Poșta de munte", "Mountain post"),
        tr(
          "Ia scrisoarea din turn și du-o în sat.",
          "Fetch the letter at the spire, then deliver it in the village."),
        [Self.needle.position, v + V2(-7, -3)])
    case 3:
      return Errand(
        tr("Dincolo de valuri", "Beyond the breakers"),
        tr("Înoată până la cele trei geamanduri.", "Swim to all three buoys beyond the beach."),
        [h + V2(48, 0), h + V2(78, 12), h + V2(104, -6)], .swim)
    case 4:
      return Errand(
        tr("Umbre pe dig", "Breakwater bandits"),
        tr("Învinge patru atacatori lângă port.", "Defeat four raiders in the harbor camp."),
        [patrols[0]], .hunt)
    case 5:
      return Errand(
        tr("Semnalul farului", "Lighthouse signal"),
        tr("Folosește trei oglinzi de pe coastă.", "Turn three mirrors to guide the beacon home."),
        [h + V2(-4, -16), h + V2(-8, 18), h + V2(-13, -7)])
    case 6:
      return Errand(
        tr("Grădina de ambră", "Amber garden"),
        tr("Culege trei flori aurii.", "Gather three golden blossoms in the valley."),
        [V2(18, 310), V2(-23, 279), V2(-41, 315)])
    case 7:
      return Errand(
        tr("Salt printre nori", "Cloud steps"),
        tr("Sari prin cele trei inele înălțate.", "Jump through the three floating hoops."),
        [V2(53, 293), V2(71, 285), V2(89, 277)], .jump)
    case 8:
      return Errand(
        tr("Straja livezii", "Orchard sentries"),
        tr("Învinge patru paznici din tabăra de est.", "Defeat four sentries at the eastern camp."),
        [patrols[1]], .hunt)
    case 9:
      return Errand(
        tr("Tunelul vulpii", "Fox tunnel"),
        tr("Alunecă pe sub cele trei arcade.", "Slide under the three low arches in the pass."),
        [v + V2(21, 0), v + V2(38, 0), v + V2(55, 0)], .slide)
    case 10:
      return Errand(
        tr("Urmele fulgerului", "Lightning trail"),
        tr(
          "Folosește Shift prin porțile de chihlimbar.",
          "Dash through three amber gates using Shift."),
        [v + V2(0, 9), v + V2(0, 23), v + V2(0, 38)], .dash)
    default:
      return Errand(
        tr("Harta stelelor", "The star chart"),
        tr(
          "Citește stelele de pe cele două culmi.", "Read the two summit stones and seal the chart."
        ),
        [v + V2(0, -87), v + V2(-87, 0), v + V2(6, -3)])
    }
  }
}
extension Arena {
  func taskKey(_ n: Int) -> Int { land.i * 12 + n }
  func trailID(_ n: Int) -> Int { land.i * 4 + n }
  func met(_ i: Int) -> Bool { profile.voyagesLog.discovered.contains(trailID(i)) }
  func jobDone(_ n: Int) -> Bool { profile.voyagesLog.finished.contains(taskKey(n)) }
  func jobTaken(_ n: Int) -> Bool { profile.voyagesLog.accepted.contains(taskKey(n)) }
  func jobCount(_ n: Int) -> Int {
    let total = land.job(n).total
    let count = min(total, max(0, profile.voyagesLog.counts[taskKey(n)] ?? 0))
    if n == 1 && sprintTime <= 0 && count < total { return 0 }
    return count
  }
  func nextJob(_ person: Int) -> Int? {
    (person * 3..<person * 3 + 3).first { !jobDone($0) }
  }
  func openVault(_ n: Int) -> Bool { jobDone(5 + 3 * n) }
  func emptied(_ n: Int) -> Bool { profile.voyagesLog.plundered.contains(trailID(n)) }
  var tideBlessing: Bool { emptied(0) }
  func trailTarget(_ selection: Int) -> (V2, String) {
    if selection >= 4 && selection <= 6 {
      let id = selection - 4
      if openVault(id) { return (Domain.shrines[id], land.vaultName(id)) }
      return trailTarget(id + 1)
    }
    let i = min(3, max(0, selection))
    // The hidden village has no marker until it is reached. Ren's trail
    // through the saddle can be followed without a flight ability.
    if i == 3 && !met(3) { return trailTarget(0) }
    let home = (land.guides[i], land.guidesByName[i])
    guard let n = nextJob(i), jobTaken(n) else { return home }
    let job = land.job(n)
    let k = jobCount(n)
    if k >= job.total { return home }
    return (job.points[min(k, job.points.count - 1)], job.title + " \(k)/\(job.total)")
  }
  var outerLocation: String? {
    if voyage.offshore > 0 { return tr("Oceanul de Safir", "Sapphire Ocean") }
    if length(pos - Domain.haven) < 42 && (met(3) || bodyLift < 18) { return land.havenName }
    if length(pos - land.harbor) < 55 { return tr("Portul Vântului", "Windward Port") }
    for (j, p) in Domain.shrines.enumerated() where length(pos - p) < 23 && openVault(j) {
      return land.vaultName(j)
    }
    if let site = land.outposts.first(where: { length(pos - $0.center) < $0.kind.radius + 7 }) {
      return site.title + "   •   \(site.loot.count - remaining(site))/\(site.loot.count)"
    }
    if length(pos) < 224 { return nil }
    if length(pos - Domain.haven) < 155 { return tr("Munții de Ceață", "Mistveil Mountains") }
    if length(pos - Domain.needle.position) < 70 { return tr("Turnul Nordului", "North Spire") }
    if length(pos - Domain.volcano.position) < 94 { return tr("Vârful Purpuriu", "Crimson Peak") }
    if land.rim(pos) - length(pos) < 30 { return tr("Plaja de Argint", "Silver Strand") }
    return pos.y > 0 ? tr("Valea de Ambră", "Amber Vale") : tr("Codrul Nordului", "Northwood")
  }
  func passWards(_ candidate: V2) -> V2 {
    var p = candidate
    for (j, v) in Domain.shrines.enumerated() where length_squared(p - v) < 23 * 23 && !openVault(j)
    {
      let delta = p - v
      p = v + (delta == .zero ? V2(0, 1) : unit(delta)) * 23
    }
    if atHome && !dragon.airborne && abs(p.y-Jade.door.y)<9 && abs(p.x-Jade.door.x+4)<3 {
      p.x = Jade.door.x + (pos.x < Jade.door.x-4 ? -7 : -1)
    }
    if land == .solar && !dragon.airborne {
      let center=Smithy.hidden+V2(0.68,0)
      if length_squared(p-center)<2.6*2.6 {p=center+(p==center ? V2(-1,0):unit(p-center))*2.6}
    }
    let village = p - Domain.haven
    if !dragon.airborne && length_squared(village) < 35 * 35 {
      for h in Domain.cottages where length_squared(village - h) < 16 {
        let d = village - h
        return Domain.haven + h + (d == .zero ? V2(0, 1) : unit(d)) * 4
      }
    }
    return avoidBuildings(p)
  }
  var nearGuide: Int? {
    guard surface, bodyLift < 2.6 else { return nil }
    return land.guides.firstIndex { length(pos - $0) < 4 }
  }
  var nearCache: Int? {
    guard surface, bodyLift < 2.6 else { return nil }
    return Domain.shrines.indices.first {
      openVault($0) && !emptied($0) && length(pos - Domain.shrines[$0]) < 4.5
    }
  }
  func activeMarker(_ i: Int) -> (Int, Errand, V2)? {
    guard let n = nextJob(i), jobTaken(n) else { return nil }
    let job = land.job(n)
    let k = jobCount(n)
    guard k < job.total else { return nil }
    return (n, job, job.points[min(k, job.points.count - 1)])
  }
  var usableMarker: Int? {
    guard surface, bodyLift < 2.5 else { return nil }
    for i in 0..<4 {
      if let (n, job, p) = activeMarker(i), job.action == .use, length(p - pos) < 4 { return n }
    }
    return nil
  }
  var trailPrompt: String? {
    if let chest = nearbyChest { return tr("Deschide cufărul", "Open chest") + "   +\(chest.coins)" }
    if nearCache != nil { return tr("Deschide tezaurul", "Open treasure") }
    if let i = nearGuide { return land.guidesByName[i] + "  •  " + tr("Misiuni", "Side quests") }
    if let n = usableMarker { return land.job(n).title }
    return nil
  }
  func stepJob(_ n: Int) {
    guard jobTaken(n), !jobDone(n) else { return }
    let job = land.job(n)
    let k = jobCount(n) + 1
    if k > job.total { return }
    profile.voyagesLog.counts[taskKey(n)] = k
    if k == job.total {
      if n == 1 { sprintTime = 0 }
      say(tr("Revino la ", "Return to ") + land.guidesByName[n / 3])
      sound(.clear)
    } else {
      say(job.title + "   \(k) / \(job.total)")
      sound(.coin)
    }
    save()
  }
  func trailKill(_ foe: Foe) {
    guard surface, length_squared(foe.home) > 210 * 210 else { return }
    for n in [4, 8] where jobTaken(n) && !jobDone(n) {
      if length(foe.home - land.job(n).points[0]) < 15 { stepJob(n) }
    }
  }
  func trailTick(_ dt: Float) {
    if sprintTime > 0 {
      sprintTime = max(0, sprintTime - dt)
      if flight || length(pos) < 30 { sprintTime = 0 }
      if sprintTime <= 0 {
        profile.voyagesLog.counts[taskKey(1)] = 0
        say(tr("Reia cursa la prima poartă", "Restart at the first gate"))
        return
      }
    }
    if length_squared(pos) < 205 * 205 { return }
    for (i, p) in land.guides.enumerated()
    where length(pos - p) < (i == 3 ? 26 : 13) && bodyLift < 9 && !met(i) {
      profile.voyagesLog.discovered.insert(trailID(i))
      say(
        (i == 3 ? land.havenName : land.guidesByName[i])
          + tr("   •   M 9  Călătorie", "   •   M 9  Fast travel"))
      sound(.reveal)
      save()
    }
    for (i, v) in land.patrols.enumerated() where length(pos - v) < 66 {
      let present = monsters.contains { length_squared($0.home - v) < 225 }
      if present || respawns.contains(where: { length_squared($0.foe.home - v) < 225 }) { continue }
      let types: [Breed] = [.oni, .brute, .wolf, .wing]
      for j in 0..<4 { addFoe(types[(i + j) % 4], v + dir(Float(j) * pi / 2) * 7) }
    }
    for i in 0..<4 {
      guard let (n, job, p) = activeMarker(i), length(pos - p) < 3.8 else { continue }
      switch job.action {
      case .use, .hunt: continue
      case .swim: if !swimming { continue }
      case .race:
        if flight || dragonLift > 0 { continue }
        if jobCount(n) == 0 {
          profile.voyagesLog.counts[taskKey(n)] = 0
          sprintTime = 18
        }
      case .jump: if motion.height < 1.1 { continue }
      case .dash: if dash <= 0 || bodyLift > 2.5 { continue }
      case .slide: if motion.crouch < 0.5 { continue }
      }
      stepJob(n)
    }
  }
  func showTrails(_ row: Int) {
    localMap = false
    change(.map)
    trailPage = true
    trailSelection = min(6, max(0, row))
  }
  func questGold(_ n: Int) -> Int { (n % 3 + 1) * 900 * (land.i + 1) }
  func questPoints(_ n: Int) -> Int { 400 + (n % 3) * 300 + land.i * 200 }
  func chooseTrail() {
    let i = trailSelection
    if i >= 4 {
      followCourse(openVault(i - 4) ? i + 15 : i - 4 + 16)
      return
    }
    if i == 3 && !met(3) {
      followCourse(15)
      return
    }
    if nearGuide == i, let n = nextJob(i) {
      let job = land.job(n)
      if !jobTaken(n) {
        profile.voyagesLog.accepted.insert(taskKey(n))
        followCourse(15 + i)
        say(job.hint)
      } else if jobCount(n) == job.total {
        profile.voyagesLog.finished.insert(taskKey(n))
        profile.money += questGold(n)
        let unlock = n % 3 == 2 && i > 0
        followCourse(unlock ? 18 + i : 15 + i)
        questReward(questPoints(n), unlock ? land.vaultName(i - 1) : "+\(questGold(n))")
        sound(.reveal)
      } else {
        followCourse(15 + i)
        say(job.hint)
      }
      save()
    } else {
      followCourse(15 + i)
    }
  }
  @discardableResult func trailKey(_ k: UInt16) -> Bool {
    guard surface else { return false }
    if (mode == .map || mode == .journal || mode == .contracts) && k == 25 {
      if trailPage { trailPage = false } else { showTrails(outpostCourse == nil ? (course ?? 15) - 15 : 0) }
      return true
    }
    if mode == .map && trailPage {
      if k == 53 || k == 46 {
        change(.battle)
      } else if k == 48 {
        trailPage = false
      } else if let n = numberKeys.firstIndex(of: k), n < 7 {
        trailSelection = n
      } else if k == 125 || k == 124 {
        trailSelection = (trailSelection + 1) % 7
      } else if k == 126 || k == 123 {
        trailSelection = (trailSelection + 6) % 7
      } else if k == 36 {
        chooseTrail()
      } else if k == 3 && trailSelection < 4 && met(trailSelection) && sprintTime <= 0 {
        let i = trailSelection
        retry()
        pos = land.guides[i] + V2(0, 2.8)
        safe = 3
        followCourse(15 + i)
        say(land.guidesByName[i])
      } else if k == 51 {
        course = nil
        change(.battle)
      } else if k == 34 {
        retry()
      }
      return true
    }
    if playing && k == 36 {
      if let i = nearCache {
        profile.voyagesLog.plundered.insert(trailID(i))
        profile.money += 8000
        questReward(1500, "+8000")
        course = nil
        save()
        sound(.reveal)
        return true
      }
      if let i = nearGuide {
        if !met(i) {
          profile.voyagesLog.discovered.insert(trailID(i))
          save()
        }
        showTrails(i)
        return true
      }
      if let n = usableMarker {
        stepJob(n)
        return true
      }
    }
    return false
  }
}
extension Domain {
  static let cottages = [V2(-15, -12), V2(-16, 4), V2(-9, 16), V2(9, 16), V2(14, -14), V2(0, -23)]
}
