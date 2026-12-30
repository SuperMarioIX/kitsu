import AppKit

extension Layout {
  var heroChip: Rect { Rect(x: 24, y: 27, width: 313, height: 80) }
  var heroExit: Rect { Rect(x: mid + 400, y: h / 2 - 333, width: 157, height: 46) }
  var storeSlot: Rect { Rect(x: mid + 47, y: h / 2 + 220, width: 235, height: 52) }
  var useSlot: Rect { Rect(x: mid + 293, y: h / 2 + 220, width: 264, height: 52) }
  var huntButton: Rect { Rect(x: mid + 218, y: h / 2 + 209, width: 340, height: 59) }
  func vault(_ i: Int) -> Rect {
    Rect(x: mid + 47 + D(i % 3) * 174, y: h / 2 - 172 + D(i / 3) * 205, width: 162, height: 151)
  }
  func statButton(_ i: Int, _ j: Int) -> Rect {
    Rect(x: mid - 249 + D(j) * 61, y: h / 2 - 170 + D(i) * 74, width: 56, height: 33)
  }
}

extension HUD {
  func vitality() {
    let p = g.profile
    let h = p.training
    let col = g.tired > 0 ? 0xff8760 : 0x63e6ff
    a.rect(53, 26, 283, 80, ink, 16, 0.94)
    a.fit(p.hero, 114, 44, 104, 16, ivory, heavy, 0)
    a.fit(tr("Nv. ", "Lv. ") + String(h.level), 285, 44, 59, 15, gold, heavy, 1)
    key("=", 312, 43, 27)
    for i in 0...1 {
      let y = D(62 + 17 * i)
      let value = i == 0 ? g.hp : g.stamina
      let limit = i == 0 ? p.healthLimit : p.staminaLimit
      let fill = D(clamp(value / limit, 0, 1))
      let c = i == 0 ? (fill > 0.3 ? 0x59ef9f : 0xff6758) : col
      a.rect(112, y, 111, 11, 0x3b405d, 5)
      if fill > 0 { a.rect(112, y, 111 * fill, 11, c, 5) }
      a.fit("\(Int(ceil(value))) / \(Int(limit))", 319, y + 5, 91, 13, c, heavy, 1)
    }
    a.rect(112, 95, 202, 4, mist, 2, 0.24)
    let xp = h.level == HeroProgress.cap ? 1 : D(h.xp) / 100
    if xp > 0 { a.rect(112, 95, 202 * xp, 4, gold, 2) }
    a.circle(67, 65, 42, ink)
    a.circle(67, 65, 39, over(l.heroChip) ? ivory : gold, 2)
    a.circle(67, 65, 35, 0x983c2e)
    a.foxMask(67, 65, 33)
    if g.shieldHP > 0 {
      a.circle(67, 65, 42, Arena.solarTint, 5, 1, D(g.shieldHP / Arena.shieldStrength))
    }
    if let quest = h.hunt, !g.challenge {
      a.rect(197, 115, 150, 37, ink, 10, 0.92)
      let text =
        quest.done
        ? tr("Revino la ghid", "Return to guide")
        : tr("Vânătoare", "Hunt") + "  \(quest.progress)/\(quest.quota)"
      a.fit(text, 272, 134, 136, 16, quest.done ? gold : ivory)
    }
  }

  func huntOffer() {
    let task = g.offer
    let here = g.local == g.boardChoice
    let label =
      !here
      ? tr("Găsește ghidul", "Find guide")
      : task.done
        ? tr("Ridică premiul", "Claim XP")
        : g.profile.training.hunt == nil
          ? tr("Acceptă vânătoarea", "Accept hunt") : tr("Urmărește", "Track hunt")
    let status = tr("Vânătoare repetabilă", "Repeatable hunt") + "   •   +\(task.reward) XP"
    let goal = tr("Învinge inamici", "Defeat enemies") + "    \(task.progress) / \(task.quota)"
    a.fit(status, mid - 392, h / 2 + 226, 324, 18, 0x77edcc)
    a.fit(goal, mid - 392, h / 2 + 251, 324, 15, cream)
    outlineButton(l.huntButton, label, "F", 0x77edcc)
  }

  func heroPanel() {
    let p = g.profile
    let hero = p.training
    let y = h / 2
    let x = mid - 554
    backdrop(0x466cd7, mid - 343, y - 96)
    a.glow(mid + 317, y + 29, 397, g.race.color, 0.12)
    a.rect(x - 16, y - 260, 586, 550, ink, 25, 0.91)
    a.rect(mid + 26, y - 260, 554, 550, ink, 25, 0.91)
    a.foxMask(x + 33, y - 310, 30)
    a.fit(p.hero, x + 85, y - 319, 280, 29, ivory, titleFont, 0)
    a.text(tr("NIVEL ", "LEVEL ") + "\(hero.level) / 1000", x + 85, y - 291, 15, gold, heavy, 0)
    a.rect(mid - 152, y - 319, 350, 10, mist, 5, 0.2)
    let xp = hero.level == 1000 ? 100 : hero.xp
    if xp > 0 { a.rect(mid - 152, y - 319, 3.5 * D(xp), 10, gold, 5) }
    a.text(hero.level == 1000 ? "MAX" : "\(xp) / 100 XP", mid - 152, y - 291, 15, gold, bold, 0)
    a.text(tr("+15 puncte / nivel", "+15 points / level"), mid + 198, y - 291, 15, cream, bold, 1)
    outlineButton(l.heroExit, tr("Înapoi", "Back"), "Esc", cream)
    a.text(tr("ATRIBUTE", "STATS"), x + 14, y - 222, 24, ivory, titleFont, 0, 1, 1.4)
    a.text(
      "\(hero.available) " + tr("puncte libere", "points left"), mid - 26, y - 222, 17, gold, heavy,
      1)
    for stat in Attribute.allCases {
      let i = stat.rawValue
      let c = stat.color
      let v = hero.stats[i]
      let top = y - 191 + D(i) * 74
      let selected = i == g.statRow
      a.rect(x + 1, top, 548, 69, c, 12, selected ? 0.105 : 0.035)
      a.diamond(x + 23, top + 18, selected ? 7 : 5, c)
      a.text(stat.title, x + 39, top + 18, 18, ivory, heavy, 0)
      a.text("\(v) / 5000", x + 279, top + 18, 15, c, heavy, 1)
      a.rect(x + 19, top + 32, 260, 6, 0x343956, 3)
      if v > 0 { a.rect(x + 19, top + 32, 260 * D(v) / 5000, 6, c, 3) }
      let effect: String
      switch stat {
      case .defense:
        effect = String(
          format: tr("−%.2f%% daune primite", "−%.2f%% damage taken"), p.fraction(stat) * 55)
      case .attack:
        effect = String(
          format: tr("+%.2f%% toate atacurile", "+%.2f%% all attacks"), p.fraction(stat) * 100)
      case .stamina:
        effect = String(
          format: tr("%.0f energie • +5/pct • +%.1f/s", "%.0f stamina • +5/pt • +%.1f/s"),
          p.staminaLimit,
          p.staminaRate)
      case .health:
        effect = "\(Int(p.healthLimit)) HP   •   " + tr("+5 viață / punct", "+5 HP / point")
      case .melee:
        effect = String(
          format: tr("+%.2f%% corp la corp", "+%.2f%% melee damage"), p.fraction(stat) * 150)
      case .race:
        effect = String(
          format: tr(
            "Cu rangul • +%.1f%% atac, −%.1f%% primit", "With rank • +%.1f%% ATK, −%.1f%% taken"),
          p.affinity * 100, p.affinity * 40)
      }
      a.fit(effect, x + 19, top + 52, 265, 14, mist, medium, 0)
      for j in 0...3 {
        let r = l.statButton(i, j)
        let hot = (selected && j == g.stepSize) || over(r)
        let enabled = hero.available > 0 && v < Attribute.cap
        a.rect(r.minX, r.minY, r.width, r.height, c, 8, hot && enabled ? 0.94 : 0.09)
        a.fit(
          ["+1", "+15", "+100", "MAX"][j], r.midX, r.midY, 47, 14, !enabled ? mist : hot ? ink : c)
      }
    }
    a.fit(
      tr(
        "↑ ↓  Atribut     ← →  Cantitate     Spațiu  Adaugă",
        "↑ ↓  Stat     ← →  Amount     Space  Spend"),
      x + 274, y + 267, 536, 15, mist, bold)
    for row in 0...1 {
      let top = l.vault(3 * row).minY
      var active = row == 0 ? g.race.name : g.power.map(p.title) ?? "—"
      if row == 0 {
        let rank = hero.rank(g.race)
        active += tr("   Nv. ", "   Lv. ") + String(rank)
        if rank < 20 { active += "   \(hero.raceXP[g.race.i] % HeroProgress.perRank)/200 XP" }
      }
      a.text(
        row == 0 ? tr("RASE", "RACES") : tr("PUTERI", "POWERS"),
        mid + 48, top - 27, 20, ivory, titleFont, 0, 1, 1.3)
      a.fit(
        tr("Activ", "Active") + "   •   " + active, mid + 557, top - 27, 369, 16, gold, heavy, 1)
    }
    for i in 0...5 {
      let r = l.vault(i)
      let race = i < 3 ? hero.races[i] : nil
      let magic = i >= 3 ? hero.powers[i - 3] : nil
      let name = race?.name ?? magic.map(p.title)
      let hue = race?.color ?? magic?.shade ?? mist
      let active = (race == g.race || (magic != nil && magic == g.power))
      let selected = g.vaultSelection == i
      let level = race.map(hero.rank) ?? magic.map { p.ranks[$0.i] } ?? 0
      a.rect(r.minX, r.minY, r.width, r.height, hue, 16, selected || over(r) ? 0.17 : 0.055)
      a.rect(
        r.minX, r.minY, r.width, r.height, selected ? gold : hue, 16, selected ? 1 : 0.35,
        selected ? 2.5 : 1)
      key(String(i + 1), r.minX + 21, r.minY + 22, 24, !selected)
      if active { a.text("✓", r.maxX - 19, r.minY + 19, 18, 0x65f6cd, heavy) }
      if let race { portrait(race, r.midX, r.minY + 58, 30) }
      if let magic { a.crystal(magic, r.midX, r.minY + 56, 30, D(g.age) * 0.4) }
      if name == nil { a.text("+", r.midX, r.minY + 53, 38, mist, medium) }
      a.fit(name ?? tr("Liber", "Empty"), r.midX, r.minY + 105, 148, 19, hue)
      let rank = level > 0 ? tr("Nv. ", "Lv. ") + "\(level) / \(i < 3 ? 20 : Profile.cap)" : "—"
      a.text(rank, r.midX, r.minY + 130, 14, cream, bold)
    }
    outlineButton(l.storeSlot, tr("Salvează", "Save current"), "S", cream)
    button(
      l.useSlot, g.replacing ? tr("Confirmă", "Confirm") : tr("Echipează", "Equip"),
      "Enter", false, g.inTown && (g.savedName != nil || g.replacing))
    let hint =
      !g.inTown
      ? tr("I   Revino în oraș pentru a salva sau a echipa", "I   Return to town to save or equip")
      : tr(
        "1–6   Alege un loc   •   S   Salvează ce porți   •   Enter   Echipează",
        "1–6   Select slot   •   S   Save current   •   Enter   Equip")
    a.fit(
      g.heroMessage.isEmpty ? hint : g.heroMessage, mid, y + 325, 1100, 18,
      g.heroMessage.isEmpty ? cream : gold)
  }
}
