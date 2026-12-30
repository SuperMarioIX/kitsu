import AppKit

extension Layout {
  var race: Rect { Rect(x: 30, y: 115, width: 157, height: 37) }
  var book: Rect { Rect(x: 30, y: 161, width: 157, height: 37) }
  var portal: Rect { Rect(x: 30, y: 207, width: 157, height: 37) }
  var close: Rect { Rect(x: w - 166, y: 35, width: 128, height: 41) }
  func action(_ i: Int) -> Rect {
    Rect(x: mid - 273 + D(i) * 108, y: h - 103, width: 103, height: 89)
  }
}
extension HUD {
  func skillSummary(_ power: Power) -> String {
    zip(skillLabels, g.profile.skillUnlocks(power)).map { "\($0) \($1)" }.joined(separator: "    ")
  }

  func status() {
    for i in 0..<(g.inTown ? 3 : 2) {
      let r = [l.race, l.book, l.portal][i]
      let c = [g.race.color, ivory, gold][i]
      a.rect(r.minX, r.minY, r.width, r.height, ink, 11, over(r) ? 1 : 0.85)
      key(["R", "K", "H"][i], r.minX + 22, r.midY, 25)
      a.text(
        [g.race.name, tr("Abilități", "Skills"), "Asterion"][i], r.minX + 46, r.midY + 1, 16, c,
        bold, 0)
    }
    if let raid = g.trial, let e = g.monsters.first {
      a.rect(mid - 235, 19, 470, 83, ink, 20, 0.95)
      a.text(g.apex ? "NADIR" : "ASTERION", mid - 207, 44, 19, gold, heavy, 0, 1, 1.2)
      a.text(
        tr("Faza \(raid.phase) / \(g.apex ? 4:3)", "Phase \(raid.phase) / \(g.apex ? 4:3)"),
        mid + 205, 44, 16, ivory, heavy, 1)
      a.rect(mid - 207, 61, 414, 13, 0x50334e, 6)
      a.rect(mid - 207, 61, 414 * D(max(0, e.life / e.maxLife)), 13, 0xfe5971, 6)
      for i: D in (g.apex ? [-103.5, 0, 103.5] : [-69, 69]) { a.rect(mid + i, 60, 3, 15, ink) }
      a.text("\(Int(max(0,e.life))) / \(Int(e.maxLife))", mid, 87, 13, cream, bold)
    }
  }
  func actions(_ p: Power) {
    let town = g.inTown
    if town {
      a.rect(w - 300, h - 106, 277, 76, ink, 15, 0.88)
      a.text(tr("K   Abilități", "K   Skills"), w - 162, h - 84, 16, p.shade, heavy)
      let hint: String
      if g.profile.readyForTrial {
        hint = tr("H   Înfruntă-l pe Asterion", "H   Face Asterion")
      } else if let next = g.profile.skillUnlocks(p).firstIndex(where: { $0 > g.profile.ranks[p.i] }
      ) {
        hint =
          skillLabels[next] + "   " + p.skill(next, g.etherUp)
          + tr("   •   Niv. ", "   •   Lv. ") + String(p.skillLevels[next])
      } else if g.isDragon {
        hint = tr(
          "F   Zbor   •   T   Alfa   •   TT   Hibrid",
          "F   Flight   •   T   Alpha   •   TT   Hybrid")
      } else {
        hint = g.etherUp ? tr("T   Timp oprit", "T   Time Stop") : skillSummary(p)
      }
      a.fit(hint, w - 162, h - 53, 254, 16, cream, bold)
      return
    }
    let levels = g.profile.skillUnlocks(p)
    let mainCount = g.maxAbilities
    for i in 0..<(mainCount + 2) {
      let skill = i < mainCount
      let j = i - mainCount
      let secs =
        skill
        ? (i == 0 && !g.etherUp && !g.isDragon ? g.specialCD : g.cooldowns[i])
        : j == 0 ? g.nova : g.dashCD
      let dragonSkill = g.isDragon ? DragonSkill(rawValue: i) : nil
      let total: Float = dragonSkill?.recovery ?? (skill ? skillTimers[i] : j == 0 ? 7 : g.dashTime)
      let threshold = levels.indices.contains(i) ? levels[i] : 0
      let locked = g.profile.ranks[p.i] < threshold
      let c = locked ? mist : skill ? p.shade : cream
      let x = skill ? l.action(i).midX : w - 172 + D(j) * 91
      let y = h - 70
      a.circle(x, y, 32, ink, 0, 0.95)
      a.circle(x, y, 28, c, 2.7, locked ? 0.27 : 1, max(0, 1 - D(secs / total)))
      let k = skill ? skillLabels[i] : j == 0 ? "F" : "Shift"
      a.text(
        secs > 0 ? String(format: "%.1f", secs) : k, x, y, secs > 0 || k == "Shift" ? 15 : 20, c,
        heavy)
      let name =
        dragonSkill == .flight
        ? (g.flight ? tr("Aterizare", "Land") : DragonSkill.flight.name)
        : dragonSkill == .alpha && g.transformed
          ? tr("Revino", "Revert")
          : skill
            ? dragonSkill?.name(in: g.currentForm) ?? p.skill(i, g.etherUp)
            : j == 0 ? tr("Undă", "Wave") : tr("Eschivă", "Dodge")
      let width: D = skill ? 104 : 86
      a.rect(x - width / 2, h - 37, width, 23, ink, 9, 0.92)
      a.text(
        locked ? tr("Niv. \(threshold)", "Lv. \(threshold)") : name, x, h - 26,
        name.count > 12 ? 11 : 12, c, bold)
    }
  }
  func backdrop(_ color: Int, _ x: D, _ y: D) {
    a.gradient(Rect(x: 0, y: 0, width: w, height: h), [0x0f1127, 0x211a39, 0x0e1227])
    a.glow(x, y, 442, color, 0.21)
    var rng = Random(45)
    for i in 0..<175 {
      let x = D(rng.next()) * w
      let y = D(rng.next()) * h
      a.star(
        x, y, D(rng.range(1, 5)), i % 2 == 0 ? color : ivory,
        0.45 + sin(D(g.age) * 1.8 + D(i)) * 0.32)
    }
  }
  func portrait(_ race: Race, _ x: D, _ y: D, _ size: D) {
    a.local(x, y, size / 100) {
      let c = race.color
      if race.i >= 6 {
        for j in 0..<(race.i - 2) {
          a.local(0, 0, 1, D(j) * 2 * D.pi / D(race.i - 2)) { a.diamond(0, -117, 14, c) }
        }
      }
      if [.angel, .divine, .demon, .sylph, .phoenix, .drake, .seraph, .primordial].contains(race) {
        for d: D in [-1, 1] {
          for i in 0..<5 {
            let f = D(i)
            a.poly(
              [
                d * 45, 31, d * (151 - 9 * f), -94 + f * 36, d * (114 - f * 6), -46 + f * 29,
                d * 50, 52,
              ], c, 0.65)
          }
        }
      }
      a.foxMask(0, 8, 96)
      if race == .mutant || race == .demon || race == .leviathan {
        for d: D in [-1, 1] {
          a.poly([d * 58, -17, d * 93, -35, d * 103, -96, d * 119, -28, d * 70, 3], c)
        }
      }
      if race == .zombie {
        a.line([-78, 25, 56, -43], 0x417859, 19)
        for i: D in [-1, 0, 1] {
          a.line([i * 26 - 13, -22 - i * 13, i * 26 - 2, 1 - i * 13], c, 4)
        }
      }
      if race == .angel || race == .divine || race == .seraph {
        a.local(0, -104) {
          a.c.scaleBy(x: 1, y: 0.27)
          a.circle(0, 0, 62, c, 9)
        }
      }
      if race == .primordial {
        for j in -2...2 {
          let x = D(j) * 24
          a.poly([x - 14, -56, x, -110 + D(abs(j)) * 13, x + 14, -56, x, -41], c)
          a.diamond(x, -67, 7, cream)
        }
        a.star(0, -13, 24, c)
        a.star(0, -13, 10, ink)
      }
      if race == .leviathan {
        for j in 0...2 {
          let y = D(j) * 17
          for s: D in [-1, 1] { a.poly([s * 42, y, s * 119, y - 37, s * 79, y + 1], c) }
        }
      }
      if race == .divine || race == .seraph {
        a.star(0, -30, 24, c)
        a.star(0, -30, 12, ivory)
      }
    }
  }
  func races() {
    let x = mid - 267
    let y = h / 2
    let spin = g.reveal > 0
    let race = spin ? Race.allCases[Int(g.age * 19) % Race.allCases.count] : g.choice
    let c = race.color
    backdrop(c, x, y)
    let pity = g.profile.racePity
    let pool = g.profile.racePool
    guaranteeBar(pity)
    a.text(tr("RASE", "RACES"), 54, 53, 32, gold, titleFont, 0)
    money()
    a.text(
      spin
        ? tr("Se alege rasa…", "Rolling race…")
        : tr("Rasă activă   •   ", "Active race   •   ") + g.race.name, mid - 259, y - 278, 19,
      cream,
      bold)
    a.text(tr("Șanse la roll", "Roll odds"), mid + 106, y - 273, 27, ivory, heavy, 0)
    let hintOdds = oddsHint(
      pity,
      tr(
        "1–6   Detalii    •    =   Salvează rasa înainte de roll",
        "1–6   Details    •    =   Save your race before rolling"))
    a.fit(hintOdds, mid + 106, y - 241, 458, 15, pity.guaranteed == nil ? mist : gold, bold, 0)
    pager()
    for r in Race.allCases.dropFirst(g.raceOffset).prefix(6) {
      let row = l.zone(r.i % 6)
      let active = !spin && g.race == r
      let alpha: D = race == r ? 0.21 : over(row) ? 0.16 : 0.075
      a.rect(row.minX, row.minY, row.width, row.height, r.color, 12, alpha)
      if r == race { a.rect(row.minX, row.minY, row.width, row.height, r.color, 12, 0.9, 1.5) }
      a.text(String(r.i % 6 + 1), row.minX + 24, row.midY, 16, mist, bold)
      portrait(r, row.minX + 74, row.midY, 21)
      a.text(r.name, row.minX + 124, row.midY - 9, 19, r.color, heavy, 0)
      a.text(r.rarity, row.minX + 124, row.midY + 13, 14, ivory, medium, 0)
      a.text(
        (active ? tr("Activă    •    ", "Active    •    ") : "") + pool.chance(r),
        row.maxX - 22,
        row.midY, 15, active ? gold : mist, bold, 1)
    }
    a.circle(x, y - 80, 164, c, 1.5, 0.48)
    a.circle(x, y - 80, 157, c, 1, 0.41)
    for i in 0..<12 {
      a.local(x, y - 80, 1, D(i) * D.pi / 6 + D(g.age) * 0.23) { a.diamond(0, -164, 6, c) }
    }
    portrait(race, x, y - 63 + sin(D(g.age) * 2) * 4, 125)
    if !spin && pity.previous != nil && g.choice == g.race {
      a.text(tr("✦   PITY ATINS   ✦", "✦   PITY REACHED   ✦"), x, y + 343, 15, gold, heavy)
    }
    a.text(race.name, x, y + 129, 38, c, heavy)
    a.text(race.benefit, x, y + 172, 17, ivory, bold)
    button(l.buy, spin ? "Roll…" : "Roll   ·   150", "R", false, !spin && g.raceCostOK)
    let hint =
      g.raceCostOK
      ? tr(
        "Ai o singură rasă. Poți extrage din nou aceeași rasă.",
        "One race at a time. You may roll the same race again.")
      : g.profile.money < 150
        ? tr("Ai nevoie de 150 de bani.", "You need 150 coins.")
        : tr("Păstrează banii pentru prima putere.", "Keep enough coins for your first power.")
    a.text(hint, x, y + 311, 15, mist, bold)
    backButton(tr("Înapoi în sat", "Back to town"), "Esc")
  }
  func book() {
    let x = mid - 280
    let y = h / 2
    let p = g.power ?? .wind
    let c = p.shade
    backdrop(c, x, y)
    a.text(tr("ABILITĂȚI", "SKILLS"), 54, 53, 32, gold, titleFont, 0)
    if g.power == nil {
      a.text(
        tr(
          "În sat, apasă G și apoi R pentru prima putere.",
          "Press G then R in town for your first power."), mid, y, 24, cream, bold)
    } else {
      let rank = g.profile.ranks[p.i]
      a.crystal(p, x, y - 94 + 6 * sin(D(g.age) * 2), 127)
      a.text(g.profile.title(p), x, y + 83, 39, c, heavy)
      a.text(
        tr("\(p.rarity)   •   Măiestrie \(rank) / 500", "\(p.rarity)   •   Mastery \(rank) / 500"),
        x, y + 125, 18, ivory, bold)
      a.rect(x - 188, y + 148, 376, 6, 0x464057, 3)
      a.rect(x - 188, y + 148, max(3, 376 * D(rank) / D(Profile.cap)), 6, c, 3)
      let scale = String(format: "%.2f×", g.profile.masteryMultiplier(p))
      let atk = Int(g.profile.dmg(p))
      a.fit(
        tr("ATC \(atk)   •   \(scale) față de niv. 1", "ATK \(atk)   •   \(scale) level 1 damage"),
        x, y + 180, 464, 18, ivory, heavy)
      a.fit(
        rank == Profile.cap
          ? tr("Măiestrie maximă", "Max mastery")
          : tr(
            "+3 niveluri pe inamic    •    \(g.profile.xp[p.i]) / \(g.profile.needed(p)) XP din rolluri",
            "+3 levels per foe    •    \(g.profile.xp[p.i]) / \(g.profile.needed(p)) roll XP"),
        x, y + 211, 472, 16, c, bold)
      if g.isDragon {
        let mastery = g.dragonMastery
        let label =
          rank < DragonSkill.alpha.level
          ? tr("La nivelul \(DragonSkill.alpha.level)", "At level \(DragonSkill.alpha.level)")
          : tr("Daune primite", "Damage taken")
        let alpha = percent(mastery.reduction(.alpha))
        let hybrid = percent(mastery.reduction(.hybrid))
        a.rect(x - 220, y + 232, 440, 60, c, 13, 0.12)
        a.fit(
          tr(
            "\(label)   •   Alfa −\(alpha)   /   Hibrid −\(hybrid)",
            "\(label)   •   Alpha −\(alpha)   /   Hybrid −\(hybrid)"), x, y + 249, 424, 16, ivory,
          heavy)
        let bonus = percent(mastery.damageBonus)
        a.fit(
          tr(
            "Ambele forme   •   +\(bonus) daune la transformare",
            "Both forms   •   +\(bonus) extra damage while transformed"), x, y + 274, 424, 15,
          cream, bold)
      } else {
        a.fit(
          g.etherUp
            ? tr("Razele lovesc acum și inamicii din jur.", "Rays now hit nearby enemies too.")
            : p.text, x, y + 261, 470, 16, cream, medium)
      }
      let left = mid + 18
      let heading = g.currentForm?.name ?? tr("Arsenalul tău", "Your arsenal")
      a.text(heading, left, y - 271, 27, ivory, heavy, 0)
      for (i, threshold) in g.profile.skillUnlocks(p).enumerated() {
        let cy = g.isDragon ? y - 210 + D(i) * 80 : y - 192 + D(i) * 90
        let skill = g.isDragon ? DragonSkill(rawValue: i) : nil
        let recovery = skill?.recovery ?? skillTimers[i]
        let unlocked = rank >= threshold
        a.rect(left, cy - 40, 550, 78, c, 14, unlocked ? 0.16 : 0.066)
        key(skillLabels[i], left + 33, cy)
        a.text(
          skill?.name(in: g.currentForm) ?? p.skill(i, g.etherUp), left + 69, cy - 14, 19,
          unlocked ? c : mist, heavy, 0)
        a.text(
          tr(
            "Niv. \(threshold)   •   \(Int(recovery)) s",
            "Lv. \(threshold)   •   \(Int(recovery)) s"), left + 529, cy - 14, 15,
          unlocked ? cream : mist, bold, 1)
        a.fit(
          skill?.detail(in: g.currentForm) ?? p.hint(i, g.etherUp), left + 69, cy + 14, 462, 15,
          ivory, medium, 0)
      }
      if !g.etherUp && !g.isDragon {
        a.text(
          p.hasCombo
            ? tr(
              "Atacă rapid de 3 ori pentru o explozie.", "Land a rapid three-hit combo for a blast."
            ) : tr("4   Schimbă între putere și armă.", "4   Switch between weapon and power."),
          left, y + 177,
          16, mist, medium, 0)
      }
    }
    backButton(tr("Înapoi la joc", "Back to game"), "Esc")
  }
  func gate() {
    let won = g.mode == .victory
    let up = g.profile.progress.awakened
    let ready = g.profile.readyForTrial
    let y = h / 2
    let col = up ? 0x87ffed : 0xff9861
    backdrop(col, mid, y - 90)
    a.glow(mid, y - 137, 248, col, 0.61)
    a.circle(mid, y - 137, 118, ink)
    a.circle(mid, y - 137, 120, col, 6)
    for i in 0..<24 {
      a.local(mid, y - 137, 1, D(i) * D.pi / 12 + D(g.age) * 0.1) {
        a.diamond(0, -147, i % 3 == 0 ? 8 : 4, col)
      }
    }
    if up {
      a.crystal(.aether, mid, y - 137, 85)
    } else {
      for d: D in [-1, 1] {
        a.poly(
          [
            mid + d * 24, y - 167, mid + d * 91, y - 234, mid + d * 75, y - 143, mid + d * 55,
            y - 99,
          ], 0x804266)
        a.poly(
          [
            mid + d * 11, y - 136, mid + d * 65, y - 163, mid + d * 50, y - 132, mid + d * 18,
            y - 121,
          ], col)
      }
      a.star(mid, y - 165, 26, gold)
      a.diamond(mid, y - 79, 16, col)
    }
    a.text(
      won ? tr("Eter Ω trezit", "Aether Ω awakened") : up ? tr("Eter Ω", "Aether Ω") : "ASTERION",
      mid, y + 25, 41, col, heavy)
    a.text(
      up
        ? tr(
          "Ai învins gardianul. La nivelul \(Power.aether.skillLevels[4]), apasă T ca să oprești timpul.",
          "Guardian defeated. At level \(Power.aether.skillLevels[4]), press T to stop time.")
        : tr(
          "Trei faze. Evită cercurile și inelele roșii. I te retrage din luptă.",
          "Three phases. Dodge red circles and rings. Press I to retreat."), mid, y + 76, 18,
      ivory, bold)
    a.text(
      up
        ? tr(
          "Eter Ω primește 80 de niveluri după trezire.",
          "Aether Ω gained 80 levels after awakening.")
        : tr(
          "Eter renaște la nivelul 1, apoi primește 80 de niveluri.",
          "Aether awakens at level 1, then gains 80 levels."), mid,
      y + 106, 16, mist, bold)
    button(
      l.resume,
      up
        ? tr("Înapoi în sat", "Back to town")
        : ready ? tr("Începe lupta", "Start fight") : tr("Blocat", "Locked"), "Enter", false,
      ready || up)
    if !up && !ready {
      a.text(
        tr("Obține Eter și ridică-l la nivelul 20.", "Get Aether and reach level 20."),
        mid, y + 241, 18, gold, bold)
    }
    let r = l.close
    if !won {
      a.rect(r.minX, r.minY, r.width, r.height, 0x515979, 12, 0.7)
      a.text(tr("Esc   Înapoi", "Esc   Back"), r.midX, r.midY, 16, ivory, bold)
    }
  }
}
