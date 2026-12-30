import Foundation
import simd

enum Pick: Int, Codable, CaseIterable {
  case iron, copper, moon, cinder, storm, eclipse, tiger
  var i: Int { rawValue }
  var name: String {
    [
      tr("Fier", "Iron"), tr("Bronz regal", "Royal Bronze"), tr("Lună", "Moonstone"),
      tr("Jar aprins", "Cinderfang"), tr("Furtună", "Tempest"), tr("Eclipsă", "Eclipse"),
      tr("Colțul Tigrului", "Tigerfang"),
    ][i]
  }
  var cost: Int { [0, 12500, 55000, 145000, 320000, 650000, 1_200_000][i] }
  var damage: Int { [225, 320, 445, 580, 740, 910, 1150][i] }
  var period: Float { [0.54, 0.51, 0.48, 0.46, 0.43, 0.40, 0.37][i] }
  var color: Int { [0xb0d3e5, 0xff9262, 0x7ef4ff, 0xff583b, 0xb987ff, 0x41ffba, 0xffb134][i] }
}
enum Mineral: Int, CaseIterable, Codable {
  case jade, ember, azure, stone, copper, iron, quartz, goldOre, opal, paw
  var i: Int { rawValue }
  var title: String {
    if let o = Ore(rawValue: i) { return o.title }
    return [
      tr("Piatră", "Stone"), tr("Cupru", "Copper"), tr("Fier", "Iron"), tr("Cuarț", "Quartz"),
      tr("Aur", "Gold"), tr("Opal", "Opal"),
      tr("Statueta Laba Tigrului", "Tiger’s Paw Crystal Statue"),
    ][i - 3]
  }
  var color: Int {
    [
      0x42ffc0, 0xff7933, 0x5cceff, 0xb4bbd1, 0xf59c73, 0xd2eaff, 0xffc3e1, 0xffcf48, 0xc095ff,
      0xff9c2d,
    ][i]
  }
  var price: Int { [2000, 2350, 2750, 55, 150, 320, 650, 1400, 6500, 0][i] }
  // One independent draw per fragment. The core ore is guaranteed.
  var weight: Int { [300, 230, 160, 5000, 1800, 1300, 700, 400, 100, 10][i] }
  static func draw(_ roll: Int) -> Mineral {
    var n = roll
    for m in allCases {
      if n < m.weight { return m }
      n -= m.weight
    }
    return .stone
  }
}
extension Vein {
  var size: Int {
    // Small deposits at the first galleries and entrance. Both lagoons have titan veins.
    [0, 1, 0, 2, 0, 3, 1, 3, 1, 3, 2, 3, 0, 0, 1, 1, 2, 2, 3, 3, 2, 2, 3, 3][id]
  }
  var capacity: Int { [10000, 25000, 50000, 80000][size] }
  var scale: Float { [0.90, 1.08, 1.29, 1.54][size] }
  var grade: String {
    [tr("Mic", "Small"), tr("Mediu", "Medium"), tr("Mare", "Large"), tr("Titan", "Titan")][size]
  }
  var coreCount: Int { [1, 2, 4, 7][size] }
  var reach: Float { 2.05 + scale * 1.17 }
}
struct MineLedger: Codable {
  var picks: Set<Pick> = [.iron]
  var selected: Pick = .iron
  var extra = [Int](repeating: 0, count: 7)
  var imbued = Set<Int>()
  var progress = -1, count = 0, marks = Set<Int>()
  var broken = 0
  var damage = [Int: Int]()
  var ready = [Int: Double]()
  var valid: Bool {
    picks.contains(.iron) && picks.contains(selected) && extra.count == 7
      && extra.allSatisfy { $0 >= 0 && $0 < Int.max / 4 }
      && (-1...TigerTrial.steps.count).contains(progress)
      && count >= 0 && count < 10_000_000 && broken >= 0 && broken < Int.max / 4
      && (!picks.contains(.tiger) || progress == TigerTrial.steps.count)
      && imbued.allSatisfy { Weapon(rawValue: $0) != nil }
      && damage.allSatisfy {
        (0..<Vein.total).contains($0.key) && $0.value >= 0 && $0.value < Vein(id: $0.key).capacity
      } && ready.allSatisfy { (0..<Vein.total).contains($0.key) && $0.value.isFinite }
  }
}
extension Profile {
  var mine: MineLedger {
    get { mining121 ?? MineLedger() }
    set { mining121 = newValue }
  }
  var pick: Pick { mine.selected }
  var tigerBonus: Float { mine.imbued.contains(weapon.i) ? 1.5 : 1 }
  func units(_ m: Mineral) -> Int { m.i < 3 ? stock[m.i] : mine.extra[m.i - 3] }
  mutating func addOre(_ m: Mineral, _ n: Int) {
    if m.i < 3 { stock[m.i] += n } else { mine.extra[m.i - 3] += n }
  }
}
struct Extraction {
  let vein: Vein, period: Float
  var elapsed: Float = 0
  var struck = false
  var stroke: Float { min(1, elapsed / period) }
  static let impact: Float = 0.57
}
struct MineState {
  var focus: Float = 0
  var equipped = false, queued: Float = 0, impact: Float = 0, lastHit: Int?, lastDamage = 0
  var haul = [Mineral: Int](), display: Float = 0
  var tab = 0, row = 0, message = "", confirm: Int?
  var swing = 0, response: Float = 0
  var dirty = false, saveTimer: Float = 0
}
enum Smithy {
  static let forge = V2(14.6, 1.25)
  static let hidden = Domain.needle.position + V2(108, 0)
  static var name: String { tr("Forja Tigrului", "Tiger Forgery") }
  static var master: String { tr("Maestrul Rai", "Master Rai") }
}
extension Arena {
  var holdingPick: Bool {
    digging.equipped && !transformed && !flight && !swimming && !challenge && realm == nil
  }
  var nearForge: Bool { atHome && bodyLift < 2 && length(pos - Smithy.forge) < 4.7 }
  var nearRai: Bool {
    surface && land == .solar && bodyLift < 2 && length(pos - Smithy.hidden) < 4.3
  }
  var workshopPrompt: String? {
    if nearForge { return Smithy.name }
    if nearRai { return Smithy.master }
    return nil
  }
  func rockLife(_ v: Vein) -> Int {
    oreCooldown[v.id] > 0 ? 0 : v.capacity - (profile.mining121?.damage[v.id] ?? 0)
  }
  func reloadRocks() {
    digging = MineState()
    extraction = nil
    let now = Date().timeIntervalSince1970
    oreCooldown = (0..<Vein.total).map { clamp(Float((profile.mine.ready[$0] ?? 0) - now), 0, 36) }
  }
  func stowPick() {
    digging.equipped = false
    digging.queued = 0
    extraction = nil
    mouse = false
    attackTap = false
    if digging.dirty {
      save()
      digging.dirty = false
    }
  }
  func togglePick() {
    if digging.equipped {
      stowPick()
      sound(.choose)
      return
    }
    guard !transformed && !flight && !swimming && !motion.jumping else {
      say(tr("Revino pe sol în forma normală.", "Land and return to normal form."))
      return
    }
    mouse = false
    attackTap = false
    pendingStrike = nil
    cast = 0
    combo = 0
    digging.equipped = true
    digging.queued = 0
    sound(.choose)
  }
  func miningTick(_ dt: Float) {
    let goal: Float =
      holdingPick && nearestVein != nil && length_squared(walk()) == 0 && !motion.jumping
        && dash <= 0 ? 1 : 0
    digging.focus += (goal - digging.focus) * (1 - exp(-9 * dt))
    digging.impact = max(0, digging.impact - dt)
    digging.display = max(0, digging.display - dt)
    digging.response = max(0, digging.response - dt)
    digging.saveTimer -= dt
    if digging.dirty && digging.saveTimer <= 0 {
      save()
      digging.dirty = false
      digging.saveTimer = 1.5
    }
    for id in oreCooldown.indices where oreCooldown[id] > 0 {
      oreCooldown[id] = max(0, oreCooldown[id] - dt)
      if oreCooldown[id] == 0 { profile.mine.ready[id] = nil }
    }
    guard digging.equipped else { return }
    if !holdingPick {
      stowPick()
      return
    }
    if inTown {
      stowPick()
      return
    }
    let trigger = attackTap || mouse || keys.contains(attackKey)
    if attackTap { digging.queued = 0.22 }
    if dash > 0 || motion.jumping || motion.slide > 0 || length_squared(walk()) > 0 {
      extraction = nil
      digging.queued = 0
      return
    }
    if extraction == nil && (trigger || digging.queued > 0) {
      guard let v = nearestVein, rockLife(v) > 0 else {
        if attackTap { say(tr("Apropie-te de un filon activ.", "Move closer to a live deposit.")) }
        digging.queued = 0
        return
      }
      digging.swing += 1
      extraction = Extraction(vein: v, period: profile.pick.period)
      digging.queued = 0
      playerVelocity = .zero
      sound(.heave)
    }
    digging.queued = max(0, digging.queued - dt)
    guard var action = extraction else { return }
    let v = action.vein
    guard length(v.pos - pos) < v.reach else {
      extraction = nil
      return
    }
    facing = yaw(v.pos - pos)
    if opts.follow && !locked && manual <= 0 { cam = turn(cam, facing, 1 - exp(-5 * dt)) }
    action.elapsed += dt
    if !action.struck && action.stroke >= Extraction.impact {
      action.struck = true
      strikeRock(v)
    }
    extraction = action.stroke < 1 ? action : nil
  }
  private func strikeRock(_ v: Vein) {
    let life = rockLife(v)
    guard life > 0 else { return }
    let hit = min(life, profile.pick.damage)
    digging.lastDamage = hit
    digging.lastHit = v.id
    digging.impact = 0.25
    let contact = xyz(v.pos - unit(v.pos - pos) * v.scale * 0.74, 1.03)
    spray(contact, v.mineral.color, 9, 3.6)
    spray(contact, 0xffce70, 6, 4.8)
    sound(.chisel)
    if hit < life {
      profile.mine.damage[v.id] = v.capacity - life + hit
      digging.dirty = true
      return
    }
    profile.mine.damage[v.id] = nil
    oreCooldown[v.id] = 36
    profile.mine.ready[v.id] = Date().timeIntervalSince1970 + 36
    profile.mine.broken += 1
    var drops = [Mineral(rawValue: v.mineral.i)!: v.coreCount]
    for _ in 0..<Int.random(in: 8...10) {
      drops[Mineral.draw(Int.random(in: 0..<10000)), default: 0] += 1
    }
    for (type, n) in drops { profile.addOre(type, n) }
    digging.haul = drops
    digging.display = 5
    digging.dirty = false
    if inCave {
      caveSelection = nil
    } else if minedTarget?.zone == v.zone {
      let other = Vein.all[v.id ^ 1]
      pin = oreCooldown[other.id] <= 0 ? other.pos : nil
    }
    spray(xyz(v.pos, 1.3), v.mineral.color, 44, 7.5)
    rings.append(Pulse(pos: v.pos, radius: 2.7 * v.scale, color: v.mineral.color))
    sound(.fracture)
    if drops[.paw] != nil { sound(.reveal) }
    advanceTiger(.rock(v))
    save()
  }
}

extension Arena {
  var displayedPicks: [Pick] {
    if nearRai { return [.tiger] }
    return Pick.allCases.filter { $0 != .tiger || profile.mine.picks.contains(.tiger) }
  }
  var shopMinerals: [Mineral] {
    [.stone, .copper, .iron, .quartz, .goldOre, .jade, .ember, .azure, .opal, .paw]
  }
  var workRows: Int { [displayedPicks.count, 10, 1, 1][digging.tab] }
  func showTools(_ tab: Int) {
    change(.workshop)
    digging.tab = tab
    digging.row = tab == 0 ? (displayedPicks.firstIndex(of: profile.pick) ?? 0) : 0
    digging.message = ""
    digging.confirm = nil
    sound(.choose)
  }
  func workshopKey(_ k: UInt16) -> Bool {
    if mode == .workshop {
      if k == 53 || k == 43 {
        change(.battle)
        return true
      }
      if k == 34 {
        retry()
        return true
      }
      if k == 48 || k == 124 || k == 123 || (610...613).contains(k) {
        showTools(k >= 610 ? Int(k - 610) : (digging.tab + (k == 123 ? 3 : 1)) % 4)
      } else if k == 36 || (k == 0 && digging.tab == 1) {
        performTrade(all: k == 0)
      } else if k == 125 || k == 126 || numberKeys.contains(k) {
        let n =
          numberKeys.firstIndex(of: k) ?? ((digging.row + (k == 125 ? 1 : workRows - 1)) % workRows)
        if n < workRows {
          digging.row = n
          digging.confirm = nil
          digging.message = ""
          sound(.choose)
        }
      }
      return true
    }
    guard playing else { return false }
    if k == 43 && !challenge {
      showTools(nearRai ? 3 : (digging.equipped ? 1 : 0))
      return true
    }
    if k == 36 {
      if nearRai {
        showTools(profile.mine.progress == 21 ? 0 : 3)
        return true
      }
      if nearForge {
        showTools(0)
        return true
      }
      if tigerSeal {
        advanceTiger(.seal(land.i))
        save()
        sound(.reveal)
        say(tigerCount)
        return true
      }
      if nearestVein != nil && !holdingPick {
        togglePick()
        return true
      }
    }
    if k == 11 && !challenge && realm == nil && (!inTown || digging.equipped) {
      togglePick()
      return true
    }
    if digging.equipped
      && ([UInt16(21), 22, 23, 3, 34].contains(k) || skillKeys.contains(k) || inTown
        || k == 36 && (nearDoor != nil || caveExit || caveDoor))
    {
      stowPick()
    }
    return false
  }
  private func performTrade(all: Bool) {
    let ledger = profile.mine
    func fail(_ s: String) {
      digging.message = s
      digging.confirm = nil
      sound(.hurt)
    }
    func confirm(_ id: Int) -> Bool {
      if digging.confirm == id {
        digging.confirm = nil
        return true
      }
      digging.confirm = id
      digging.message = tr("Apasă din nou pentru a confirma.", "Press again to confirm.")
      sound(.choose)
      return false
    }
    let atForge = tr(
      "Mergi la Forja Tigrului, la est în satul Kitsu.",
      "Visit the Tiger Forgery on the east side of Kitsu Village.")
    switch digging.tab {
    case 0:
      let p = displayedPicks[digging.row]
      if !ledger.picks.contains(p) {
        if p == .tiger {
          guard nearRai && ledger.progress == 21 else {
            fail(tr("Termină cele 21 de probe.", "Complete all 21 trials."))
            return
          }
        } else if !nearForge {
          fail(atForge)
          return
        }
        guard profile.money >= p.cost else {
          fail(tr("Nu ai destui bani.", "Insufficient coins."))
          return
        }
        guard confirm(100 + p.i) else { return }
        profile.money -= p.cost
        profile.mine.picks.insert(p)
      }
      profile.mine.selected = p
      digging.message = tr("Echipat", "Equipped") + "   ·   " + p.name
    case 1:
      guard nearForge else {
        fail(atForge)
        return
      }
      let item = shopMinerals[digging.row]
      guard item != .paw else {
        fail(tr("Păstrează statueta pentru arme.", "Use the statue on the Imbue tab."))
        return
      }
      let n = all ? profile.units(item) : 1
      guard n > 0 && profile.units(item) >= n else {
        fail(tr("Stoc gol.", "None in your bag."))
        return
      }
      if all && !confirm(200 + item.i) { return }
      let price = n * item.price
      profile.addOre(item, -n)
      profile.money += price
      advanceTiger(.sale(price))
      digging.message = item.title + "   × \(n)    +\(price)"
    case 2:
      guard nearForge else {
        fail(atForge)
        return
      }
      let w = profile.weapon
      guard !ledger.imbued.contains(w.i) else {
        fail(tr("Arma are deja efectul.", "Already imbued."))
        return
      }
      guard profile.units(.paw) > 0 else {
        fail(tr("Îți lipsește statueta.", "No Tiger’s Paw statue in your bag."))
        return
      }
      guard confirm(300 + w.i) else { return }
      profile.addOre(.paw, -1)
      profile.mine.imbued.insert(w.i)
      digging.message = w.name + "   +50% / +50%"
    default:
      if ledger.progress < 0 {
        guard nearRai else {
          fail(tigerText)
          return
        }
        profile.mine.progress = 0
        digging.message = tr("Proba 1 a început.", "Trial 1 started.")
      } else if ledger.progress == 21 {
        guard nearRai else {
          fail(tigerText)
          return
        }
        showTools(0)
        return
      } else if let s = tigerStep, case .tribute(let m) = s.goal {
        guard nearForge else {
          fail(atForge)
          return
        }
        guard profile.units(m) >= s.total else {
          fail(tr("Mai caută minereu.", "Gather the missing minerals."))
          return
        }
        guard confirm(400 + ledger.progress) else { return }
        profile.addOre(m, -s.total)
        advanceTiger(.offering(m))
        digging.message = tr("Livrare acceptată.", "Delivery accepted.")
      } else {
        change(.battle)
        return
      }
    }
    save()
    sound(.reveal)
  }
}

// Both hands and the handle share this pose. The fast downswing reaches
// the seam on the same frame the rock takes damage.
struct PickPose {
  let grip: V3, axis: V3, edge: V3, wind: Float, strike: Float
  init(_ time: Float, _ side: Float, _ breath: Float = 0) {
    let windUp = easeStroke(time / 0.34)
    let down = easeStroke((time - 0.34) / (Extraction.impact - 0.34))
    let settle = easeStroke((time - 0.62) / 0.38)
    wind = windUp * (1 - down)
    strike = down * (1 - settle)
    let bounce =
      sin(18 * (time - Extraction.impact)) * max(0, 1 - (time - Extraction.impact) * 3.5) * down
    let angle: Float = 0.70 - 1.38 * wind + 0.53 * strike - 0.13 * bounce
    let lateral: Float = -0.24 + (0.24 + 0.17 * side) * strike - 0.34 * wind
    grip = V3(
      lateral, 0.94 + 0.43 * wind - 0.025 * strike + breath, 0.53 - 0.3 * wind + 0.24 * strike)
    axis = normalize(V3(-0.24 - 0.18 * wind + 0.26 * strike, cos(angle), sin(angle)))
    edge = V3(0, -sin(angle), cos(angle))
  }
  var head: V3 { grip + axis * 1.25 }
  var tip: V3 { head + edge * 0.68 - axis * 0.18 }
}
extension Arena {
  var pickSide: Float { digging.swing.isMultiple(of: 2) ? 1 : -1 }
  var pickPose: PickPose { PickPose(extraction?.stroke ?? 0, pickSide, 0.02 * sin(t * 4)) }
}
