import AppKit
import simd

extension Layout {
  var more: Rect { Rect(x: mid + 253, y: h / 2 - 337, width: 300, height: 52) }
  var chapter: Rect { Rect(x: mid - 523, y: h / 2 + 302, width: 401, height: 43) }
  func lensRow(_ i: Int) -> Rect {
    Rect(x: mid - 430, y: h / 2 - 227 + D(i) * 62, width: 860, height: 55)
  }
  func invoke(_ i: Int) -> Rect { Rect(x: w - 220, y: h - 331 + D(i) * 40, width: 190, height: 34) }
  func pointRow(_ i: Int) -> Rect {
    Rect(x: mid + 96, y: h / 2 - 214 + D(i) * 56, width: 464, height: 50)
  }
  func peakButton(_ i: Int) -> Rect {
    let r = pointRow(i)
    return Rect(x: r.maxX - 98, y: r.midY - 18, width: 86, height: 36)
  }
  func chartPoint(_ v: V2, _ scale:D=0.355) -> Pt { Pt(x: mid - 258 + D(v.x)*scale, y:h/2+D(v.y)*scale) }
}

extension HUD {
  func boards() {
    let tour = g.mode == .worlds
    let jobs = g.mode == .contracts
    let y = h / 2
    let k = g.boardChoice
    let chosen = Domain.allCases[min(2, k)]
    let tint = jobs ? g.land.color : g.awakeColor(k)
    backdrop(tint, l.board(k, g.mode).midX, y)
    let title =
      tour ? tr("DIMENSIUNI", "DIMENSIONS") : jobs ? g.land.city : tr("TREZIRE", "AWAKENING")
    let hint =
      tour
      ? tr(
        "1–3   Alege un oraș    •    Enter   Călătorește    •    I   Înapoi în oraș",
        "1–3   Select town    •    Enter   Travel    •    I   Return to town")
      : jobs
        ? tr(
          "Alege misiunea și caută ghidul în oraș. Revino la el pentru premiu.",
          "Find the guide in town. Return to them for your reward.")
        : tr(
          "1–3   Sigilii de la ghizi    •    4   Nucleu solar de la a doua victorie contra lui Aurex",
          "1–3   Seals from guides    •    4   Solar core from your second Aurex victory onward")
    a.text(title, mid - 553, y - 310, 32, gold, titleFont, 0, 1, 1.4)
    a.fit(hint, mid - 552, y - 263, 783, 17, cream, bold, 0)
    let tab =
      tour
      ? tr("Insule și negustori", "Isles & merchants")
      : !jobs
        ? tr("Abilități", "Skills")
        : g.atHome ? tr("Misiuni din sat", "Village quests") : tr("Dimensiuni", "Dimensions")
    outlineButton(l.more, tab, "Tab", cream)
    for i in 0..<(g.mode == .awaken ? 4 : 3) {
      let r = l.board(i, g.mode)
      let x = r.midX
      let t = r.minY
      let d = jobs ? g.land : Domain.allCases[min(2, i)]
      let col = jobs ? [0x54ebc0, 0xff9571, 0xffdf6a][i] : g.awakeColor(i)
      let selected = k == i
      a.rect(r.minX, t, r.width, r.height, ink, 22, 0.93)
      a.rect(r.minX, t, r.width, r.height, col, 22, selected ? 0.13 : over(r) ? 0.08 : 0.02)
      a.rect(
        r.minX, t, r.width, r.height, col, 22, selected || over(r) ? 1 : 0.32, selected ? 3 : 1.5)
      a.glow(x, t + 123, 144, col, 0.19)
      key(String(i + 1), r.minX + 34, t + 32)
      if selected { a.diamond(r.maxX - 33, t + 32, 9, col) }
      a.line([r.minX + 24, t + 290, r.maxX - 24, t + 290], col, 1, 0.32)
      if tour {
        a.c.draw(Canvas.maps[i], in: Rect(x: x - 110, y: t + 1, width: 220, height: 220))
        a.text(d.name, x, t + 229, 26, ivory, heavy)
        a.text(d.city, x, t + 265, 18, col, bold)
        a.fit(d.enemy.name, x, t + 320, 300, 20, cream, heavy)
        a.text(
          tr("Trezire", "Awakening") + "   •   "
            + (d == .solar ? tr("Magie și armură", "Magic & armor") : d.aspect), x, t + 353, 17,
          col, heavy)
        if g.profile.saga.claimed.contains(i * 3 + 2) {
          a.star(x + 115, t + 229, 11, col)
        }
        let now = g.surface && g.land == d
        a.text(now ? tr("Ești aici", "You are here") : d.trophy.name, x, t + 384, 15, mist, bold)
      } else if jobs {
        let claimed = g.profile.saga.claimed.contains(g.contractID(i))
        let n = [g.pilgrimages, min(g.huntQuota, g.profile.saga.hunted[d.i]), g.done(2) ? 1 : 0][i]
        let quota = [3, g.huntQuota, 1][i]
        a.text(d.people[i], x, t + 36, 21, col, heavy)
        if i == 0 {
          a.local(x, t + 115, 0.37) { a.weapon(d.trophy) }
        } else if i == 1 {
          for dir: D in [-1, 1] { a.local(x, t + 115, 0.35, dir * 0.8) { a.weapon(.sword) } }
        } else {
          a.circle(x, t + 115, 50, col, 2)
          for j in 0..<8 { a.local(x, t + 115, 1, D(j) * D.pi / 4) { a.diamond(0, -49, 7, col) } }
          a.star(x, t + 115, 36, col)
          a.diamond(x, t + 115, 14, cream)
        }
        a.text(g.task(i), x, t + 193, 25, ivory, heavy)
        let line = [
          tr("Aprinde cele trei focare.", "Light all three beacons."),
          tr("Învinge \(quota) monștri obișnuiți.", "Defeat \(quota) regular monsters."),
          tr("Învinge gardianul ", "Defeat ") + d.enemy.name,
        ][i]
        let tip = [
          tr("Enter pe vârfurile 1–3 de pe hartă", "Enter on peaks 1–3 on the map"),
          tr("M apoi 5–8 pentru tabere", "M then 5–8 for camps"),
          tr("După 1 și 2, apasă Enter la punctul 4.", "After 1 & 2 press Enter at marker 4."),
        ][i]
        a.fit(line, x, t + 234, 314, 17, cream, bold)
        a.fit(tip, x, t + 263, 312, 15, mist, bold)
        a.rect(x - 142, t + 306, 284, 7, 0x404362, 3)
        if n > 0 { a.rect(x - 142, t + 306, 284 * D(n) / D(quota), 7, col, 3) }
        a.text(
          claimed
            ? tr("Premiu ridicat", "Claimed")
            : g.done(i) ? tr("Revino la ", "Return to ") + d.people[i] : "\(n) / \(quota)", x,
          t + 337, 17, col, heavy)
        a.fit(
          [
            "2500   +   " + d.trophy.name, tr("4000 de bani", "4000 coins"),
            "8500   +   " + tr("Sigiliu și lume trezită", "Seal & world awakening"),
          ][i] + "  •  +\(g.storyXP(i)) XP", x, t + 379, 315, 17, gold, heavy)
      } else {
        awakeningCard(i, r, col)
      }
    }
    var action = tr("Călătorește", "Travel")
    var caption = tr("1–3   Alege     •     Esc   Înapoi", "1–3   Select     •     Esc   Back")
    var enabled = true
    if jobs {
      huntOffer()
      caption = tr(
        "1–3   Ghid    •    Enter   Poveste    •    F   Vânătoare    •    Esc   Înapoi",
        "1–3   Guide    •    Enter   Story quest    •    F   Repeatable hunt    •    Esc   Back")
      if g.profile.saga.claimed.contains(g.contractID(k)) {
        action = k == 2 ? tr("Trezire", "Awaken") : tr("Înapoi", "Back")
      } else if g.local == k {
        action =
          g.done(k)
          ? tr("Ridică premiul", "Claim reward") : tr("Acceptă și urmărește", "Accept & track")
      } else {
        action = tr("Arată traseul", "Track quest")
      }
    } else if !tour {
      let armor = k == 3
      action =
        armor
        ? tr("Trezește armura", "Awaken armor")
        : tr("Trezește", "Awaken") + "   •   \(g.awakeningCost)"
      let ok =
        armor
        ? tr(
          "Folosești un nucleu pe armura echipată. Sigiliul se păstrează.",
          "Use one core on equipped armor. Your seal stays equipped.")
        : tr("Nivelul se păstrează", "Keep your level")
      let requirement = g.requirement(k)
      caption = (requirement ?? ok) + "     •     Esc"
      enabled = requirement == nil
      let currency =
        armor
        ? tr("Nuclee solare", "Solar cores") + "  ×\(g.profile.ledger.cores)"
        : tr("Sold", "Balance") + "   " + String(g.profile.money)
      a.text(currency, mid + 388, y + 241, 19, gold, heavy)
    } else if g.surface && chosen == g.land {
      action = tr("Înapoi în oraș", "Return to town")
    }
    button(l.depart, action, "Enter", false, enabled)
    a.text(caption, mid, y + 314, 18, enabled ? mist : cream, bold)
  }
  func cameraPanel() {
    let col = 0x70ffe1
    let y = h / 2
    backdrop(col, mid, y)
    a.text(tr("CAMERĂ", "CAMERA"), mid - 428, y - 311, 32, cream, titleFont, 0, 1, 1.6)
    a.text(
      tr(
        "↑ ↓   Alege setarea     •     ← →   Modifică",
        "↑ ↓   Choose setting     •     ← →   Adjust"), mid - 427, y - 264, 17, mist, bold, 0)
    outlineButton(l.more, tr("Setări generale", "General settings"), "Tab", col)
    let names = [
      tr("Sensibilitate mouse", "Mouse sensitivity"), tr("Distanță", "Distance"),
      tr("Câmp vizual", "Field of view"), tr("Înclinare", "Pitch"),
      tr("Viteză de rotire cu Q și E", "Q and E turn speed"),
      tr("Inversează mouse-ul pe orizontală", "Invert horizontal mouse"),
      tr("Apropiere automată în luptă", "Zoom in during combat"),
      tr("Restabilește setările camerei", "Restore camera defaults"),
    ]
    for i in names.indices {
      let r = l.lensRow(i)
      let sel = g.cursorRow == i
      a.rect(r.minX, r.minY, r.width, r.height, ink, 13)
      a.rect(r.minX, r.minY, r.width, r.height, col, 13, sel ? 0.17 : over(r) ? 0.11 : 0.04)
      if sel { a.rect(r.minX, r.minY, r.width, r.height, col, 13, 1, 1.6) }
      key(String(i + 1), r.minX + 35, r.midY)
      a.text(names[i], r.minX + 73, r.midY, 19, cream, bold, 0)
      for left in [true, false] {
        let x = left ? r.maxX - 240 : r.maxX - 55
        a.rect(x - 26, r.midY - 18, 52, 36, col, 12, 0.15)
        a.text(left ? "‹" : "›", x, r.midY - 2, 32, col, heavy)
      }
      a.text(g.opts.lens.values[i], r.maxX - 147, r.midY, 19, col, heavy)
    }
    a.text(
      tr(
        "Esc   Înapoi     •     Modificările se salvează automat",
        "Esc   Back     •     Changes save automatically"), mid, y + 318, 16, mist, bold)
  }
  func awakeHUD() {
    for i in 0...3 where g.profile.awakened(i) {
      let r = l.invoke(i)
      let cd = g.awakeningTimers[i]
      let active = i == 3 && g.shieldHP > 0
      let label =
        active
        ? "◈  \(Int(ceil(g.shieldHP))) HP   •   \(Int(ceil(g.shieldTime))) s"
        : cd > 0 ? "\(Int(ceil(cd))) s" : g.awakeName(i)
      a.rect(r.minX, r.minY, r.width, r.height, ink, 10, over(r) ? 1 : 0.86)
      if active { a.rect(r.minX, r.minY, r.width, r.height, g.awakeColor(i), 10, 1, 1.4) }
      key(String((i + 7) % 10), r.minX + 23, r.midY, 24)
      a.fit(label, r.midX + 14, r.midY, 133, 15, cd > 0 && !active ? mist : g.awakeColor(i), heavy)
    }
  }
}
