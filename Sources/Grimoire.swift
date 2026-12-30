import AppKit
import simd

extension Layout {
  var nickname: Rect { Rect(x: mid - 534, y: h / 2 + 234, width: 500, height: 59) }
  func land(_ i: Int) -> Rect {
    Rect(x: mid - 553 + D(i) * 378, y: h / 2 - 232, width: 350, height: 410)
  }
  var depart: Rect { Rect(x: mid - 203, y: h / 2 + 209, width: 406, height: 59) }
  func product(_ i: Int) -> Rect {
    Rect(x: mid + 31, y: h / 2 - 242 + D(i) * 45 + D(i / 3) * 21, width: 524, height: 41)
  }
  var trade: Rect { Rect(x: mid - 478, y: h / 2 + 169, width: 394, height: 61) }
}
extension Canvas {
  func fit(
    _ name: String, _ x: D, _ y: D, _ maxWidth: D, _ s: D, _ color: Int, _ font: String = heavy,
    _ align: D = 0.5
  ) {
    let measured = Self.label(name, s, color, font).1.width
    text(name, x, y, min(s, s * maxWidth / max(1, measured)), color, font, align)
  }
  func flask(_ i: Int) {
    let color = tinctures[i]
    glow(0, 0, 160, color, 0.45)
    circle(0, 15, 82, 0x383c55)
    circle(0, 15, 79, 0xb3edff, 4)
    rect(-28, -91, 56, 51, 0x477392, 6)
    rect(-22, -104, 44, 43, 0xae5938, 5)
    rect(-34, -84, 68, 17, 0xffb951, 5)
    local(0, 15) {
      c.addEllipse(in: Rect(x: -70, y: -70, width: 140, height: 140))
      c.clip()
      poly([-70, -18, -31, -27, 30, -12, 70, -20, 70, 81, -70, 81], color)
      poly([-70, 27, 0, 56, 70, 17, 70, 80, -70, 80], ink, 0.19)
      for j in 0..<6 { circle(D(j * 16 - 42), D(j % 3 * 16 - 8), D(2 + j % 3), ivory, 0, 0.75) }
    }
    line([-58, -5, -49, -24, -37, -34], ivory, 7, 0.83)
    star(52, -43, 22, ivory)
    circle(0, 29, 26, ink)
    if i == 0 {
      rect(-5, 13, 10, 32, color, 2)
      rect(-16, 24, 32, 10, color, 2)
    }
    if i == 1 { poly([2, 8, -13, 32, -1, 32, -6, 50, 14, 24, 4, 24, 11, 8], color) }
    if i == 2 { poly([0, 10, -15, 19, -12, 37, 0, 48, 12, 37, 15, 19], color) }
  }
  func token(_ i: Int, _ hue: Int, _ relic: Bool) {
    glow(0, 0, 155, hue, 0.6)
    for n in 0..<8 {
      local(0, 0, 1, D(n) * D.pi / 4) {
        if relic {
          poly([0, -124, -17, -77, 0, -49, 18, -77], n % 2 == 0 ? gold : hue)
        } else {
          diamond(0, -98, 6, gold)
        }
      }
    }
    circle(0, 0, 79, ink)
    circle(0, 0, 78, hue, 4)
    circle(0, 0, 66, gold, 1.33)
    sigil([Power.fire, .void, .thunder, .tide, .nature, .sun][i + (relic ? 3 : 0)], 0, 0, 47, hue)
  }
  func islet(_ land: Realm, _ time: D) {
    let col = land.hue
    let i = land.i
    let base = [0x3761a6, 0x8c3269, 0x9d3927, 0x9a4932, 0x272350, 0x2982ae][i]
    glow(0, -25, 154, col, 0.46)
    circle(0, -24, 79, col, 1.12, 0.91)
    circle(0, -24, 88, col, 1, 0.25)
    circle(45, -56, 34, col)
    if i == 2 { circle(45, -56, 30, ink) }
    var r = Random(36)
    for j in 0..<26 {
      let x = D(r.range(-146, 145))
      let y = D(r.range(-95, 54))
      star(x, y, D(r.range(1, 5)), j % 2 == 0 ? col : cream, 0.62 + 0.32 * sin(time * 3 + D(j)))
    }
    for d: D in [-1, 1] {
      local(112 * d, -7 + 9 * sin(time * 1.5 + d), 0.25) {
        poly([-85, 0, 0, 130, 81, 0], base)
        poly([-85, 0, 0, -26, 81, 0, 0, 21], col)
      }
    }
    local(0, sin(time * 1.31) * 4) {
      poly([-111, 22, -80, 65, -10, 100, 62, 71, 108, 22], base)
      poly([-111, 22, -45, 41, -10, 100, -80, 65], ink, 0.48)
      poly([108, 22, 23, 43, -10, 100, 62, 71], ink, 0.26)
      poly([-111, 22, -38, -4, 53, -5, 108, 22, 32, 45, -39, 43], col)
      poly([-111, 22, -38, 31, 17, 45, -39, 43], cream, 0.35)
      if i >= 3 {
        for j in -2...2 {
          let f = D(j)
          let center = f * 31
          let top = -95 + abs(f) * 28
          if i == 3 {
            poly(
              [
                center - 20, 24, center - 8, top + 25, center, top, center + 8, top + 25,
                center + 20, 24,
              ], base)
            diamond(center, top + 20, 8, gold)
          } else if i == 4 {
            rect(center - 11, top + 18, 22, 10 - top, base, 2)
            poly([center - 14, top + 18, center, top - 11, center + 14, top + 18], col)
            line([center, top + 34, center, 14], col, 4)
          } else {
            poly([center - 24, 24, center + f * 15, top, center + 22, 21], base)
            poly([center - 24, 24, center + f * 15, top, center, 15], ivory)
          }
        }
      } else if i == 0 {
        for d: D in [-1, 1] {
          poly([22 * d, 39, 48 * d, 33, 37 * d, 92, 23 * d, 112], 0x5ccfff, 0.87)
          line([23 * d, 44, 22 * d, 90], ivory, 2, 0.9)
        }
        for n in -2...2 {
          let x = D(n) * 30
          let h = D(79 - abs(n) * 24)
          poly([x - 22, 23, x, -h, x + 24, 23], base)
          poly([x - 22, 23, x, -h, x - 4, 9], ivory, 0.9)
          poly([x, -h, x + 18, 19, x + 7, 7], 0x82f5ff)
        }
      } else if i == 1 {
        line([-6, 32, -12, 15, 4, -8, 2, -52], 0x512138, 14)
        for d: D in [-1, 1] {
          line([0, 0, 34 * d, -9, 59 * d, -36], 0x512138, 6)
          for j in 0..<7 {
            let x = D(j) * 11 * d
            let y = D(j) * 5 - 48
            circle(x, y, 26 - D(j), base)
            circle(x, y - 9, 23 - D(j), j % 2 == 0 ? 0xff8bba : 0xffbcce)
          }
        }
        for _ in 0..<13 { circle(D(r.range(-75, 78)), D(r.range(-28, 26)), 2, ivory) }
      } else {
        for n in -2...2 {
          let x = D(n) * 34
          let h = D(66 - abs(n) * 23)
          let pts: [D] = [x - 29, 24, x - 9, -h, x + 11, -h, x + 32, 24]
          poly(pts, 0x44213d)
          poly([x - 9, -h, x + 11, -h, x + 23, 4, x, -h + 29], 0xff6423)
          line([x - 10, -h, x + 11, -h], gold, 5)
        }
        poly([-11, 20, 17, 16, 5, 32, 28, 45, 0, 104, -2, 49, -21, 29], 0xff6143)
        line([-2, 22, -12, 28, 12, 48, 0, 95], gold, 4)
      }
      star(-96, 35, 9, ivory)
    }
  }
}
extension HUD {
  func rename() {
    let y = h / 2
    backdrop(0x6fccf1, mid, y)
    portrait(g.race, mid, y - 198, 72)
    a.text(tr("Numele eroului", "Hero name"), mid, y - 82, 36, ivory, heavy)
    a.rect(mid - 274, y - 31, 548, 74, ink, 14)
    a.rect(mid - 274, y - 31, 548, 74, gold, 14, 0.94, 1.7)
    a.fit(
      g.draft.isEmpty ? tr("Scrie un nume…", "Type a name…") : g.draft, mid, y + 6, 506, 29,
      g.draft.isEmpty ? mist : ivory)
    a.text(
      tr(
        "Salvarea \(g.slot+1)     •     \(g.draft.count) / 18 caractere",
        "Save \(g.slot+1)     •     \(g.draft.count) / 18 characters"), mid, y + 84, 16, mist)
    button(
      l.resume, tr("Salvează", "Save"), "Enter", false,
      !g.draft.trimmingCharacters(in: .whitespaces).isEmpty)
    a.text(tr("Esc    Anulează", "Esc    Cancel"), mid, y + 245, 17, cream)
  }
  func lands() {
    let y = h / 2
    let chosen = Realm(i: g.realmChoice)
    backdrop(chosen.hue, mid, y - 110)
    a.text(tr("Dincolo de văl", "Beyond the veil"), mid - 553, y - 307, 40, cream, titleFont, 0)
    a.text(
      tr(
        "DIMENSIUNI    •    \(g.profile.journey5.opened.count) / 6",
        "DIMENSIONS    •    \(g.profile.journey5.opened.count) / 6"), mid + 553, y - 309, 17, gold,
      heavy, 1, 1, 2)
    a.text(
      tr(
        "Urmează săgeata și apasă Enter la poartă. În fiecare lume, aprinde două rune și invocă gardianul la altar.",
        "Follow the arrow and press Enter at the gate. Light both runes in each world and summon its guardian at the altar."
      ),
      mid - 552, y - 263, 17, mist, medium, 0)
    pager()
    for land in Realm.all.dropFirst(g.realmOffset).prefix(3) {
      let i = land.i
      let r = l.land(i % 3)
      let x = r.midX
      let t = r.minY
      let c = land.hue
      let on = i == chosen.i
      let open = g.profile.journey5.opened.contains(i)
      a.rect(r.minX, t, r.width, r.height, ink, 25, 0.98)
      a.rect(r.minX, t, r.width, r.height, c, 25, on ? 0.17 : over(r) ? 0.12 : 0.034)
      a.rect(r.minX, t, r.width, r.height, c, 25, on ? 1 : 0.35, on ? 2.25 : 1)
      key(String(i % 3 + 1), r.minX + 31, t + 30, 28, !on)
      let defeated = g.profile.journey5.defeated.contains(i)
      a.text(
        defeated
          ? tr("CUCERITĂ", "CONQUERED")
          : open ? tr("PORTAL ACTIV", "ACTIVE PORTAL") : tr("NEDESCOPERITĂ", "UNDISCOVERED"),
        r.maxX - 21, t + 30, 12, c,
        heavy, 1, 1, 1.63)
      a.local(x, t + 136, 0.97) { a.islet(land, D(g.age) + D(i)) }
      a.text(land.title, x, t + 266, 25, ivory, heavy)
      a.text(
        open
          ? tr("Gardian    •    ", "Guardian    •    ") + land.boss.name
          : World.regions[land.zone].name, x, t + 296, 17,
        c, bold)
      a.line([x - 135, t + 318, x + 135, t + 318], c, 1, 0.45)
      a.text(open ? (i >= 3 ? land.rumor : land.secret) : land.clue, x, t + 342, 15, cream, medium)
      let found = g.profile.owned.contains(land.prize)
      a.text(
        (found ? "✓   " : "") + land.prize.name + "   •   " + land.relic, x, t + 376, 16, gold, bold
      )
    }
    let open = g.profile.journey5.opened.contains(chosen.i)
    button(
      l.depart,
      g.realm != nil
        ? tr("Continuă", "Continue")
        : open ? tr("Călătorește", "Travel") : tr("Arată traseul", "Show route"), "Enter")
    a.text(
      g.realm != nil
        ? tr(
          "I   Revino în sat ca să schimbi dimensiunea", "I   Return to town to change dimensions")
        : tr(
          "1–3    Alegi lumea      •      Esc    Înapoi",
          "1–3    Choose world      •      Esc    Back"), mid, y + 314, 16, mist, bold)
  }
  func alchemy() {
    let x = mid - 281
    let y = h / 2
    let idx = g.marketChoice
    let n = idx % 3
    let color = idx < 3 ? tinctures[n] : idx < 6 ? runeColors[n] : Realm(i: n).hue
    backdrop(color, x, y)
    money()
    let title = g.realm?.shopName ?? tr("Alchimia din Kitsu", "Kitsu Alchemy")
    a.text(title, mid - 554, y - 306, 35, ivory, titleFont, 0)
    a.text(
      tr("Poțiuni   /   Vrăji   /   Relicve", "Potions   /   Enchantments   /   Relics"), mid + 34,
      y - 282, 23, ivory, heavy, 0)
    let titles = elixirs + runes + Realm.all.prefix(3).map { $0.relic }
    for i in 0..<9 {
      let k = i % 3
      let r = l.product(i)
      let col = i < 3 ? tinctures[k] : i < 6 ? runeColors[k] : Realm(i: k).hue
      a.rect(r.minX, r.minY, r.width, r.height, col, 10, i == idx ? 0.23 : over(r) ? 0.17 : 0.09)
      if i == idx { a.rect(r.minX, r.minY, r.width, r.height, col, 10, 1, 1.52) }
      key(String(i + 1), r.minX + 24, r.midY, 25, true)
      a.local(r.minX + 70, r.midY, 0.152) {
        if i < 3 { a.flask(k) } else { a.token(k, col, i > 5) }
      }
      a.text(titles[i], r.minX + 108, r.midY, 18, ivory, heavy, 0)
      if i < 3 {
        a.text("×\(g.profile.journey5.potions[k])", r.maxX - 136, r.midY, 16, col, bold, 1)
      }
      let state =
        i < 3
        ? String(prices[i])
        : i < 6
          ? (g.profile.rune == k ? tr("Aplicată", "Applied") : "450")
          : g.profile.relic == k
            ? tr("Activă", "Active")
            : g.profile.journey5.defeated.contains(k)
              ? tr("Deținută", "Owned") : tr("Blocată", "Locked")
      if Int(state) != nil { a.coin(r.maxX - 79, r.midY, 11) }
      a.text(state, r.maxX - 19, r.midY, 16, col, bold, 1)
    }
    a.local(x, y - 117 + sin(D(g.age) * 2) * 5, 1.18) {
      if idx < 3 { a.flask(n) } else { a.token(n, color, idx >= 6) }
    }
    a.text(titles[idx], x, y + 52, 33, ivory, heavy)
    let desc = [
      tr("Refaci 65 de puncte de viață.", "Restore 65 HP."),
      tr("+60% daune timp de 22 de secunde.", "+60% damage for 22 seconds."),
      tr("Reduci daunele primite cu 55% timp de 20 s.", "Take 55% less damage for 20 seconds."),
      tr("+30% daune pentru arma echipată.", "+30% damage for your equipped weapon."),
      tr("Refaci 3 viață la fiecare lovitură directă.", "Restore 3 HP with each direct hit."),
      tr("Arcul electric sare spre încă două ținte.", "Lightning arcs to two more targets."),
    ]
    a.text(idx < 6 ? desc[idx] : Realm(i: n).effect, x, y + 94, 18, color, bold)
    let unlocked = g.profile.journey5.defeated.contains(n)
    let rune = g.profile.rune.map { runes[$0] } ?? tr("fără vrajă", "no enchantment")
    let hint =
      idx < 3
      ? tr(
        "Folosește tasta \(idx+1) în luptă. Pauză comună de 4 s.",
        "Press \(idx+1) in battle. Shared cooldown of 4 s.")
      : idx < 6
        ? tr("Înlocuiești vraja de pe ", "Replace the enchantment on ") + g.profile.weapon.name
          + "  •  " + rune
        : unlocked
          ? tr("Poți purta o singură relicvă.", "Only one relic can be equipped.")
          : tr("Învinge gardianul din ", "Defeat the guardian of ") + Realm(i: n).title
    a.text(hint, x, y + 130, 15, mist, bold)
    button(
      l.trade,
      idx < 3
        ? tr("Cumpără", "Buy") : idx < 6 ? tr("Aplică vraja", "Enchant") : tr("Echipează", "Equip"),
      "Enter", false,
      idx < 6 ? (idx < 3 || g.profile.rune != n) : unlocked && g.profile.relic != n)
    a.text(g.marketMessage, x, y + 281, 17, gold, heavy)
    backButton(tr("Înapoi", "Back"), "Esc")
  }
}
extension HUD {
  func compass(_ land: Realm) {
    let x = w - 104
    let y: D = 208
    a.circle(x, y, 73, ink, 0, 0.92)
    a.circle(x, y, 69, land.hue, 1.5)
    a.local(x, y, 1.59, -D(g.cam)) {
      a.circle(0, 0, 40, land.hue, 0, 0.18)
      a.circle(0, 0, 40, land.hue, 0.65)
      for (i, p) in land.locks.enumerated() {
        a.diamond(D(p.x), D(p.y), 2.8, g.expedition!.switches.contains(i) ? 0x72ffb3 : gold)
      }
      a.star(0, -21, 5, land.hue)
      a.diamond(-5, 26, 3, 0x70ffcc)
      for e in g.monsters where e.life > 0 {
        a.circle(D(e.pos.x), D(e.pos.y), e.kind.guardian ? 3.7 : 1.8, 0xff5657)
      }
      a.local(D(g.pos.x), D(g.pos.y), 1, D(g.cam)) {
        a.poly([-3.6, 3.6, 0, -5.2, 3.6, 3.6, 0, 1.8], ivory)
      }
    }
    a.rect(x - 73, y + 64, 146, 34, ink, 10, 0.93)
    a.text(tr("M    Hartă", "M    Map"), x, y + 81, 15, land.hue, heavy)
  }
  func voyageHUD() {
    if let trip = g.expedition {
      let land = trip.land
      if let boss = g.monsters.first(where: { $0.kind.guardian && $0.life > 0 }) {
        a.rect(mid - 205, 19, 410, 70, ink, 14, 0.93)
        a.text(boss.kind.name, mid - 185, 40, 19, land.hue, heavy, 0)
        a.text("\(Int(boss.life)) / \(Int(boss.maxLife))", mid + 186, 40, 15, cream, bold, 1)
        a.rect(mid - 185, 58, 370, 13, 0x492d4a, 6)
        a.rect(mid - 185, 58, 370 * D(boss.life / boss.maxLife), 13, land.hue, 6)
      } else {
        a.rect(mid - 154, 19, 308, 60, ink, 15, 0.94)
        a.text(land.title, mid, 40, 19, land.hue, heavy)
        a.text(
          trip.won
            ? tr("Gardian învins", "Guardian defeated")
            : tr("Rune   \(trip.switches.count) / 2", "Runes   \(trip.switches.count) / 2"), mid,
          63, 14, cream,
          bold)
      }
      if g.opts.showRadar { compass(land) }
    }
    if g.locked {
      a.circle(mid, h / 2, 6, ink, 2)
      a.circle(mid, h / 2, 5, ivory, 1.6)
      a.circle(mid, h / 2, 1.6, gold)
      a.rect(w - 203, h - 166, 174, 27, ink, 10, 0.82)
      a.text("Tab    •    Shift Lock", w - 116, h - 152, 14, cream, bold)
    }
    if let name = g.newPrompt {
      let r = l.interact
      a.rect(r.minX, r.minY, r.width, r.height, ink, 14, 0.94)
      key("Enter", r.minX + 46, r.midY, 63)
      a.fit(name, r.midX + 34, r.midY, 174, 17, gold)
    }
    let py: D = g.challenge ? 151 : 340
    if g.profile.journey5.potions.contains(where: { $0 > 0 }) || g.potionCD > 0 || g.ward > 0
      || g.fury > 0
    {
      a.rect(w - 202, py - 15, 177, 61, ink, 12, 0.88)
      for i in 0..<3 {
        let x = w - 171 + D(i) * 57
        a.local(x, py + 6, 0.159) { a.flask(i) }
        let remaining = [g.potionCD, g.fury, g.ward][i]
        let word = remaining > 0 ? "\(Int(ceil(remaining)))s" : "×\(g.profile.journey5.potions[i])"
        a.text("\(i+1)  " + word, x, py + 32, 13, tinctures[i], heavy)
      }
    }
  }
}
extension HUD {
  func realmMap(_ land: Realm) {
    let x = mid - 256
    let y = h / 2
    let col = land.hue
    backdrop(col, x, y)
    a.text(
      tr("HARTA DIMENSIUNII", "DIMENSION MAP"), mid - 554, y - 315, 23, cream, titleFont, 0, 1, 2)
    a.local(x, y + 8, 6.42) {
      a.circle(0, 0, 43.5, ink)
      a.circle(0, 0, 42, col, 0.46)
      a.circle(0, 0, 40, col, 0, 0.14)
      for j in 0..<72 {
        a.local(0, 0, 1, D(j) * D.pi / 36) {
          a.line([0, -42, 0, j % 6 == 0 ? -39 : -40.8], col, 0.26, 0.9)
        }
      }
      for p in land.rocks {
        let u = D(p.x)
        let v = D(p.y)
        a.poly([u - 2.5, v + 1, u, v - 3.8, u + 2.5, v + 1], col, 0.55)
        a.poly([u, v + 1, u, v - 3.8, u + 2.5, v + 1], ink, 0.41)
      }
      a.circle(0, -21, 10, col, 0.32, 0.85)
      a.star(0, -21, 4, col)
      if let goal = g.trackedPoint {
        let n = Int(length(goal - g.pos) / 2)
        for j in 0..<n {
          let v = g.pos + (goal - g.pos) * (Float(j) / Float(n))
          a.circle(D(v.x), D(v.y), 0.31, gold)
        }
      }
      for (i, p) in land.locks.enumerated() {
        let on = g.expedition?.switches.contains(i) == true
        a.diamond(D(p.x), D(p.y), 3.2, on ? 0x64efab : gold)
        a.text(on ? "✓" : String(i + 1), D(p.x), D(p.y), 2.7, ink, heavy)
      }
      a.local(-5, 26, 0.025) { a.flask(0) }
      if g.profile.owned.contains(land.signature) {
        a.circle(D(land.stall.x), D(land.stall.y), 2.8, ink)
        a.diamond(D(land.stall.x), D(land.stall.y), 2.2, land.signature.hue)
      }
      for foe in g.monsters where foe.life > 0 {
        a.circle(D(foe.pos.x), D(foe.pos.y), foe.kind.guardian ? 2.1 : 1, 0xff6252)
      }
      a.local(D(g.pos.x), D(g.pos.y), 1, D(g.cam)) {
        a.poly([-1.7, 1.7, 0, -2.7, 1.7, 1.7, 0, 0.8], ivory)
      }
    }
    a.text(
      tr(
        "◆   Rune        ✦   Altar        ●   Inamici        ▲   Tu",
        "◆   Runes        ✦   Altar        ●   Enemies        ▲   You"), x, y + 323, 16, cream, bold
    )
    let u = mid + 309
    a.local(u, y - 209, 0.91) { a.islet(land, D(g.age)) }
    a.text(land.title, u, y - 63, 34, ivory, heavy)
    a.text(
      tr("GARDIAN   /   ", "GUARDIAN   /   ") + land.boss.name.uppercased(), u, y - 14, 16, col,
      heavy, 0.5, 1, 2)
    a.text(
      tr(
        "Aprinde ambele rune, apoi apasă Enter la altar.",
        "Light both runes, then press Enter at the altar."), u, y + 33, 18, cream, bold)
    a.text(
      tr("Y   Poțiuni lângă tabăra din sud", "Y   Potions near the southern camp"), u, y + 66, 16,
      mist, bold)
    a.line([u - 171, y + 88, u + 171, y + 88], col, 1, 0.6)
    if land.i < 3 {
      a.text(
        (g.profile.owned.contains(land.prize) ? "✓   " : "") + land.prize.name, u, y + 113, 21,
        gold, heavy)
      a.text(land.secret, u, y + 141, 16, cream, bold)
    } else {
      a.text(
        (g.profile.journey5.defeated.contains(land.i) ? "✓   " : "")
          + tr("Prima victorie   •   4000 și +5% atac", "First win   •   4000 and +5% attack"), u,
        y + 127, 18, gold, heavy)
    }
    a.text(land.vendorName + "   •   " + land.signature.name, u, y + 180, 19, col, heavy)
    a.fit(land.rumor, u, y + 210, 450, 17, cream, bold)
    backButton(tr("Închide harta", "Close map"), "M")
  }
}
