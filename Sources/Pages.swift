import AppKit
import simd

extension Layout {
  func languageButton(_ settings: Bool) -> Rect {
    let x = mid - (settings ? 284 : 275)
    return Rect(
      x: x - (settings ? 250 : 129), y: h / 2 + (settings ? 150 : 224), width: settings ? 500 : 258,
      height: settings ? 59 : 48)
  }
  func slotCard(_ i: Int) -> Rect {
    Rect(x: mid + 34, y: h / 2 - 192 + CGFloat(i) * 144, width: 516, height: 129)
  }
  func setting(_ i: Int) -> Rect {
    Rect(
      x: mid + 14, y: h / 2 - 299 + D(i == 0 ? 0 : i + 1) * 43, width: 530,
      height: i == 10 ? 57 : 39)
  }
  var spaceSetting: Rect {
    Rect(x:mid - 534,y:h / 2 + 103,width:500,height:40)
  }
  var meshSetting: Rect {
    setting(0).offsetBy(dx: 0, dy: 43)
  }
  func difficultyArrow(_ back: Bool) -> Rect {
    let row = setting(10)
    return Rect(x: row.maxX - (back ? 301 : 48), y: row.midY - 19, width: 38, height: 38)
  }
  func entry(_ i: Int) -> Rect {
    Rect(x: mid - 556, y: h / 2 - 245 + D(i) * 64, width: 441, height: 58)
  }
  func shortcut(_ i: Int) -> Rect { Rect(x: 30, y: 251 + D(i) * 34, width: 157, height: 30) }
  var interact: Rect { Rect(x: mid - 135, y: h - 168, width: 270, height: 47) }
  var respond: Rect { Rect(x: mid - 9, y: h / 2 + 194, width: 360, height: 57) }
  var improve: Rect { Rect(x: mid - 477, y: h / 2 + 285, width: 422, height: 46) }
  func travel(_ i: Int) -> Rect {
    let r = zone(i)
    return Rect(x: r.maxX - 111, y: r.midY - 19, width: 100, height: 38)
  }
}
extension Canvas {
  // Draw in a fixed landscape, with the horizon crossing the bottom third.
  func evening(_ sky: Int, _ rich: Bool) {
    let night = sky == 2
    let day = sky == 0
    let tones =
      night
      ? [0x090e2d, 0x273357, 0x6a60aa, 0x8f9bd5]
      : day ? [0x184c99, 0x59bcea, 0xa2eefc, 0xffedbf] : [0x2d1f54, 0x974475, 0xff7764, 0xffd483]
    let sun = night ? 0xc7edff : 0xffefac
    gradient(Rect(x: -1000, y: -800, width: 2100, height: 855), tones)
    let sx: D = 84
    if rich { glow(sx, -127, 300, sun, 0.58) }
    circle(sx, -127, 106, sun)
    var r = Random(62)
    if night {
      for _ in 0..<87 {
        star(D(r.range(-420, 410)), D(r.range(-450, -96)), D(r.range(1, 4)), ivory)
      }
    }
    for _ in 0..<38 {
      let x = D(r.range(-610, 510))
      let y = D(r.range(-252, -30))
      poly([x, y, x + 127, y, x + 74, y - 3, x + 59, y - 7, x + 24, y - 6], cream, 0.24)
    }
    for k in 0..<4 {
      let col = [0x83608a, 0x664870, 0x473357, 0x27223f][k]
      var pts: [D] = [-1000, 5]
      for j in -55...55 {
        let x = D(j) * 19
        let drop = abs(x - 77) * 0.32
        let d = (105 + drop + 48 * sin(x / 56 + D(k) * 4) + D(r.range(0, 25))) * (1 - D(k) * 0.21)
        pts += [x, -d + 14 * D(k)]
      }
      pts += [1050, 6]
      poly(pts, day ? [0x8ebbc4, 0x689bb0, 0x4e7388, 0x23435d][k] : col, 0.83)
    }
    for floor in 0..<4 {
      local(249, -87 - D(floor) * 28, 1 - D(floor) * 0.13) {
        rect(-21, 0, 42, 65, 0x332245)
        for j in -1...1 { rect(D(j) * 12 - 2, 6, 4, 8, sun) }
        poly([-50, -9, -33, -6, 0, -28, 33, -6, 50, -9, 39, 0, 0, 3, -39, 0], 0x281c3e)
      }
    }
    line([249, -183, 249, -208], 0x281c3e, 2)
    gradient(Rect(x: -1000, y: 0, width: 2100, height: 800), [tones[2], tones[1], 0x181930, ink])
    for _ in 0..<215 {
      let x = D(r.range(-440, 518))
      let y = D(r.range(1, 340))
      let lit = abs(x - sx) < D(r.range(10, 65)) + y * 0.35
      line([x, y, x + D(r.range(5, 52)), y], lit ? sun : ink, D(r.range(1, 4)), lit ? 0.52 : 0.20)
    }
    for _ in 0..<8 {
      let x = D(r.range(-100, 185))
      let y = D(r.range(-295, -192))
      local(x, y, D(r.range(0.5, 1.4)), D(r.range(-0.4, 0.4))) {
        poly([-11, -4, -3, -4, 0, 0, 9, -8, 13, -7, 1, 3, -4, -2], ink)
      }
    }
    for d: D in [-1, 1] {
      for i in 0..<22 {
        let x = d * (D(i) * 14 + 201)
        let y = 25 - D(i) * 2
        local(x, y, D(r.range(0.3, 0.8)) + D(i) * 0.043) {
          rect(-2, -37, 4, 54, ink)
          for n in 0...4 {
            let w = D(25 - n * 3)
            let j = D(-11 * n)
            poly([-w, j, 0, j - 37, w, j, 0, j - 4], ink)
          }
        }
      }
      poly(
        [
          d * 171, 22, d * 245, -15, d * 447, -35, d * 999, -320, d * 999, 430, d * 120, 430,
          d * 66, 193, d * 223, 87, d * 423, 50,
        ], ink)
    }
    // Gate on the shore.
    local(-102, 63, 1.2) {
      for d: D in [-1, 1] {
        poly([d * 71, 0, d * 51, 0, d * 46, -144, d * 60, -144], 0x7a233b)
        rect(d * 61 - 12, -29, 24, 31, ink)
        line([d * 53, -106, d * 57, -31], 0xff8051, 3)
        line([d * 49, -90, d * 20, -73, 0, -69], ink, 2)
        diamond(d * 30, -75, 4, gold)
      }
      rect(-83, -105, 166, 9, 0x97313e)
      rect(-86, -135, 172, 13, 0xc3443d)
      poly([-106, -156, -74, -146, 74, -146, 106, -156, 90, -135, -90, -135], ink)
      rect(-10, -133, 20, 34, ink)
      diamond(0, -116, 5, gold)
    }
    poly(
      [
        -900, 104, -294, 81, -222, 65, -167, 48, -120, 65, -48, 59, 2, 89, -104, 108, -145, 121, 52,
        186, 480, 127, 906, 84, 913, 800, -900, 800,
      ], 0x11162e)
    if !rich { rect(-999, -777, 1998, 1500, 0x747783, 0, 0.23) }
  }
}
extension HUD {
  func languages(_ settings: Bool) {
    let r = l.languageButton(settings)
    a.rect(r.minX, r.minY, r.width, r.height, over(r) ? 0x374762 : 0x1b273e, 12, 0.97)
    a.rect(r.minX, r.minY, r.width, r.height, 0x80ece0, 12, 0.67, 1.2)
    key("T", r.minX + 32, r.midY)
    if settings {
      a.text(tr("Limbă", "Language"), r.minX + 62, r.midY, 18, ivory, heavy, 0)
      for i in 0...1 {
        let active = (i == 1) == Language.english
        let x = r.maxX - 210 + D(i) * 135
        if active { a.rect(x - 65, r.midY - 19, 130, 38, 0x73f5cc, 9) }
        a.text(i == 0 ? "Română" : "English", x, r.midY, 17, active ? ink : ivory, heavy)
      }
    } else {
      a.text("Română / English", r.midX + 20, r.midY, 18, cream, bold)
    }
  }
  func slots() {
    let x = mid - 275
    let y = h / 2
    a.rect(0, 0, w, h, ink)
    a.local(x, y + 114, max(1, h / 850)) { a.evening(1, true) }
    a.gradient(
      Rect(x: 0, y: 0, width: w, height: h), [0x131025, 0x191532, ink], [0.35, 0.01, 0.57])
    a.rect(mid + 65, 0, w - mid - 65, h, ink, 0, 0.87)
    var rng = Random(10)
    for j in 0..<46 {
      let f = D(g.age) * D(rng.range(10, 35))
      let u = D(rng.next()) * w + sin(f / 46) * 30
      let v = (D(rng.next()) * h + f).truncatingRemainder(dividingBy: h)
      a.local(u, v, D(rng.range(0.3, 1)), D(j) + f * 0.022) {
        a.poly([0, -9, 4, -1, 0, 8, -4, 1], j % 3 == 0 ? gold : 0xff7750, 0.83)
      }
    }
    a.foxMask(x, y - 272, 42)
    for d: D in [-1, 1] {
      a.line([x + d * 62, y - 270, x + d * 163, y - 270], gold, 1.6)
      a.diamond(x + d * 165, y - 270, 4, gold)
    }
    a.text("KITSU", x, y - 177, 115, 0x5a233f, titleFont, 0.5, 1, 4)
    a.text("KITSU", x, y - 184, 115, ivory, titleFont, 0.5, 1, 4)
    a.rect(x - 195, y - 125, 390, 32, 0x261a36, 16, 0.83)
    a.text(
      tr("TREZIREA LUMILOR", "AWAKENING OF THE WORLDS"), x, y - 109, 15, cream,
      heavy, 0.5, 1, 2.1)
    a.text(
      tr("12.1    ◆    FORJA TIGRULUI", "12.1    ◆    TIGER FORGERY"), x, y + 312, 13,
      cream,
      bold,
      0.5, 0.95, 2.6)
    languages(false)
    let b = l.slotCard(0).minX
    a.text(tr("Alege salvarea", "Choose save"), b + 51, y - 253, 34, ivory, heavy, 0)
    #if KITSU_TOUCH
    a.text(tr("Atinge un slot pentru a juca.", "Tap a slot to play."),
      b + 53, y - 219, 20, mist, medium, 0)
    #else
    a.text(
      tr(
        "P apoi N   •   Alege numele eroului în joc.", "Press P then N in game to name your hero."),
      b + 53, y - 219, 16, mist, medium, 0)
    #endif
    for i in 0..<3 {
      let r = l.slotCard(i)
      let cy = r.midY
      let cx = r.minX
      let p = g.previews[i]
      let tint = p?.active?.shade ?? gold
      let hot = over(r) || g.selection == i
      a.rect(cx, cy - 61, r.width, 129, 0x070c1d, 19, 0.54)
      a.rect(cx, r.minY, r.width, r.height, hot ? 0x30304c : 0x1d233c, 18)
      a.rect(cx, r.minY, r.width, r.height, hot ? gold : mist, 18, hot ? 1 : 0.28, hot ? 2.4 : 1)
      a.circle(cx + 65, cy, 43, ink)
      a.circle(cx + 65, cy, 41, tint, 1.3, 0.66)
      if let p {
        portrait(p.race, cx + 65, cy + 3, 31)
      } else {
        a.line([cx + 53, cy, cx + 77, cy], mist, 3)
        a.line([cx + 65, cy - 12, cx + 65, cy + 12], mist, 3)
      }
      a.text(
        tr("SALVAREA 0\(i+1)", "SAVE 0\(i+1)")
          + (p.map { tr("    •    NV. ", "    •    LV. ") + String($0.training.level) } ?? "")
          + (g.slot == i ? tr("    •    ACTIVĂ", "    •    ACTIVE") : ""), cx + 130, cy - 35, 13,
        hot ? gold : mist, heavy, 0, 1, 1.5)
      if let p {
        let title =
          p.active.map {
            p.title($0) + tr("   ·   Nv. \(p.ranks[$0.i])", "   ·   Lv. \(p.ranks[$0.i])")
          } ?? tr("Început de drum", "Just starting out")
        a.fit(p.hero + "   /   " + title, cx + 129, cy - 5, 321, 21, ivory, heavy, 0)
        a.coin(cx + 139, cy + 30, 10)
        a.fit(
          tr(
            "\(p.money)  •  \(p.race.name)  •  \(p.kills) învinși  •  \(p.completed+p.saga.claimed.count)/17 misiuni",
            "\(p.money)  •  \(p.race.name)  •  \(p.kills) kills  •  \(p.completed+p.saga.claimed.count)/17 quests"
          ),
          cx + 156, cy + 30, r.width - 183, 14, cream, bold, 0)
      } else {
        let locked = g.lockedSlots.contains(i)
        a.text(
          locked
            ? tr("Salvare indisponibilă", "Save unavailable")
            : tr("Aventură nouă", "New adventure"), cx + 129, cy - 5, 23, ivory, heavy, 0)
        a.text(
          locked
            ? tr("Fișierul original a fost păstrat.", "Your original file is safe.")
            : tr("Om    •    1.000 de bani", "Human    •    1,000 coins"), cx + 130,
          cy + 30, 16, mist, medium, 0)
      }
      key("\(i+1)", r.maxX - 36, cy, 29, !hot)
    }
    #if KITSU_TOUCH
    a.text(tr("Meniu   •   Setări   •   Numele eroului", "Menu   •   Settings   •   Hero name"),
      b + 258, y + 278, 18, cream, bold)
    #else
    a.text(
      tr("↑ ↓    Alegi      •      Enter    Începi", "↑ ↓    Select      •      Enter    Start")
        + (g.slot >= 0 ? tr("      •      Esc    Înapoi", "      •      Esc    Back") : ""),
      b + 258, y + 278, 16, cream, bold)
    #endif
  }
  func settings() {
    let x = mid - 284
    let y = h / 2
    let opt = g.opts
    backdrop(0x77cffc, x, y)
    a.text(tr("Setări", "Settings"), x - 250, y - 275, 40, ivory, heavy, 0)
    a.text(
      tr("SALVAREA 0\(g.slot+1)", "SAVE 0\(g.slot+1)"), x + 249, y - 272, 15, gold, bold, 1, 1, 1.5)
    a.local(x, y - 41) {
      a.c.addPath(
        CGPath(
          roundedRect: Rect(x: -250, y: -187, width: 500, height: 330), cornerWidth: 18,
          cornerHeight: 18, transform: nil))
      a.c.clip()
      let stage = opt.sky == 3 ? Int(g.age / 3) % 3 : opt.sky
      a.local(0, 34, 0.56) { a.evening(stage, opt.vibrant) }
    }
    let space = l.spaceSetting
    a.rect(space.minX,space.minY,space.width,space.height,0x84cfff,10,over(space) ? 0.28 : 0.11)
    let classic = opt.classicSpace == true
    a.text(tr("Spațiu","Space"),space.minX+19,space.midY,17,gold,heavy,0)
    a.text(classic ? tr("Atac", "Attack") : tr("Salt","Jump"),space.minX+121,space.midY,17,ivory,bold,0)
    a.text("Ctrl",space.maxX-183,space.midY,17,gold,heavy,0)
    a.text(tr("Alunecare","Slide"),space.maxX-20,space.midY,17,ivory,bold,1)
    languages(true)
    let nk = l.nickname
    a.rect(nk.minX, nk.minY, nk.width, nk.height, gold, 12, over(nk) ? 0.29 : 0.14)
    key("N", nk.minX + 32, nk.midY)
    a.text(tr("Schimbă numele", "Rename hero"), nk.minX + 62, nk.midY, 18, ivory, heavy, 0)
    a.fit(g.profile.hero, nk.maxX - 21, nk.midY, 216, 18, gold, heavy, 1)
    let labels = [
      "Vibrant Visuals", tr("Iluminare", "Lighting"), tr("Muzică", "Music"),
      tr("Efecte sonore", "Sound effects"), tr("Vibrația camerei", "Camera shake"),
      tr("Cameră automată", "Auto camera"), tr("Minihartă", "Minimap"),
      tr("Daune afișate", "Damage numbers"), tr("Limită de cadre", "Frame limit"),
      "Shift Lock   •   Tab",
    ]
    for i in labels.indices {
      let r = l.setting(i)
      let val = i == 9 ? (g.locked ? tr("Pornit", "On") : tr("Oprit", "Off")) : opt.value(i)
      let tint = val == tr("Oprit", "Off") ? mist : i == 1 || i == 8 ? gold : 0x75f4c1
      a.rect(r.minX, r.minY, r.width, r.height, ivory, 10, over(r) ? 0.2 : 0.075)
      key(i == 9 ? "0" : String(i + 1), r.minX + 26, r.midY, 25, true)
      a.text(labels[i], r.minX + 55, r.midY, 18, ivory, bold, 0)
      a.rect(r.maxX - 126, r.midY - 15, 112, 30, tint, 14, 0.13)
      a.text(val, r.maxX - 70, r.midY, 16, tint, heavy)
    }
    let detail = l.meshSetting
    let tint = opt.detailedMeshes ? 0x75f4c1 : mist
    a.rect(
      detail.minX, detail.minY, detail.width, detail.height, 0x74d9ff, 10,
      over(detail) ? 0.29 : 0.14)
    key("G", detail.minX + 26, detail.midY, 25, true)
    a.text(
      tr("Modele detaliate", "Detailed meshes"), detail.minX + 55, detail.midY, 18, ivory, bold, 0)
    a.text(tr("Texturi și lumină","Textures & lighting"),detail.maxX-141,detail.midY,13,mist,medium,1)
    a.rect(detail.maxX - 126, detail.midY - 15, 112, 30, tint, 14, 0.13)
    a.text(
      opt.detailedMeshes ? tr("Pornit", "On") : tr("Oprit", "Off"), detail.maxX - 70, detail.midY,
      16, tint, heavy)
    difficultySetting()
    backButton(tr("Înapoi", "Back"), "Esc")
  }
  func difficultySetting() {
    let mode = g.profile.difficultyMode
    let tint: Int
    switch mode {
    case .baby: tint = 0x78ffd1
    case .normal: tint = 0x83ccff
    case .hard: tint = gold
    case .hardcore: tint = 0xff925a
    case .doomsday: tint = 0xff637e
    }
    let row = l.setting(10)
    let y = row.midY
    let x = (l.difficultyArrow(true).midX + l.difficultyArrow(false).midX) / 2
    a.rect(row.minX, row.minY, row.width, row.height, tint, 11, g.inTown && over(row) ? 0.22 : 0.12)
    a.rect(row.minX, row.minY, row.width, row.height, tint, 11, 0.48, 1)
    key("F", row.minX + 26, y, 25, true)
    a.text(tr("Dificultate", "Difficulty"), row.minX + 55, y - 9, 18, ivory, heavy, 0)
    let hint =
      !g.inTown
      ? tr("Schimbă în sat", "Change in town")
      : g.profile.autoAim
        ? tr("Țintire automată", "Auto-aim on")
        : tr("Viața și atacul inamicilor", "Enemy HP and damage")
    a.fit(hint, row.minX + 55, y + 11, 165, 13, g.profile.autoAim ? tint : cream, medium, 0)
    for back in [true, false] {
      let r = l.difficultyArrow(back)
      let d: D = back ? -1 : 1
      a.rect(r.minX, r.minY, r.width, r.height, tint, 9, !g.inTown ? 0.04 : over(r) ? 0.38 : 0.15)
      a.line(
        [r.midX - d * 3, y - 7, r.midX + d * 4, y, r.midX - d * 3, y + 7], g.inTown ? tint : mist, 3
      )
    }
    a.fit(mode.label, x, y - 5, 203, 18, tint, heavy)
    for (i, step) in Difficulty.allCases.enumerated() {
      a.rect(
        x + D(i - 2) * 20 - 8, y + 11, 16, 4, step == mode ? tint : mist, 2, step == mode ? 1 : 0.3)
    }
  }
  func secret() {
    let y = h / 2
    backdrop(0x8967ff, mid, y)
    money()
    a.circle(mid, y - 19, 275, 0xd8b5ff, 1, 0.31)
    for n in 0..<24 {
      a.local(mid, y - 19, 1, D(n) * D.pi / 12 + D(g.age) * 0.18) {
        a.diamond(0, 275, n % 6 == 0 ? 9 : 3, gold)
      }
    }
    a.foxMask(mid, y - 201, 51)
    a.text(tr("Seiful secret", "Secret vault"), mid, y - 108, 41, cream, heavy)
    for i in 0..<3 {
      let x = mid + 102 * D(i - 1)
      a.rect(x - 43, y - 55, 86, 104, ink, 16)
      a.rect(x - 43, y - 55, 86, 104, gold, 16, i == g.input.count ? 1 : 0.38, 2)
      if i < g.input.count {
        a.text(String(Array(g.input)[i]), x, y - 3, 58, gold, heavy)
      } else {
        a.diamond(x, y - 3, 6, mist)
      }
    }
    a.text(
      g.codeResponse.isEmpty
        ? tr("Introdu un cod din trei cifre", "Enter a three-digit code") : g.codeResponse, mid,
      y + 90, 20,
      gold, bold)
    button(l.resume, tr("Confirmă", "Confirm"), "Enter", false, g.input.count == 3)
    if !g.codeResponse.isEmpty { a.text(g.boostInfo, mid, y + 226, 17, cream, heavy) }
    a.text(tr("Esc    Înapoi", "Esc    Back"), mid, y + 302, 17, mist)
  }
}
extension HUD {
  func questIcon(_ q: Quest, _ x: D, _ y: D, _ size: D) {
    a.local(x, y, size / 72) {
      let c = q.color
      a.circle(0, 0, 72, ink)
      a.circle(0, 0, 72, c, 2)
      a.glow(0, 0, 72, c, 0.56)
      for d: D in [-1, 1] {
        a.poly([0, 68, 36 * d, 57, 56 * d, 40, 22 * d, 22, 0, 27], c)
        if q.i % 2 == 0 { a.poly([16 * d, -34, 54 * d, -61, 48 * d, -4], c) }
      }
      a.circle(0, -5, 47, 0x302846)
      a.circle(0, 4, 39, 0x0d1024)
      for d: D in [-1, 1] {
        a.glow(d * 15, 6, 16, gold, 0.5)
        a.rect(d * 15 - 4, -4, 8, 21, 0xffea9a, 4)
        a.line([0, 51, 25 * d, 44, 38 * d, 35], gold, 3)
      }
      if q.i % 2 == 1 {
        a.poly([-69, -12, 0, -63, 69, -12, 0, -4], c)
        a.poly([-69, -12, 0, -63, -15, -12], ivory, 0.27)
        a.line([-69, -12, 0, -4, 69, -12], gold, 4)
      }
      a.diamond(0, -32, 11, c)
      a.star(0, -32, 9, ivory)
    }
  }
  func story(_ line: String, _ x: D, _ y: D, _ width: D, _ size: D, _ col: Int) {
    var row = ""
    var py = y
    for word in line.split(separator: " ") {
      let s = row.isEmpty ? String(word) : row + " " + word
      if (s as NSString).size(withAttributes: [.font: NSFont(name: medium, size: size)!]).width
        > width
      {
        a.text(row, x, py, size, col, medium)
        py += size + 7
        row = String(word)
      } else {
        row = s
      }
    }
    a.text(row, x, py, size, col, medium)
  }
  func journal() {
    let q = Quest.all[g.logSelection]
    let y = h / 2
    let x = mid + 238
    let selected = g.profile.log.active == q.i
    let st = g.profile.log.quests[q.i]
    backdrop(q.color, x, y - 100)
    a.text(tr("Jurnal de misiuni", "Quest journal"), mid - 553, y - 302, 36, ivory, heavy, 0)
    a.text("\(g.profile.completed) / 8", mid - 122, y - 300, 21, gold, heavy, 1)
    for j in Quest.all {
      let r = l.entry(j.i)
      let active = g.profile.log.active == j.i
      a.rect(
        r.minX, r.minY, r.width, r.height, j.color, 12, q.i == j.i ? 0.24 : over(r) ? 0.17 : 0.085)
      if q.i == j.i { a.rect(r.minX, r.minY, r.width, r.height, j.color, 12, 1, 1.6) }
      key(String(j.i + 1), r.minX + 26, r.midY, 24, true)
      a.text(j.title, r.minX + 57, r.midY - 10, 18, ivory, heavy, 0)
      a.text(j.npc + "  •  " + j.place, r.minX + 57, r.midY + 13, 13, j.color, bold, 0)
      a.text(
        g.status(j), r.maxX - 16, r.midY, 14, g.profile.log.quests[j.i].claimed ? 0x83fbd2 : cream,
        bold, 1)
      if active { a.diamond(r.minX, r.midY, 7, gold) }
    }
    a.text(
      tr(
        "1–8    Alegi misiunea      •      Esc    Înapoi",
        "1–8    Select quest      •      Esc    Back"), mid - 336, y + 284, 16, mist, bold)
    questIcon(q, x, y - 222, 73)
    a.text(q.npc + "    /    " + q.role, x, y - 115, 19, q.color, bold)
    a.text(q.title, x, y - 68, 35, ivory, heavy)
    story(q.goal, x, y - 14, 530, 20, ivory)
    a.line([x - 203, y + 59, x + 203, y + 59], q.color, 1, 0.5)
    let tip =
      st.claimed
      ? tr("Ai primit recompensa.", "Reward claimed.")
      : !st.started
        ? tr("Vorbește cu \(q.npc) în zona \(q.place).", "Talk to \(q.npc) in \(q.place).")
        : g.complete(q)
          ? tr("Întoarce-te la ", "Return to ") + q.npc
            + tr(" pentru recompensă.", " for your reward.")
          : tr("Progres    ", "Progress    ") + g.status(q)
    a.text(tip, x, y + 96, 18, cream, bold)
    a.coin(x, y + 146, 15)
    a.fit(q.prize + "   •   +\(q.heroXP) XP", x, y + 184, 525, 21, gold, heavy)
    button(
      l.back,
      selected
        ? tr("Oprește urmărirea", "Stop tracking")
        : !st.started || st.claimed ? tr("Găsește NPC-ul", "Find NPC") : tr("Urmărește", "Track"),
      "Enter")
  }
  func talk() {
    guard let i = g.dialogue else { return }
    let q = Quest.all[i]
    let st = g.profile.log.quests[i]
    let y = h / 2
    let x = mid + 112
    let ready = g.complete(q)
    a.rect(0, 0, w, h, ink, 0, 0.52)
    a.rect(mid - 477, y - 175, 954, 466, ink, 30, 0.98)
    a.rect(mid - 477, y - 175, 954, 466, q.color, 30, 0.75, 1.7)
    a.glow(mid - 294, y - 8, 229, q.color, 0.28)
    questIcon(q, mid - 304, y - 5, 105)
    a.text(q.npc, mid - 304, y + 137, 33, q.color, heavy)
    a.text(q.role, mid - 304, y + 171, 17, mist, bold)
    a.text(q.title, x, y - 108, 32, ivory, heavy)
    story(
      st.claimed
        ? tr("Îți mulțumesc pentru ajutor. Drum bun!", "Thanks for your help. Safe travels!")
        : ready
          ? tr("Ai reușit! Ia recompensa, e a ta.", "You did it! Here is your reward.")
          : st.started ? q.goal : q.line, x, y - 45,
      559, 20, cream)
    a.text(g.status(q), x, y + 72, 16, mist, bold)
    a.fit(q.prize + "   •   +\(q.heroXP) XP", x, y + 117, 540, 23, gold, heavy)
    button(
      l.respond,
      st.claimed
        ? tr("Încheie", "Finish")
        : ready
          ? tr("Ia recompensa", "Claim reward")
          : st.started ? tr("Urmărește", "Track") : tr("Acceptă", "Accept"),
      "Enter")
    a.text(tr("Esc    Înapoi", "Esc    Back"), mid - 304, y + 224, 16, mist, bold)
  }
  func labels(_ s: Scene) {
    if g.challenge { return }
    func name(_ v: V2, _ dy: Float, _ value: String, _ color: Int) {
      guard let p = s.screen(xyz(v, dy)) else { return }
      let x = D(p.x) * w
      let y = D(p.y) * h
      if x < 76 || x > w - 76 || y < 117 || y > h - 115 { return }
      if x < 240 && y < 504 { return }
      a.rect(x - 48, y - 15, 96, 29, ink, 10, 0.87)
      a.text(value, x, y, 15, color, heavy)
      a.poly([x - 5, y + 14, x + 5, y + 14, x, y + 19], color)
    }
    if let land = g.realm {
      if length(g.pos - land.stall) < 12 {
        name(land.stall, 3.29, land.vendorName, land.signature.hue)
      }
      if length(g.pos - Realm.shop) < 21 {
        name(Realm.shop, 4.41, tr("Alchimist", "Alchemist"), 0x7cffce)
      }
      return
    }
    if g.inCave {
      if length(g.pos-Jade.exit)<55 { name(Jade.exit,6.7,tr("Ieșire","Exit"),0xffcb67) }
      for v in Jade.veins where length(v.pos-g.pos)<17 && g.oreCooldown[v.id]<=0 {
        name(v.pos,3.13*v.scale+0.36,v.mineral.title,v.mineral.color)
      }
      return
    }
    if g.atHome && length(g.pos-Smithy.forge)<22 {name(Smithy.forge,5.33,tr("Forjă","Forgery"),gold)}
    if g.surface && g.land == .solar && length(g.pos-Smithy.hidden)<23 {name(Smithy.hidden,4.93,Smithy.master,gold)}
    if g.atHome && length(g.pos-Jade.door)<52 { name(Jade.door,6.6,Jade.title,0x7bffdc) }
    for (i,p) in g.land.guides.enumerated() where g.bodyLift<34 && length(g.pos-p)<32 {
      name(p,4.42,g.land.guidesByName[i],Domain.trailColors[i])
    }
    for (i,p) in Domain.shrines.enumerated() where g.bodyLift<50 && length(g.pos-p)<48 {
      name(p,6,g.openVault(i) ? g.land.vaultName(i) : tr("Sigilat • ","Sealed • ")+g.land.guidesByName[i+1],Domain.trailColors[i+1])
    }
    for (j, p) in g.land.locals.enumerated() where length(g.pos - p) < 23 {
      name(p, 3.98, g.land.people[j], g.land.color)
    }
    guard g.atHome else { return }
    if g.inTown && length(g.pos - V2(-10.4, -2.7)) < 10 {
      name(V2(-10.4, -2.7), 4.4, tr("Poțiuni", "Potions"), 0x73ffb2)
    }
    for v in Vein.all where length(v.pos - g.pos) < 17 && g.oreCooldown[v.id] <= 0 {
      name(v.pos, 3.13*v.scale+0.36, v.mineral.title, v.mineral.color)
    }
    for q in Quest.all where length(g.pos - q.pos) < 23 {
      let st = g.profile.log.quests[q.i]
      let mark = st.claimed ? "✓" : g.complete(q) ? "?" : st.started ? "◆" : "!"
      name(q.pos, q.i == 1 ? 3.26 : 2.96, mark + "  " + q.npc, q.color)
    }
    if g.profile.log.quests[6].started && !g.complete(Quest.all[6]) {
      for (i, v) in Quest.all[6].spots.enumerated() where length(g.pos - v) < 19 {
        name(v, 2.67, Quest.switches[i], gold)
      }
    }
  }
  func quickMenu() {
    for i in 0..<(g.inTown ? 7 : 6) {
      if g.challenge && i != 3 { continue }
      let r = l.shortcut(i)
      a.rect(r.minX, r.minY, r.width, r.height, ink, 10, over(r) ? 1 : 0.8)
      key(["J", "M", "L", "P", "O", "Y", "U"][i], r.minX + 22, r.midY, 25)
      a.text(
        [
          g.realm == nil ? tr("Misiuni", "Quests") : tr("Indicii", "Clues"),
          g.realm == nil ? tr("Hartă", "Map") : tr("Insulă", "Island"), tr("Salvări", "Saves"),
          tr("Setări", "Settings"), tr("Lumi", "Worlds"), tr("Alchimie", "Alchemy"),
          tr("Armuri", "Armor"),
        ][i], r.minX + 46, r.midY, 16,
        i == 4 ? 0x68ddff : i == 5 ? 0x86ffcd : i == 0 ? gold : ivory, bold, 0)
    }
    if !g.challenge, let name = g.closestNPC?.npc ?? g.altar.map({ Quest.switches[$0] }) {
      let r = l.interact
      a.rect(r.minX, r.minY, r.width, r.height, ink, 12, 0.94)
      key("Enter", r.minX + 48, r.midY, 65)
      a.text(
        g.altar == nil ? tr("Vorbește cu ", "Talk to ") + name : "Altar • " + name, r.midX + 40,
        r.midY, 17, gold,
        heavy)
    }
  }
}
extension Quest { var mapPos: V2 { i == 0 ? V2(-8, 0) : i == 1 ? V2(8, 0) : pos } }
