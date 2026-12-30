import AppKit
import simd

extension Layout {
  var caveButton: Rect { Rect(x: mid - 509, y: h / 2 - 294, width: 199, height: 40) }
}

extension HUD {
  func cavePlan(_ x: D, _ y: D, _ s: D, small: Bool) {
    let mint = Ore.jade.color
    a.circle(x, y, 105 * s, ink)
    a.circle(x, y, 100 * s, 0x194044)
    a.circle(x, y, 100 * s, mint, 1.2, 0.8)
    a.circle(x, y, 94 * s, 0x316865, 0.9)
    for side: D in [-1, 1] {
      var points = [D]()
      for j in 0..<36 {
        let t = D(j) * 2 * D.pi / 36
        points.append(x + cos(t) * 36 * s)
        points.append(y + (side * 41 + sin(t) * 19) * s)
      }
      a.poly(points, 0x0f788c)
      a.circle(x, y + side * 41 * s, 5 * s, 0x78ebef)
    }
    a.line([x - 55 * s, y, x + 94 * s, y], 0x6f8882, 4 * s)
    a.diamond(x - 55 * s, y, 11 * s, 0x119f86)
    a.diamond(x - 55 * s, y, 7 * s, mint)
    let exit = x + 94 * s
    a.diamond(exit, y, small ? 6 : 14, gold)
    if !small { a.text(tr("Ieșire", "Exit"), exit, y - 25, 16, gold, heavy) }
    for v in Jade.veins {
      let q = v.pos - Jade.center
      let px = x + D(q.x) * s
      let py = y + D(q.y) * s
      if !small && g.profile.mine.progress==8 && !g.profile.mine.marks.contains(v.id) { a.circle(px,py,15,gold,1.7) }
      if g.oreCooldown[v.id] > 0 {
        if !small { a.circle(px, py, 6, cream, 1, 0.45) }
      } else {
        a.oreSymbol(v.mineral, px, py, small ? 3.6 : 10)
      }
    }
    if let pt = g.caveTarget {
      let q = pt - Jade.center
      a.circle(x + D(q.x) * s, y + D(q.y) * s, small ? 7 : 17, gold, 2)
    }
    let me = g.pos - Jade.center
    a.local(x + D(me.x) * s, y + D(me.y) * s, small ? 0.6 : 1, D(g.cam)) {
      a.circle(0, 0, 14, ink)
      a.poly([-9, 9, 0, -13, 9, 9, 0, 4], ivory)
    }
  }
  func caveRadar() {
    cavePlan(w - 104, 208, 0.69, small: true)
    a.text(tr("M   Hartă", "M   Map"), w - 104, 288, 16, cream, heavy)
  }
  func caveMap() {
    let y = h / 2
    let x = mid + 328
    let mint = Ore.jade.color
    backdrop(mint, mid - 252, y)
    a.text(Jade.title, mid - 258, y - 306, 38, ivory, titleFont)
    cavePlan(mid - 258, y, 2.48, small: false)
    a.text("N", mid - 258, y - 267, 16, cream, heavy)
    a.fit(
      tr("Senka    /    Galeria de vest", "Senka    /    West gallery"), x, y - 231, 460, 23, mint,
      heavy)
    a.text(tr("Alege o destinație", "Choose a destination"), x, y - 166, 29, ivory, titleFont)
    for (i, ore) in [Ore.jade, .glacier].enumerated() {
      let n = Jade.veins.filter { $0.mineral == ore && g.oreCooldown[$0.id] <= 0 }.count
      outlineButton(
        l.pointRow(i + 2), ore.title + "    ·    " + String(n) + "/6 " + tr("disponibile", "ready"),
        String(i + 1), ore.color)
      let px = x - 102 + D(i) * 204
      a.oreSymbol(ore, px - 55, y + 202, 14)
      a.text(ore.title + " × " + String(g.profile.stock[ore.i]), px + 18, y + 202, 18, cream, bold)
    }
    outlineButton(l.pointRow(4), tr("Ieșire spre Senka", "Exit to Senka"), "3", gold)
    a.fit(
      tr(
        "B  Târnăcop   ·   Click   ·   Enter  Ieșire", "B  Pickaxe   ·   Click to strike   ·   Enter  Exit"),
      x, y + 112, 460, 18, ivory, bold)
    a.fit(
      tr("Filoanele se refac după 36 de secunde.", "Deposits replenish after 36 seconds."), x,
      y + 147, 460, 16, cream, bold)
    backButton(tr("Înapoi", "Back"), "M")
  }
}
