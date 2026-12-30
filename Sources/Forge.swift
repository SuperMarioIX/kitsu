import AppKit
import simd

extension Layout {
  func plate(_ i: Int) -> Rect {
    Rect(x: mid + 31, y: h / 2 - 253 + D(i) * 47 + (i >= 5 ? 33 : 0), width: 524, height: 43)
  }
  var invasion: Rect { Rect(x: mid - 478, y: h / 2 + 245, width: 394, height: 52) }
  var cancel: Rect { Rect(x: mid - 166, y: h / 2 + 211, width: 332, height: 46) }
}
extension Canvas {
  func amulet(_ item: Crest, _ x: D, _ y: D, _ radius: D) {
    let hue = item.tint
    local(x, y, radius / 100) {
      circle(0, 0, 94, ink)
      circle(0, 0, 93, hue, 5)
      circle(0, 0, 79, hue, 1.5)
      for i in 0..<8 {
        local(0, 0, 1, D(i) * D.pi / 4) {
          diamond(0, -87, i % 2 == 0 ? 15 : 7, gold)
          if i % 2 == 0 { diamond(0, -87, 8, cream) }
        }
      }
      glow(0, 0, 86, hue, 0.52)
      switch item {
      case .ward:
        poly([0, -55, 51, -34, 41, 22, 0, 62, -41, 22, -51, -34], hue)
        poly([0, -37, 34, -23, 25, 14, 0, 42], ink)
      case .spark: poly([28, -63, -42, 11, -10, 11, -32, 64, 45, -12, 10, -12], hue)
      case .bloom:
        for j in 0..<6 {
          local(0, 0, 1, D(j) * D.pi / 3) { poly([0, -64, 13, -31, 0, -9, -13, -31], hue) }
        }
        circle(0, 0, 11, gold)
      case .zenith:
        circle(0, 0, 49, hue)
        circle(15, -11, 43, ink)
        star(25, -15, 31, gold)
      }
    }
  }
  func cuirass(_ item: Suit, _ seal: Crest?) {
    let hue = item.tint
    let metal = item.metal
    for d: D in [-1, 1] {
      local(0, 0) {
        c.scaleBy(x: d, y: 1)
        poly([0, -63, 48, -80, 87, -42, 62, 26, 76, 93, 0, 113], ink)
        for k in 0..<4 {
          local(0, D(3 - k) * 24) {
            poly([0, -30, 60, -49, 69, 14, 0, 37], hue)
            poly([0, -30, 58, -49, 66, 8, 0, 31], metal)
            poly([0, -19, 52, -40, 43, 8, 0, 31], ink, 0.47)
            diamond(54, 2, 4, gold)
          }
        }
        poly([0, -53, 42, -89, 87, -57, 68, -6, 0, 29], hue)
        poly([0, -46, 42, -78, 81, -54, 60, -9, 0, 20], metal)
        poly([0, -31, 69, -61, 44, -25, 0, 6], hue, 0.63)
        poly([0, -53, 45, -99, 45, -75, 0, -32], gold)
        poly([0, -60, 44, -98, 27, -50, 0, -38], ink)
        for j in 0..<3 {
          local(D(2 - j) * 9, D(2 - j) * 17) {
            poly([50, -82, 93, -78, 124, -37, 74, -44], ink)
            poly([51, -86, 93, -82, 124, -40, 74, -48], hue)
            poly([56, -81, 92, -76, 114, -49, 75, -56], metal)
            line([91, -74, 99, -58], cream, 3)
          }
        }
        if item.i >= 2 {
          poly([80, -68, 110, -86, 136, -116, 118, -66, 94, -51], gold)
          poly([80, -68, 110, -86, 136, -116, 107, -72], cream)
        }
        if item.i >= 3 { poly([85, -64, 147, -79, 121, -56, 91, -54], hue) }
        if item == .abyss { poly([86, -58, 153, -38, 117, -33], gold) }
      }
    }
    if let seal = seal {
      amulet(seal, 0, -9, 38)
    } else {
      diamond(0, -9, 32, gold)
      diamond(0, -9, 24, ink)
      star(0, -9, 16, hue)
    }
    star(-97, -71, 13, ivory)
  }
}
extension HUD {
  func outlineButton(_ r: Rect, _ name: String, _ shortcut: String, _ hue: Int) {
    a.rect(r.minX, r.minY, r.width, r.height, over(r) ? 0x413465 : ink, 13)
    a.rect(r.minX, r.minY, r.width, r.height, hue, 13, 0.8, 1.5)
    key(shortcut, r.minX + 40, r.midY, shortcut.count > 1 ? 51 : 30)
    a.text(name, r.midX + 22, r.midY, 18, hue, heavy)
  }
  func armors() {
    let x = mid - 281
    let y = h / 2
    let p = g.profile
    let gear = p.wardrobe
    let hue = g.fitting?.tint ?? g.engraving!.tint
    backdrop(hue, x, y - 102)
    money()
    a.text(tr("FIERĂRIA", "BLACKSMITH"), x, y - 304, 38, gold, titleFont, 0.5, 1, 2)
    let cy = y - 108 + 5 * sin(D(g.age) * 2)
    a.glow(x, cy, 215, hue, 0.4)
    for r: D in [139, 146] { a.circle(x, cy, r, hue, 1.5, 0.52) }
    for i in 0..<32 {
      a.local(x, cy, 1, D(i) * D.pi / 16 + D(g.age) * 0.12) {
        a.diamond(0, -143, i % 4 == 0 ? 10 : 3, i % 4 == 0 ? gold : hue)
      }
    }
    if let suit = g.fitting {
      a.local(x, cy) { a.cuirass(suit, gear.sockets[suit.i]) }
    } else if let crest = g.engraving {
      a.amulet(crest, x, cy, 116)
    }
    a.text(g.fitting?.title ?? g.engraving!.title, x, y + 68, 33, hue, heavy)
    a.text(g.fitting?.summary ?? g.engraving!.text, x, y + 105, 19, cream, bold)
    let detail: String
    if g.restricted {
      detail = tr(
        "Recompensă la prima victorie împotriva lui Nadir", "Defeat Nadir for the first time")
    } else if !g.hasItem && g.smithCost > g.spareCash {
      detail =
        p.active == nil
        ? tr("Păstrează 100 de bani pentru prima putere.", "Keep 100 coins for your first power.")
        : tr(
          "Mai ai nevoie de \(g.smithCost-g.spareCash) bani.",
          "You need \(g.smithCost-g.spareCash) more coins.")
    } else if let suit = g.fitting {
      detail =
        gear.sockets[suit.i].map { tr("Sigiliu aplicat • ", "Seal applied • ") + $0.title }
        ?? tr("Un loc liber pentru sigiliu", "One open seal slot")
    } else {
      detail = tr("Armura activă • ", "Equipped armor • ") + p.suit.title
    }
    a.fit(detail, x, y + 136, 490, 16, mist, bold)
    button(
      l.trade, g.forgeAction, "Enter", false,
      !g.restricted && (g.hasItem || g.spareCash >= g.smithCost))
    outlineButton(
      l.armorTab, tr("Trezire armură", "Awaken armor") + "   •   ×\(p.ledger.cores)", "Tab", gold)
    outlineButton(l.invasion, tr("Tronul lui Nadir", "Nadir's Throne"), "F", 0xe6b6ff)
    for i in 0..<9 {
      let r = l.plate(i)
      let suit = Suit(rawValue: i)
      let seal = Crest(rawValue: i - 5)
      let color = suit?.tint ?? seal!.tint
      let owns = suit.map { gear.suits.contains($0) } ?? gear.crests.contains(seal!)
      let on = suit.map { $0 == p.suit } ?? (p.seal == seal)
      let cost = suit?.cost ?? seal!.cost
      let awakened = suit.map { p.ledger.awakened.contains($0) } ?? false
      let name = (awakened ? "✦  " : "") + (suit?.title ?? seal!.title)
      let state =
        on
        ? (suit != nil ? tr("Echipată", "Equipped") : tr("Aplicat", "Applied"))
        : owns ? tr("În inventar", "Owned") : cost == 0 ? "Nadir" : "\(cost)"
      if i == 0 || i == 5 {
        a.text(
          i == 0
            ? tr("ARMURI   •   \(gear.suits.count)/5", "ARMOR   •   \(gear.suits.count)/5")
            : tr("SIGILII   •   \(gear.crests.count)/4", "SEALS   •   \(gear.crests.count)/4"),
          r.minX + 6, r.minY - 18, 16, cream, heavy, 0, 1, 1.4)
      }
      let sel = g.forgeIndex == i
      a.rect(r.minX, r.minY, r.width, r.height, sel ? 0x444164 : over(r) ? 0x353655 : 0x232440, 10)
      if sel { a.rect(r.minX, r.minY, r.width, r.height, color, 10, 1, 1.8) }
      key(String(i + 1), r.minX + 23, r.midY, 25, !sel)
      if let suit = suit {
        a.local(r.minX + 69, r.midY, 0.14) { a.cuirass(suit, gear.sockets[i]) }
      } else {
        a.amulet(seal!, r.minX + 69, r.midY, 16)
      }
      a.text(name, r.minX + 102, r.midY, 18, color, bold, 0)
      if !owns && cost > 0 { a.coin(r.maxX - 86, r.midY, 11) }
      a.text(state, r.maxX - 20, r.midY, 16, on ? color : owns ? mist : gold, bold, 1)
    }
    backButton(tr("Înapoi în sat", "Back to town"), "Esc")
  }
  func crown() {
    let y = h / 2
    let win = g.mode == .victory
    let hue = win ? gold : 0xd394ff
    backdrop(hue, mid, y - 150)
    money()
    let first = g.profile.wardrobe.victories == (win ? 1 : 0)
    a.text(
      win ? tr("TRON CUCERIT", "THRONE CLAIMED") : tr("TRONUL ABISULUI", "THRONE OF THE ABYSS"),
      mid, y - 312, 19, gold, heavy, 0.5, 1, 4)
    a.local(mid, y - 185) {
      a.glow(0, 0, 179, hue, 0.64)
      a.circle(0, 0, 97, hue, 2)
      a.circle(0, 0, 106, gold, 1)
      for d: D in [-1, 1] {
        a.local(0, 0) {
          a.c.scaleBy(x: d, y: 1)
          for j in 0..<3 {
            a.local(0, D(j) * 27) {
              a.poly([55, -12, 125, -41, 170, -78, 140, -34, 60, 5], hue)
              a.poly([55, -12, 125, -41, 170, -78, 118, -49], cream)
            }
          }
          a.poly([0, -56, 64, -36, 42, 50, 0, 90], ink)
          a.poly([0, 0, 56, -36, 42, 50, 0, 90], 0x442878)
          a.poly([0, -63, 42, -23, 104, -83, 78, -17, 0, 9], gold)
          a.poly([0, -62, 44, -21, 0, -6], 0xff9850)
          a.poly([8, 18, 43, 7, 28, 25, 12, 25], cream)
          a.poly([1, 24, 28, 60, 0, 89], ink)
        }
      }
      a.diamond(0, -48, 40, gold)
      a.diamond(0, -48, 31, ink)
      a.star(0, -48, 22, hue)
    }
    a.text(win ? tr("Nadir a căzut", "Nadir has fallen") : "NADIR", mid, y - 41, 48, hue, titleFont)
    a.text(
      win
        ? (first
          ? tr("+50 000 bani  •  Echipament legendar", "+50,000 coins  •  Legendary gear")
          : tr("+10 000 bani  •  Victorie repetată", "+10,000 coins  •  Repeat victory"))
        : tr(
          "\(Int(g.profile.nadirLife)) PV   •   20× viață   •   4 faze",
          "\(Int(g.profile.nadirLife)) HP   •   20× health   •   4 phases"), mid, y + 6, 21, gold,
      heavy
    )
    let reward =
      first
      ? tr("Mantia lui Nadir  +  Eclipsă totală", "Nadir's Mantle  +  Total Eclipse")
      : tr("10 000 de bani", "10,000 coins")
    a.text(
      win
        ? (first
          ? reward
          : tr(
            "Ai învins de \(g.profile.wardrobe.victories) ori.",
            "Victories so far  \(g.profile.wardrobe.victories)"))
        : tr("Recompensă  •  ", "Reward  •  ")
          + (first ? tr("50 000 bani  +  ", "50,000 coins  +  ") : "") + reward, mid, y + 46, 19,
      cream,
      bold)
    var tip =
      tr(
        "Atinge ambele stele înainte de novă. Scutul se sparge și ai 10 secunde de atac triplu.",
        "Touch both stars before the nova. Break the shield to deal triple damage for 10 seconds.")
    if win {
      tip =
        first
        ? tr("Mantia și sigiliul sunt deja echipate.", "Your mantle and seal are equipped.")
        : tr("Echipamentul a rămas neschimbat.", "Your equipment is unchanged.")
    } else if !g.profile.hasKeys {
      tip =
        tr(
          "Învinge gardienii din primele trei dimensiuni. Progres  \(g.profile.journey5.defeated.intersection([0,1,2]).count) / 3",
          "Defeat the guardians of the first three dimensions. Progress  \(g.profile.journey5.defeated.intersection([0,1,2]).count) / 3"
        )
    } else if g.power == nil {
      tip = tr(
        "Ia o putere de la Gacha înainte de luptă.", "Roll a power in Gacha before the fight.")
    }
    a.text(tip, mid, y + 87, 17, mist, bold)
    button(
      l.resume, win ? tr("Înapoi în sat", "Back to town") : tr("Începe lupta", "Start fight"),
      "Enter", false, win || g.canStart)
    if !win { outlineButton(l.cancel, tr("Fierărie", "Blacksmith"), "Esc", cream) }
  }
  func risk() {
    let y = h / 2
    let race = g.riskReturn == .races
    let name = race ? g.race.name : g.profile.title(g.power!)
    let hue = race ? g.race.color : g.power!.shade
    let fee = race ? Race.fee : g.profile.price
    let pity = race ? g.profile.racePity : g.profile.powerPity
    let odds = race ? g.profile.racePool.chance(g.race) : g.profile.chance(g.power!)

    backdrop(hue, mid, y - 160)
    money()
    a.text(oddsHint(pity, "ROLL AWAY"), mid, y - 288, 23, gold, heavy, 0.5, 1, 2)
    a.glow(mid, y - 160, 160, hue, 0.64)
    a.circle(mid, y - 160, 90, hue, 1.5)
    if race { portrait(g.race, mid, y - 163, 75) } else { a.sigil(g.power!, mid, y - 160, 59, hue) }
    let kept =
      race ? g.profile.training.races.contains(g.race) : g.profile.training.powers.contains(g.power)
    let ask = kept ? tr("Schimbi ", "Replace ") : tr("Riști să pierzi ", "Risk losing ")
    a.text(ask + name + "?", mid, y - 23, 39, hue, heavy)
    a.text(
      tr(
        "Noul roll costă \(fee) bani și înlocuiește ",
        "This roll costs \(fee) coins and replaces your current ")
        + (race ? tr("rasa", "race") : tr("puterea", "power")) + tr(" activă.", "."), mid,
      y + 25, 20, cream, bold)
    a.text(
      tr("Șansa de a primi din nou ", "Chance of rolling ") + name
        + tr(" la următoarea extragere", " again on this roll") + "   •   " + odds, mid, y + 59, 18,
      ivory, bold)
    a.text(
      kept
        ? tr(
          "O copie rămâne salvată. Apasă = în oraș pentru a o echipa.",
          "Saved in a slot. Press = in town to equip it again.")
        : tr(
          "Nu ai o copie. Apasă Esc, apoi = pentru a salva înainte de roll.",
          "No copy saved. Press Esc, then = to save before rolling."),
      mid, y + 91, 17, mist, medium)
    button(l.resume, tr("Confirmă roll", "Confirm roll"), "Enter")
    outlineButton(l.cancel, tr("Păstrează", "Keep"), "Esc", cream)
  }
  func defenseHUD() {
    let p = g.profile
    if p.suit != .linen || p.seal != nil || p.ascArmor {
      a.rect(25, h - 160, 282, 34, ink, 11, 0.92)
      a.local(49, h - 143, 0.112) { a.cuirass(p.suit, p.seal) }
      a.fit(
        (p.ascArmor ? "✦  " : "") + p.suit.title + (p.seal.map { "  •  " + $0.title } ?? ""), 74,
        h - 142, 220, 15, p.suit.tint,
        bold, 0)
    }
    guard let raid = g.trial, raid.nadir else { return }
    if let star = raid.stars.min(by: { length($0 - g.pos) < length($1 - g.pos) }) {
      let v = star - g.pos
      a.rect(mid - 184, 153, 368, 42, ink, 13, 0.92)
      a.local(mid - 157, 173, 1, D(yaw(v) - g.cam)) { a.poly([-8, 8, 0, -12, 8, 8, 0, 3], gold) }
      a.text(
        tr(
          "Stele  \(2-raid.stars.count) / 2   •   \(Int(ceil(length(v)))) m",
          "Stars  \(2-raid.stars.count) / 2   •   \(Int(ceil(length(v)))) m"), mid - 54, 174, 17,
        gold,
        heavy)
      let tint = raid.starTime < 2 ? 0xff5773 : cream
      a.text(
        String(format: tr("Novă  %.1f s", "Nova  %.1f s"), raid.starTime), mid + 160, 174, 17, tint,
        heavy, 1)
      a.rect(mid - 161, 191, 322 * D(raid.starTime / (9 - Float(raid.phase))), 3, tint, 1.5)
    } else if raid.broken > 0 {
      a.rect(mid - 130, 153, 260, 39, ink, 13, 0.92)
      a.text(
        tr(
          "Daune ×3   •   \(Int(ceil(raid.broken))) s",
          "Damage ×3   •   \(Int(ceil(raid.broken))) s"), mid, 173, 18, gold, heavy)
    }
  }
}
