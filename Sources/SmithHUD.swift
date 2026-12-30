import AppKit
import simd

extension Layout {
  func smithTab(_ i: Int) -> Rect {
    Rect(x: mid - 551 + D(i) * 234, y: h / 2 - 263, width: 222, height: 46)
  }
  var smithClose: Rect { Rect(x: mid + 392, y: h / 2 - 263, width: 159, height: 46) }
  func smithRow(_ i: Int) -> Rect {
    Rect(x: mid - 30, y: h / 2 - 192 + D(i) * 40, width: 581, height: 36)
  }
  var smithAction: Rect { Rect(x: mid - 30, y: h / 2 + 253, width: 350, height: 61) }
  var smithAll: Rect { Rect(x: mid + 337, y: h / 2 + 253, width: 214, height: 61) }
}
extension Canvas {
  func paw(_ x: D, _ y: D, _ size: D) {
    local(x, y, size / 100) {
      for j in 0..<4 {
        let f = D(j) - 1.5
        local(f * 39, -51 + f * f * 12, 1, f * 0.24) {
          poly([-14, -11, -5, -23, 8, -18, 15, 4, 8, 18, -7, 19, -16, 6], 0xe87529)
          poly([-14, -11, -5, -23, 8, -18, 3, 0, -16, 6], 0xffdc81)
          poly([3, 0, 8, -18, 15, 4, 8, 18], gold)
        }
      }
      poly([-69, 41, -24, -11, 0, -18, 24, -11, 69, 41, 56, 65, 0, 55, -56, 65], 0xd84b21)
      poly([-69, 41, -24, -11, 0, -18, -22, 24], 0xffbd3b)
      poly([-22, 24, 0, -18, 24, -11, 69, 41, 0, 48], 0xff852b)
      poly([-22, 24, 0, -18, 24, -11, 0, 24], 0xffeb96)
      poly([-69, 41, -22, 24, 0, 48, -56, 65], 0xfa782a)
      line([-69, 41, -24, -11, 0, -18, 24, -11, 69, 41], cream, 2)
      star(-39, 6, 13, ivory)
    }
  }
  func minerPick(_ p: Pick, _ x: D, _ y: D, _ size: D) {
    let c = p.color
    local(x, y, size / 100, 0.66) {
      rect(-10, -76, 20, 188, 0x221927, 5)
      rect(-7, -76, 14, 181, 0x9a5335, 4)
      rect(-3, -63, 5, 144, c, 1)
      for j in 0..<7 { rect(-9, 36 + D(j) * 9, 18, 7, 0x3d2c39, 1) }
      for d: D in [-68, -49, 28, 100] { rect(-12, d, 24, 7, gold, 3) }
      for d: D in [-1, 1] {
        poly(
          [0, -86, 50 * d, -85, 87 * d, -68, 112 * d, -33, 80 * d, -48, 37 * d, -54, 0, -53],
          0x334562)
        poly([0, -87, 50 * d, -84, 87 * d, -68, 112 * d, -33, 74 * d, -61, 18 * d, -63], c)
        poly([0, -87, 50 * d, -84, 87 * d, -68, 48 * d, -76, 0, -74], ivory)
        poly([41 * d, -55, 87 * d, -68, 112 * d, -33, 77 * d, -56], c, 0.68)
        if p.i >= 2 { poly([26 * d, -65, 48 * d, -69, 62 * d, -29], c) }
        if p.i >= 4 { poly([18 * d, -79, 55 * d, -113, 44 * d, -80], gold) }
        if p == .tiger {
          for k in 0...2 {
            let r = D(k) * 12
            poly([(45 + r) * d, -71, (63 + r) * d, -68, (73 + r) * d, -98 + r], 0xff8721)
          }
        }
      }
      diamond(0, -71, 30, gold)
      diamond(0, -71, 23, ink)
      diamond(0, -71, 14, c)
      star(-4, -75, 9, ivory)
    }
  }
  func specimen(_ m: Mineral, _ x: D, _ y: D, _ size: D) {
    if m == .paw {
      paw(x, y, size)
      return
    }
    local(x, y, size / 100) {
      poly([-79, 33, -55, -43, 9, -87, 68, -50, 79, 27, 18, 78, -50, 66], m.color)
      poly([-79, 33, -55, -43, 2, -13, -22, 40], ink, 0.28)
      poly([2, -13, 68, -50, 79, 27, -22, 40], ink, 0.46)
      poly([-22, 40, 79, 27, 18, 78, -50, 66], ink, 0.61)
      poly([-55, -43, 9, -87, 2, -13], ivory, 0.63)
      poly([9, -87, 68, -50, 2, -13], ivory, 0.13)
      line([-79, 33, -22, 40, 2, -13, 68, -50], cream, 2, 0.7)
      star(-48, -42, 13, ivory)
    }
  }
}
extension HUD {
  func miningOverlay() {
    let d = g.digging
    let p = g.profile.pick
    if g.holdingPick {
      let r = l.combatStyle
      a.rect(r.minX, r.minY, r.width, r.height, ink, 11, 0.96)
      key("B", r.minX + 23, r.midY)
      a.fit(
        p.name + "   ·   " + String(p.damage), r.minX + 48, r.midY - 8, 214, 16, p.color, heavy, 0)
      a.text(
        tr("Ține click   /   ,   Inventar", "Hold click   /   ,   Bag"), r.minX + 48, r.midY + 10,
        13, ivory, bold, 0)
      if let v = g.nearestVein {
        let life = g.rockLife(v)
        let y: D = g.trackedPoint == nil ? 134 : 164
        let c = v.mineral.color
        let ratio = D(life) / D(v.capacity)
        a.rect(mid - 207, y - 33, 414, 68, ink, 15, 0.96)
        a.oreSymbol(v.mineral, mid - 177, y - 5, 15)
        a.fit(v.grade + " " + v.mineral.title, mid - 151, y - 10, 157, 18, ivory, heavy, 0)
        let number =
          life > 0
          ? "\(life) / \(v.capacity) HP"
          : tr("Revine în ", "Respawn in ") + String(Int(ceil(g.oreCooldown[v.id]))) + "s"
        a.fit(number, mid + 183, y - 10, 179, 16, c, heavy, 1)
        a.rect(mid - 182, y + 10, 364, 10, 0x394058, 5)
        if ratio > 0 { a.rect(mid - 182, y + 10, max(4, 364 * ratio), 10, c, 5) }
        if d.lastHit == v.id && d.impact > 0 {
          let t = D(d.impact) * 4
          a.text(
            "−" + String(d.lastDamage), mid + 82, y + 59 + 20 * t, 25, gold, heavy, 0.5,
            min(1, t * 3))
        }
      }
    }
    if d.display > 0 && !d.haul.isEmpty {
      let rows = Mineral.allCases.reversed().filter { d.haul[$0] != nil }
      let x = w - 271
      let y: D = 405
      let n = D((rows.count + 1) / 2)
      a.rect(x, y, 244, 46 + n * 30, ink, 14, 0.95)
      a.fit(
        d.haul[.paw] != nil ? Mineral.paw.title : tr("MINEREURI", "MINING HAUL"), x + 122, y + 20,
        218, 15, gold, heavy)
      for (i, m) in rows.enumerated() {
        let u = x + 21 + D(i % 2) * 116
        let v = y + 51 + D(i / 2) * 30
        a.specimen(m, u, v, 11)
        a.fit(
          (m == .paw ? tr("Labă", "Paw") : m.title) + " ×" + String(d.haul[m] ?? 0), u + 15, v, 83,
          14, m.color, bold, 0)
      }
    }
    if d.response > 0 && !g.holdingPick {
      a.rect(mid - 251, 186, 502, 53, ink, 14, 0.95)
      a.text(
        tr("PROBĂ TERMINATĂ", "TRIAL COMPLETE") + "    \(g.profile.mine.progress)/21", mid, 201, 15,
        gold, heavy)
      a.fit(g.tigerText, mid, 222, 465, 15, ivory, bold)
    }
  }
  func smithPanel() {
    let tab = g.digging.tab
    let row = g.digging.row
    let bag = g.profile.mine
    let x = mid - 299
    let y = h / 2
    let u = mid + 260
    let c = tab == 0 ? g.displayedPicks[row].color : tab == 1 ? g.shopMinerals[row].color : gold
    a.gradient(Rect(x: 0, y: 0, width: w, height: h), [0x101629, 0x241d34, 0x0d1121])
    a.glow(x, y, 452, c, 0.19)
    a.text(g.nearRai ? Smithy.master : Smithy.name, mid - 551, y - 310, 37, ivory, titleFont, 0)
    money()
    let tabs = [
      tr("Târnăcoape", "Pickaxes"), tr("Inventar", "Minerals"), tr("Infuzie", "Imbue"),
      tr("Probe", "Trials") + "  \(max(0,bag.progress))/21",
    ]
    for j in 0..<4 {
      let r = l.smithTab(j)
      a.rect(
        r.minX, r.minY, r.width, r.height, j == tab ? gold : 0x424760, 10,
        j == tab || over(r) ? 1 : 0.46)
      a.text(tabs[j], r.midX, r.midY, 19, j == tab ? ink : ivory, heavy)
    }
    outlineButton(l.smithClose, tr("Ieși", "Exit"), "Esc", cream)
    for r: D in [132, 148, 169] { a.circle(x, y - 20, r, c, r == 148 ? 2 : 1, 0.28) }
    for j in 0..<16 {
      let t = D(j) * D.pi / 8
      a.diamond(x + 169 * sin(t), y - 20 + 169 * cos(t), j % 4 == 0 ? 7 : 3, c)
    }
    a.glow(x, y - 36, 168, c, 0.21)
    var title = ""
    var subtitle = ""
    var action = ""
    var hint = ""
    if tab < 2 {
      for i in 0..<g.workRows {
        let r = l.smithRow(i)
        let active = i == row
        let tint = tab == 0 ? g.displayedPicks[i].color : g.shopMinerals[i].color
        a.rect(
          r.minX, r.minY, r.width, r.height, active ? tint : 0x434b69, 8,
          active || over(r) ? 0.35 : 0.25)
        if active { a.rect(r.minX, r.minY, r.width, r.height, tint, 8, 0.88, 1.7) }
        a.text(String((i + 1) % 10), r.minX + 22, r.midY, 15, active ? ivory : mist, heavy)
        if tab == 0 {
          let pick = g.displayedPicks[i]
          a.minerPick(pick, r.minX + 57, r.midY, 11)
          a.fit(pick.name, r.minX + 85, r.midY, 190, 18, tint, heavy, 0)
          a.text("\(pick.damage) DMG", r.minX + 330, r.midY, 15, cream, bold)
          let state =
            bag.selected == pick
            ? tr("Echipat", "Equipped")
            : bag.picks.contains(pick) ? tr("Deținut", "Owned") : String(pick.cost)
          a.text(state, r.maxX - 21, r.midY, 16, gold, heavy, 1)
        } else {
          let item = g.shopMinerals[i]
          a.specimen(item, r.minX + 57, r.midY, 14)
          a.fit(item.title, r.minX + 85, r.midY, 245, 17, tint, heavy, 0)
          a.text("×\(g.profile.units(item))", r.maxX - 128, r.midY, 16, ivory, heavy, 1)
          a.text(
            item == .paw ? tr("Infuzie", "Imbue") : String(item.price), r.maxX - 21, r.midY, 16,
            gold, heavy, 1)
        }
      }
    }
    if tab == 0 {
      let p = g.displayedPicks[row]
      a.minerPick(p, x, y - 15, 101)
      title = p.name
      subtitle = "\(p.damage) DMG    /    \(Int(p.period*1000)) ms"
      action =
        bag.picks.contains(p) ? tr("Echipează", "Equip") : tr("Cumpără", "Buy") + "   ·   \(p.cost)"
      hint = tr(
        "B în afara satului. Ține click pentru a lovi.",
        "Press B in the field. Hold click to swing.")
      let detail =
        g.nearRai && bag.progress == 21
        ? tr("Cele 21 de probe sunt terminate.", "All 21 trials complete.") : g.tigerText
      a.fit(detail, u, y + 107, 550, 18, gold, bold)
      a.fit(
        tr("Vezi pagina Probe pentru detalii.", "Open Trials to see your next objective."), u,
        y + 144, 542, 16, mist, medium)
    } else if tab == 1 {
      let item = g.shopMinerals[row]
      a.specimen(item, x, y - 20, 128)
      title = item.title
      subtitle =
        "×\(g.profile.units(item))    /    " + percent(Float(item.weight) / 10000)
        + tr(" pe fragment", " per fragment")
      action =
        item == .paw
        ? tr("Statuetă protejată", "Statue reserved")
        : tr("Vinde 1", "Sell one") + "   ·   \(item.price)"
      if item != .paw { outlineButton(l.smithAll, tr("Vinde tot", "Sell stack"), "A", gold) }
      hint = tr(
        "8–10 fragmente + minereul filonului.", "8–10 fragments plus the deposit’s own ore.")
    } else {
      a.paw(x, y - 13, 143)
      if tab == 2 {
        title = Mineral.paw.title
        subtitle = tr("Statuete", "Statues") + "   ×\(g.profile.units(.paw))"
        let weapon = g.profile.weapon
        a.local(u, y - 71, 0.71) { a.relicBlade(weapon) }
        a.fit(weapon.name, u, y + 54, 548, 25, cream, titleFont)
        a.text(
          tr("+50% daune    /    +50% viteză", "+50% damage    /    +50% attack speed"), u, y + 100,
          21, gold, heavy)
        a.fit(
          tr(
            "Consumă 1 statuetă. Efect permanent, o dată pe armă.",
            "Consumes 1 statue. Permanent, once per weapon."), u, y + 149, 550, 17, ivory, medium)
        action =
          bag.imbued.contains(weapon.i)
          ? tr("Infuzie activă", "Already imbued") : tr("Aplică pe armă", "Imbue weapon")
        hint = tr("B în sat pentru a schimba arma.", "Use B in town to switch weapons.")
      } else {
        title = tr("Probele Tigrului", "Trials of the Tiger")
        subtitle = tr("Etape terminate", "Steps completed") + "   \(max(0,bag.progress)) / 21"
        let step = min(21, max(1, bag.progress + 1))
        let status =
          bag.progress < 0
          ? tr("CAUTĂ MAESTRUL", "FIND THE MASTER")
          : bag.progress == 21
            ? tr("FINALIZAT", "COMPLETE") : tr("PROBA ", "TRIAL ") + "\(step) / 21"
        a.text(status, u, y - 140, 23, gold, heavy)
        a.fit(g.tigerText, u, y - 76, 570, 23, ivory, heavy)
        a.text(g.tigerCount, u, y - 12, 30, cream, titleFont)
        for j in 0..<21 {
          a.rect(u - 269 + D(j) * 26, y + 31, 19, 8, j < bag.progress ? gold : 0x50506b, 4)
        }
        a.fit(g.tigerHint, u, y + 93, 562, 18, cream, bold)
        a.fit(
          tr(
            "Premiu    ·    Colțul Tigrului   /   1.200.000",
            "Unlock   ·   Tigerfang   /   1,200,000"), u, y + 156, 555, 18, gold, heavy)
        action =
          bag.progress < 0
          ? tr("Începe", "Accept trials")
          : bag.progress == 21 ? tr("Vezi târnăcopul", "View pickaxe") : tr("Continuă", "Continue")
        if let s = g.tigerStep, case .tribute = s.goal {
          action = tr("Predă materiale", "Deliver materials")
        }
        hint = tr(
          "Progresul se salvează pentru fiecare profil.",
          "Progress is saved separately in each slot.")
      }
    }
    a.fit(title, x, y + 190, 482, 31, ivory, titleFont)
    a.fit(subtitle, x, y + 229, 472, 20, c, heavy)
    a.fit(hint, x, y + 280, 489, 17, cream, bold)
    let message =
      g.digging.message.isEmpty
      ? (g.nearForge || g.nearRai
        ? "Tab   /   ←  →       ·       1–0   /   ↑  ↓"
        : tr(
          "Forja se află în estul satului Kitsu.", "Trade at the forgery in eastern Kitsu Village."))
      : g.digging.message
    a.fit(message, u, y + 227, 574, 16, g.digging.message.isEmpty ? mist : gold, bold)
    outlineButton(l.smithAction, action, "Enter", g.digging.confirm == nil ? c : gold)
  }
}
