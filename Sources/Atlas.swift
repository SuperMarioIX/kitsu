import AppKit
import simd

extension Layout {
  var mapButton: Rect { Rect(x: w - 177, y: 136, width: 147, height: 171) }
  func stall(_ n: Int) -> Rect {
    Rect(x: mid - 227 + D(n) * 156, y: h - 94, width: 143, height: 57)
  }
  func zone(_ n: Int) -> Rect {
    Rect(x: mid + 104, y: h / 2 - 221 + D(n) * 71, width: 461, height: 64)
  }
  func arm(_ n: Int) -> Rect {
    Rect(x: mid + 104, y: h / 2 - 216 + D(n) * 29.8, width: 461, height: 27.6)
  }
  var buy: Rect { Rect(x: mid - 439, y: h / 2 + 214, width: 346, height: 60) }
}
extension HUD {
  func worldHUD() {
    status()
    money()
    voyageHUD()
    awakeHUD()
    if !g.challenge && g.realm == nil {
      a.rect(mid - 143, 20, 286, 60, ink, 18, 0.89)
      a.text(g.location, mid, 40, 19, cream, heavy)
      let detail =
        g.inCave ? tr("M   Filoane și ieșire","M   Ore & exit") :
        g.voyage.offshore>0 ? tr("De la mal  ","Offshore  ")+String(Int(g.voyage.offshore))+" / 1000 m" :
        g.dawn
        ? tr("Lume trezită   •   +25% viteză", "Awakened world   •   +25% speed")
        : g.land.name + "   •   " + tr("Focare", "Beacons") + "   \(g.pilgrimages)/3"
      a.text(detail, mid, 63, 14, g.land.color, bold)
    }
    let r = l.gacha
    a.rect(r.minX, r.minY, r.width, r.height, ink, 11, over(r) ? 1 : 0.87)
    key("I", r.minX + 24, r.midY)
    a.text("Spawn", r.midX + 17, r.midY + 1, 18, cream, heavy)
    quickMenu()
    trailHUD()
    if !g.challenge && g.realm == nil && g.opts.showRadar { mini() }
    if g.surface,
      let foe = g.monsters.first(where: {
        $0.kind.sovereign && $0.life > 0 && length($0.pos - g.pos) < 38
      })
    {
      a.rect(mid - 204, 86, 408, 54, ink, 12, 0.92)
      a.text(foe.kind.name, mid - 180, 104, 17, g.land.color, heavy, 0)
      a.text(
        "\(Int(ceil(foe.life)))  /  \(Int(ceil(foe.maxLife)))", mid + 181, 104, 16, ivory, bold, 1)
      a.rect(mid - 182, 120, 364, 9, 0x50283a, 4)
      a.rect(mid - 182, 120, 364 * D(foe.life / foe.maxLife), 9, 0xff6243, 4)
    } else if let goal = g.trackedPoint {
      let v = goal - g.pos
      let d = Int(length(v))
      let angle = D(yaw(v) - g.cam)
      a.rect(mid - 147, 85, 294, 39, ink, 12, 0.92)
      a.local(mid - 125, 105, 1, angle) { a.poly([-8, 8, 0, -12, 8, 8, 0, 3], gold) }
      a.fit("\(g.trackedName)   \(d) m", mid + 11, 105, 246, 16, gold, bold)
    }
    if g.noticeTime > 0 && !g.notice.isEmpty && !(g.holdingPick && g.nearestVein != nil) {
      let y: D =
        g.challenge || g.expedition?.fighting == true
        ? 126
        : g.trackedPoint == nil
          && !g.monsters.contains(where: { $0.kind.sovereign && length($0.pos - g.pos) < 38 })
          ? 103 : 162
      a.rect(mid - 202, y - 19, 404, 38, ink, 14, 0.91)
      a.fit(g.notice, mid, y, 382, 16, gold, heavy)
    }
    if let p = g.power {
      let cx: D = 68
      let cy = h - 73
      a.rect(53, cy - 45, 254, 92, ink, 17, 0.92)
      a.circle(cx, cy, 46, ink)
      a.circle(cx, cy, 40, p.shade, 2.5)
      a.sigil(p, cx, cy, 26, p.shade)
      a.fit(g.profile.title(p), 123, cy - 22, 90, 19, p.shade, heavy, 0)
      a.text("\(g.profile.ranks[p.i]) / 500", 294, cy - 21, 13, cream, bold, 1)
      let maxed = g.profile.ranks[p.i] == Profile.cap
      let xp = D(g.profile.ranks[p.i]) / D(Profile.cap)
      a.rect(123, cy - 5, 166, 7, 0x49516c, 3)
      if maxed || xp > 0 { a.rect(123, cy - 5, maxed ? 166 : xp * 166, 7, p.shade, 3) }
      a.fit((g.profile.tigerBonus>1 ? "◆ ":"")+g.profile.weapon.name, 123, cy + 23, 111, 15, g.profile.tigerBonus>1 ? gold:cream, bold, 0)
      a.fit(
        tr("Nv. ", "Lv. ") + String(g.profile.level(g.profile.weapon)), 289, cy + 23, 69, 14,
        mist, bold, 1)
      actions(p)
    }
    if g.inTown {
      for i in 0..<3 {
        let r = l.stall(i)
        let col = [0x9fefff, gold, 0xafa3ff][i]
        a.rect(r.minX, r.minY, r.width, r.height, ink, 12, over(r) ? 1 : 0.91)
        a.rect(r.minX + 1, r.minY + 1, r.width - 2, r.height - 2, col, 12, 0.9, 1.8)
        key(["G", "B", "R"][i], r.minX + 24, r.midY)
        a.text(
          ["Gacha", tr("Arme", "Weapons"), tr("Rase", "Races")][i], r.midX + 14, r.midY, 18, col,
          heavy)
      }
      a.text(
        g.power == nil
          ? tr("Începe cu un roll de 100 de bani.", "First roll costs 100 coins.")
          : tr(
            "=  Atribute    •    J  Misiuni    •    ,  Minerit    •    K + Tab  Trezire",
            "=  Stats & slots    •    J  Quests    •    ,  Mining    •    K + Tab  Awaken"), mid, h - 18, 14,
        cream, bold
      )
    } else if g.power == nil {
      a.rect(mid - 188, h - 65, 376, 42, ink, 11, 0.85)
      a.text(
        g.power == nil
          ? tr("Apasă I și apoi G pentru prima putere", "Press I then G for your first power")
          : tr(
            "Clic   Atac       Q / E   Cameră       Esc   Pauză",
            "Click   Attack       Q / E   Camera       Esc   Pause"), mid, h - 44, 15, cream, bold)
    }
  }
  func mini() {
    if g.inCave { caveRadar(); return }
    let x = w - 104
    let y: D = 208
    a.circle(x, y, 73, ink, 0, 0.91)
    a.circle(x, y, 69, gold, 1.1, 0.72)
    a.local(x, y) {
      a.c.saveGState()
      a.c.addEllipse(in: Rect(x: -66, y: -66, width: 132, height: 132))
      a.c.clip()
      a.c.rotate(by: -D(g.cam))
      a.c.translateBy(x: -D(g.pos.x) * 1.52, y: -D(g.pos.y) * 1.52)
      a.rect(-3400,-3400,6800,6800,0x185879)
      a.c.draw(Canvas.maps[g.land.i], in: Rect(x:-1368,y:-1368,width:2736,height:2736))
      for (j,v) in g.land.guides.enumerated() where j != 3 || g.met(3) {
        a.diamond(D(v.x)*1.52,D(v.y)*1.52,6,Domain.trailColors[j])
      }
      if g.voyage.offshore>0 {
        let p=g.voyage.beach
        a.diamond(D(p.x)*1.52,D(p.y)*1.52,7,cream)
      }
      for p in g.land.stations + g.land.locals {
        a.diamond(D(p.x) * 1.52, D(p.y) * 1.52, 6, g.land.color)
      }
      for v in Vein.all where g.atHome && g.oreCooldown[v.id] <= 0 {
        a.oreSymbol(v.mineral, D(v.pos.x) * 1.52, D(v.pos.y) * 1.52, 4.25)
      }

      a.circle(0, 0, 25.7, 0x43bfc8, 0, 0.63)
      a.diamond(0, 0, 7, cream)
      for e in g.monsters where e.life > 0 && length(e.pos - g.pos) < 45 {
        let x = D(e.pos.x) * 1.52
        let y = D(e.pos.y) * 1.52
        if e.kind.boss {
          a.diamond(x, y, 7, gold)
        } else {
          a.circle(x, y, 3.45, ink)
          a.circle(x, y, 2.41, 0xff664c)
        }
      }
      for site in g.land.outposts where length_squared(site.center - g.pos) < 65 * 65 {
        for chest in site.loot where !g.collected(chest) {
          let px = D(chest.position.x) * 1.52
          let py = D(chest.position.y) * 1.52
          a.circle(px, py, 6, ink)
          a.star(px, py, 5, gold)
        }
      }
      for i in 0..<12 where g.atHome && !g.profile.treasures.contains(i) {
        let p = World.chest(i)
        a.star(D(p.x) * 1.52, D(p.y) * 1.52, 5, gold)
      }
      for q in Quest.all where g.atHome {
        a.diamond(D(q.pos.x) * 1.52, D(q.pos.y) * 1.52, 4.3, q.color)
      }
      if let goal = g.trackedPoint { a.circle(D(goal.x) * 1.52, D(goal.y) * 1.52, 6, gold, 2) }
      a.c.restoreGState()
      a.circle(0, 0, 10, ink, 0, 0.74)
      a.poly([-7, 7, 0, -10, 7, 7, 0, 4], 0xffffff)
      let north = dir(-g.cam)
      a.text("N", D(north.x) * 60, D(north.y) * 60, 12, ivory, heavy)
    }
    a.rect(x - 57, y + 63, 114, 34, ink, 10, 0.93)
    a.text(tr("M   Hartă", "M   Map"), x, y + 80, 16, cream, heavy)
  }
  func backButton(_ text: String, _ shortcut: String) {
    let r = l.back
    a.rect(r.minX, r.minY, r.width, r.height, 0x49547a, 13, over(r) ? 0.96 : 0.58)
    a.rect(r.minX, r.minY, r.width, r.height, cream, 13, 0.55, 1.2)
    key(shortcut, r.minX + 39, r.midY, 44)
    a.text(text, r.midX + 19, r.midY, 20, ivory, heavy)
  }
  func shop() {
    let x = mid - 266
    let y = h / 2
    let weapon = g.selected
    a.gradient(Rect(x: 0, y: 0, width: w, height: h), [0x151225, 0x412334, 0x151325])
    a.glow(x, y - 40, 400, weapon.hue, 0.23)
    a.text(tr("ARMURĂRIE", "ARMORY"), 54, 50, 32, gold, titleFont, 0, 1, 1.4)
    money()
    a.text(
      g.weaponOffset == 0
        ? tr("Arme și rețete", "Weapons & recipes") : tr("Arme ascunse", "Hidden weapons"),
      mid + 106, y - 260, 27, ivory, heavy, 0)
    a.text(
      g.weaponOffset > 0
        ? tr(
          "NPC și misiuni    •    U   Nivel    •    Enter   Echipare",
          "NPCs & quests    •    U   Upgrade    •    Enter   Equip")
        : tr(
          "Q W E   Forjă     •     U   Nivel     •     Enter   Confirmă",
          "Q W E   Forge     •     U   Upgrade     •     Enter   Confirm"), mid + 107, y - 235, 15,
      mist, bold, 0)
    mineralBar(mid + 22, 50, 415)
    pager()
    for item in Weapon.allCases.dropFirst(g.weaponOffset).prefix(15) {
      let r = l.arm(item.i % 15)
      let owned = g.profile.owned.contains(item)
      let active = g.profile.weapon == item
      a.rect(
        r.minX, r.minY, r.width, r.height, item.hue, 13,
        weapon == item ? 0.24 : over(r) ? 0.18 : 0.095)
      if weapon == item { a.rect(r.minX, r.minY, r.width, r.height, item.hue, 13, 1, 1.5) }
      a.text(weaponLabels[item.i % 15], r.minX + 26, r.midY, 16, mist, bold)
      a.local(r.minX + 68, r.midY, 0.098) { a.weapon(item) }
      a.fit(item.name, r.minX + 97, r.midY, 180, 16.5, item.crafted ? item.hue : ivory, heavy, 0)
      if !owned && !item.secret { a.coin(r.maxX - 82, r.midY, 11) }
      if owned {
        a.text(
          tr("Nv. ", "Lv. ") + String(g.profile.level(item)), r.maxX - 140, r.midY, 15, mist, bold)
      }
      a.text(
        active
          ? tr("Echipat", "Equipped")
          : owned
            ? tr("Deținut", "Owned")
            : item.crafted
              ? tr("Forjă", "Forge")
              : item.vendor != nil
                ? "NPC"
                : item.rewardLand != nil
                  ? tr("Misiune", "Quest")
                  : item.i >= 9
                    ? tr("Tezaur", "Treasure")
                    : item.secret ? tr("Misiune", "Quest") : "\(item.cost)",
        r.maxX - 18, r.midY, 15,
        active ? item.hue : gold, bold, 1)
    }
    if weapon.hasArts {
      let a0 = mid + 105
      let name = weapon.vendor?.title ?? weapon.rewardLand?.name ?? ""
      let desc =
        weapon.vendor.map { $0.vendorName + "   /   " + $0.rumor }
        ?? (tr("J  •  Pe culmi   /   ", "J  •  Peaks   /   ") + (weapon.rewardLand?.people[0] ?? ""))
      a.text("O    •    " + name, a0, y + 67, 21, weapon.hue, heavy, 0)
      a.fit(desc, a0, y + 94, 460, 16, cream, bold, 0)
      for k in 0...1 {
        let cy = y + 137 + D(k) * 60
        a.rect(a0, cy - 27, 461, 55, ink, 14, 0.57)
        key(String(5 + k), a0 + 26, cy)
        a.text(weapon.art(k), a0 + 53, cy - 12, 18, weapon.hue, heavy, 0)
        a.fit(weapon.artInfo(k), a0 + 53, cy + 13, 399, 15, ivory, medium, 0)
      }
    }
    a.local(x, y - 133, 0.80) {
      a.circle(0, 0, 183, weapon.hue, 1, 0.39)
      a.circle(0, 0, 165, weapon.hue, 2, 0.38)
      a.glow(0, 0, 158, weapon.hue, 0.18)
      for i in 0..<24 {
        a.local(0, 0, 1, D(i) * D.pi / 12 + D(g.age) * 0.14) {
          a.diamond(0, -173, i % 6 == 0 ? 9 : 3, weapon.hue)
        }
      }
      if g.forgeFlash > 0 {
        temper(weapon)
      } else {
        a.local(0, 7 * sin(D(g.age) * 2)) { a.weapon(weapon) }
      }
    }
    let owned = g.profile.owned.contains(weapon)
    let active = g.profile.weapon == weapon
    let level = g.profile.level(weapon)
    let price = g.profile.upgradeCost(weapon)
    let fusion = !weapon.ingredients.isEmpty
    let missing = weapon.ingredients.filter { !g.profile.owned.contains($0) }
    a.text(weapon.name, x, y + 40, 33, ivory, heavy)
    a.fit(weapon.info, x, y + 76, 515, 17, cream, bold)
    a.text(
      (fusion ? tr("Rețetă    •    ", "Recipe    •    ") : "") + weapon.source, x, y + 113, 18,
      weapon.hue, heavy)
    for i in 1...10 {
      a.rect(
        x - 191 + D(i - 1) * 39, y + 139, 32, 8,
        owned && (i - 1) * 50 < level ? weapon.hue : 0x514055, 4)
    }
    if owned {
      var test = g.profile
      test.weapon = weapon
      let atk =
        tr("    •    ATC ", "    •    ATK ") + String(Int(test.weaponDamage))
      let kind =
        weapon.isSword
        ? tr("Sabie   •   A treia lovitură ×2", "Sword   •   Third hit ×2")
        : tr("Armă", "Weapon")
      a.fit(
        tr("Nivel ", "Level ") + "\(level)/500    •    " + kind + atk,
        x, y + 173, 510, 17, ivory, heavy)
    } else {
      let msg =
        weapon.vendor != nil
        ? tr("Preț la negustor    •    ", "Merchant price    •    ") + String(weapon.cost)
        : weapon.crafted
          ? (g.canBuy
            ? tr("Ai toate materialele.", "All materials ready.")
            : tr("Kitsu • M apoi Tab pentru mine.", "Kitsu • M then Tab for mines."))
          : weapon.rewardLand != nil
            ? tr("Misiunea Pe culmi", "Complete the Peaks quest")
            : weapon.i >= 9
              ? tr("Apasă O în sat pentru a găsi portalul.", "Press O in town to find the portal.")
              : weapon.secret
                ? tr(
                  "Deschide jurnalul cu J ca să găsești misiunea.",
                  "Open your journal with J to find this quest.")
                : !missing.isEmpty
                  ? tr("Lipsește din inventar   •   ", "Missing   •   ")
                    + missing.map { $0.name }.joined(separator: ", ")
                  : !g.canBuy
                    ? (g.profile.money < weapon.cost
                      ? tr("Ai nevoie de mai mulți bani.", "You need more coins.")
                      : tr(
                        "Păstrează 100 de bani pentru prima putere.",
                        "Keep 100 coins for your first power."))
                    : fusion
                      ? tr(
                        "Păstrezi ambele arme după combinare.",
                        "Both weapons stay in your inventory."
                      )
                      : tr(
                        "4 schimbă între armă și putere.", "4 switches between weapon and power.")
      a.text(msg, x, y + 173, 16, cream, bold)
    }
    button(
      l.buy,
      g.forgeFlash > 0
        ? tr("La forjă…", "Forging…")
        : active
          ? tr("Echipat", "Equipped")
          : owned
            ? tr("Echipează", "Equip")
            : weapon.crafted
              ? tr("Făurește", "Forge")
              : weapon.secret
                ? tr("Armă secretă", "Secret weapon")
                : fusion
                  ? tr("Combină  ·  ", "Combine  ·  ") + String(weapon.cost)
                  : tr("Cumpără  ·  ", "Buy  ·  ") + String(weapon.cost),
      "Enter", false, !active && g.canBuy)
    if owned && g.forgeFlash <= 0 {
      let r = l.improve
      let available =
        level < Profile.cap && g.profile.money >= price + (g.power == nil ? g.profile.price : 0)
      a.rect(
        r.minX, r.minY, r.width, r.height, available ? weapon.hue : mist, 12, over(r) ? 0.32 : 0.15)
      key("U", r.minX + 34, r.midY)
      a.text(
        level == Profile.cap
          ? tr("Nivel maxim", "Max level")
          : tr(
            "Îmbunătățește       •    \(price) de bani", "Upgrade       •    \(price) coins"
          ), r.midX + 18,
        r.midY, 17, available ? weapon.hue : mist, heavy)
    }
    backButton(tr("Înapoi în sat", "Back to town"), "Esc")
  }
}
extension Canvas {
  func weapon(_ w: Weapon) {
    let color = w.hue
    if w.hasArts {
      secretArt(w)
      return
    }
    if w.crafted {
      local(0, 0, 1, w == .fists ? 0 : 0.61) { relicBlade(w) }
      return
    }
    local(0, 0, 1, 0.67) {
      if w == .fan {
        for i in -5...5 {
          local(0, 88, 1, D(i) * 0.21) {
            poly([0, 0, -26, -208, 26, -208], i % 2 == 0 ? 0xff81c2 : cream)
            line([0, 0, 0, -206], 0x813763, 4)
            line([-26, -208, 26, -208], gold, 7)
          }
        }
        diamond(0, 88, 20, gold)
      } else if w == .trident {
        line([0, 138, 0, -95], gold, 15)
        for d: D in [-1, 0, 1] {
          line([0, -48, d * 57, -72, d * 57, -123], gold, 11)
          local(d * 57, -115) {
            poly([-19, 14, 0, d == 0 ? -69 : -40, 19, 14, 0, 4], color)
            star(0, -12, 14, ivory)
          }
        }
      } else if w == .cleaver {
        line([0, 138, 0, -94], gold, 19)
        poly([-52, 45, -49, -104, 28, -167, 49, 2, 27, 45], 0x4e3658)
        poly([-52, 45, -49, -104, 28, -167, -30, -87], color)
        poly([0, 32, 28, -167, 19, -4], 0xff7245)
        line([-64, 41, 61, 41], gold, 14)
      } else if w == .twin {
        for d: D in [-1, 1] {
          local(0, d * 56, 0.94) {
            circle(0, 0, 69, ink, 20)
            circle(0, 0, 69, color, 12)
            for i in 0...7 {
              local(0, 0, 1, D(i) * D.pi / 4) { poly([-19, -65, 16, -89, 8, -65], ivory) }
            }
            star(0, 0, 26, color)
          }
        }
      } else if w == .bow {
        line([32, -140, -49, -80, -71, 0, -49, 80, 32, 140], ink, 32)
        line([32, -140, -49, -80, -71, 0, -49, 80, 32, 140], color, 21)
        line([32, -140, 7, 0, 32, 140], cream, 4)
        line([-97, 0, 76, 0], gold, 9)
        poly([-134, 0, -89, -21, -93, 0, -89, 21], ivory)
      } else {
        rect(-10, -53, 20, 199, ink, 4)
        rect(-5, -52, 10, 186, 0xcd6b44, 4)
        for i in 0..<5 { line([-10, 68 + D(i) * 13, 10, 76 + D(i) * 13], gold, 6) }
        diamond(0, 138, 15, gold)
        if w == .axe || w == .scythe {
          rect(-6, -121, 12, 94, 0x905544, 2)
          for side: D in (w == .axe ? [-1, 1] : [1]) {
            local(0, -94) {
              if w == .scythe {
                poly([-33, 22, 7, -27, 70, -35, 123, -2, 143, 67, 114, 36, 64, 13, 17, 25], color)
                poly([-33, 22, 7, -27, 70, -35, 123, -2, 143, 67, 115, 9, 67, -23, 11, -12], ivory)
              } else {
                poly([0, -15, side * 76, -65, side * 100, 0, side * 79, 56, 0, 13], color)
                poly([side * 76, -65, side * 100, 0, side * 79, 56, side * 79, -4], ivory)
              }
            }
          }
          diamond(0, -94, 25, gold)
          diamond(0, -94, 14, ink)
        } else if w == .spear {
          poly([-40, -46, 0, -173, 40, -46, 0, -4], ivory)
          poly([-40, -46, 0, -173, 0, -4], color)
          poly([0, -4, 62, -70, 37, -9, 0, 6, -37, -9, -62, -70], gold)
          diamond(0, -44, 19, ink)
          diamond(0, -44, 11, color)
        } else if w == .crossbow {
          line([-111, -21, 0, -79, 111, -21], ink, 29)
          line([-111, -21, 0, -79, 111, -21], color, 18)
          line([-111, -21, 0, 43, 111, -21], gold, 5)
          line([0, 42, 0, -135], ivory, 9)
          poly([-26, -105, 0, -164, 26, -105, 0, -117], ivory)
          diamond(0, -77, 25, gold)
          diamond(0, -77, 14, ink)
        } else if w == .staff {
          line([-49, -135, -66, -62, 0, 3, 66, -62, 49, -135], gold, 15)
          diamond(0, -86, 48, color)
          star(0, -86, 32, ivory)
        } else if w == .sword {
          poly([-18, 43, -18, -111, 0, -159, 17, -110, 17, 43], ivory)
          poly([-18, 43, -18, -111, 0, -159, 0, 42], color)
          rect(-55, 37, 110, 15, gold, 5)
          diamond(0, 43, 18, ink)
          diamond(0, 43, 10, color)
        } else {
          rect(-104, -114, 208, 94, 0x433f5d, 5)
          for d: D in [-1, 1] { rect(d * 80 - 14, -128, 28, 122, gold, 7) }
          diamond(0, -67, 33, color)
          diamond(0, -67, 19, ivory)
        }
      }
    }
  }
}
extension HUD {
  func map() {
    let x = mid - 245
    let y = h / 2
    a.gradient(Rect(x: 0, y: 0, width: w, height: h), [0x0d203a, 0x12314b, 0x0b142b])
    a.glow(x, y, 485, 0x22aab5, 0.58)
    a.rect(mid + 66, 0, w - mid - 66, h, ink, 0, 0.69)
    var rng = Random(27)
    for _ in 0..<490 {
      let u = D(rng.next()) * (mid + 66)
      let v = D(rng.next()) * h
      a.line([u - 5, v, u, v - 2, u + 5, v], 0x80efea, 1.2, 0.26)
    }
    a.text(tr("ATLASUL KITSU", "KITSU ATLAS"), mid - 563, y - 324, 25, cream, titleFont, 0, 1, 2.3)
    a.local(x - 263, y - 235) {
      a.circle(0, 0, 32, gold, 1.1)
      for j in 0..<4 {
        a.local(0, 0, 1, D(j) * D.pi / 2) {
          a.poly([0, 0, -6, -6, 0, -37], cream)
          a.poly([0, 0, 6, -6, 0, -37], gold)
        }
      }
      a.text("N", 0, -49, 16, ivory, heavy)
    }
    a.local(x, y, 2.02) {
      a.c.clip(to: Rect(x: -151, y: -125, width: 302, height: 244))
      a.c.draw(Canvas.island, in: Rect(x: -156, y: -156, width: 312, height: 312))
      if let goal = g.trackedPoint {
        let delta = goal - g.pos
        let count = max(1, Int(length(delta) / 5))
        for j in 0...count {
          let dot = g.pos + delta * Float(j) / Float(count)
          a.circle(D(dot.x), D(dot.y), 1.71, ink)
          a.circle(D(dot.x), D(dot.y), 1.1, cream)
        }
        a.circle(D(goal.x), D(goal.y), 10 + sin(D(g.age) * 4), gold, 1.6)
      }
      for m in g.monsters where !m.kind.boss && m.life > 0 {
        a.circle(D(m.pos.x), D(m.pos.y), 1.96, ink)
        a.circle(D(m.pos.x), D(m.pos.y), 1.37, 0xff5a51)
      }
      for i in 0..<6 {
        let b = World.boss(i)
        a.local(D(b.x), D(b.y)) {
          let col = World.regions[i].tint
          a.circle(0, 1, 11, ink)
          a.circle(0, 0, 10, g.targetZone == i ? gold : col, 1.4)
          a.text(String(i + 1), 0, 0, 11, ivory, heavy)
          if g.profile.crests.contains(i) {
            a.diamond(0, -11, 3.6, ink)
            a.diamond(0, -11, 2.5, gold)
          }
        }
      }
      for i in 0..<12 where g.atHome && !g.profile.treasures.contains(i) {
        let p = World.chest(i)
        a.local(D(p.x), D(p.y)) {
          a.rect(-5, -4, 10, 8, ink, 2)
          a.rect(-4, -3, 8, 6, gold, 1)
          a.rect(-4, -1, 8, 1.2, 0x862f26)
          a.diamond(0, 0, 1.6, ivory)
        }
      }
      for i in 0..<6 {
        let p = Vein.mapIcon(i)
        let o = Ore(rawValue: i % 3)!
        a.circle(D(p.x), D(p.y), 7, ink)
        a.oreSymbol(o, D(p.x), D(p.y), 5.7)
      }
      for q in Quest.all {
        let p = q.mapPos
        let st = g.profile.log.quests[q.i]
        let c = st.claimed ? 0xa7f6ae : q.color
        a.local(D(p.x), D(p.y)) {
          if q.i >= 2 && g.profile.log.shrines.contains(q.zone) {
            a.circle(0, 0, 8.5, 0x6ffdfc, 1.52)
          }
          a.circle(0, 0, 7, ink)
          a.circle(0, 0, 5.8, c)
          a.text(st.claimed ? "✓" : g.complete(q) ? "?" : "!", 0, 0.4, 9, ink, heavy)
        }
      }
      a.local(D(g.pos.x), D(g.pos.y), 1, D(g.cam)) {
        a.poly([-6, 6, 0, -9, 6, 6, 0, 3], ink)
        a.poly([-4, 4, 0, -6, 4, 4, 0, 1], 0x69ffff)
      }
    }
    mineralBar(x + 97, y - 326, 374)
    let sy = y + 273
    a.rect(x - 279, sy - 22, 558, 44, ink, 16, 0.81)
    for (i, n) in [
      tr("Tu", "You"), tr("Misiune", "Quest"), tr("Cufăr", "Chest"), tr("Inamic", "Enemy"),
      tr("Portal activ", "Active portal"),
    ].enumerated() {
      let u = x - 248 + D(i) * 103
      switch i {
      case 0: a.poly([u - 7, sy + 6, u, sy - 9, u + 7, sy + 6, u, sy + 3], 0x69ffff)
      case 1:
        a.circle(u, sy, 9, gold)
        a.text("!", u, sy, 15, ink, heavy)
      case 2:
        a.rect(u - 7, sy - 6, 15, 12, gold, 2)
        a.line([u - 7, sy, u + 8, sy], ink, 1.75)
      case 3: a.circle(u, sy, 5, 0xff6557)
      default: a.circle(u, sy, 8, 0x72fff3, 2.2)
      }
      a.text(n, u + 16, sy, 15, ivory, bold, 0)
    }
    let left = mid + 105
    a.text(tr("Cele șase ținuturi", "The six regions"), left, y - 314, 32, ivory, heavy, 0)
    a.text(
      tr(
        "Sigilii  \(g.profile.crests.count)/6      Cufere  \(g.profile.treasures.count)/12      Portaluri  \(g.profile.log.shrines.count)/6",
        "Seals  \(g.profile.crests.count)/6      Chests  \(g.profile.treasures.count)/12      Portals  \(g.profile.log.shrines.count)/6"
      ),
      left, y - 275, 16, gold, bold, 0)
    a.text(
      tr(
        "Clic pe mină, NPC sau cufăr   •   1–6 pentru boss",
        "Click a mine, NPC or chest   •   1–6 for bosses"), left, y - 245, 15, mist,
      medium, 0)
    for i in 0..<6 {
      let r = l.zone(i)
      let z = World.regions[i]
      let marked = g.targetZone == i
      a.rect(r.minX, r.minY, r.width, r.height, z.tint, 12, marked ? 0.3 : over(r) ? 0.2 : 0.092)
      if marked { a.rect(r.minX, r.minY, r.width, r.height, z.tint, 12, 1, 1.35) }
      a.circle(r.minX + 32, r.midY, 18, z.tint)
      a.text(String(i + 1), r.minX + 32, r.midY, 18, ink, heavy)
      a.text(z.name, r.minX + 64, r.midY - 11, 17, ivory, heavy, 0)
      let respawn = g.respawns.first { $0.foe.kind == z.boss }
      let detail =
        respawn.map {
          $0.time > 0
            ? "    •    \(Int(ceil($0.time))) s"
            : tr("    •    Ieși din zonă", "    •    Leave the area")
        }
        ?? "    •    \(Int(length(g.pos-World.boss(i)))) m"
      a.text(z.boss.name + detail, r.minX + 64, r.midY + 12, 15, z.tint, bold, 0)
      let b = l.travel(i)
      let on = g.profile.log.shrines.contains(i)
      a.rect(
        b.minX, b.minY, b.width, b.height, on ? (over(b) ? cream : 0x81fbed) : ink, 10,
        on ? 1 : 0.61)
      a.text(
        on ? tr("Mergi aici", "Travel") : tr("Inactiv", "Inactive"), b.midX, b.midY, 15,
        on ? ink : mist, heavy)
    }
    a.text(
      tr(
        "Activează portalul pe jos. Clic sau Shift + 1–6 pentru salt.",
        "Visit portals to unlock. Click or Shift + 1–6 to travel."), mid + 334, y + 219, 14, cream,
      bold)
    // Hover contains the name and the current step, so a new player can find an NPC.
    if let mouse {
      func near(_ p: V2, _ radius: D) -> Bool {
        hypot(mouse.x - x - D(p.x) * 2.02, mouse.y - y - D(p.y) * 2.02) < radius
      }
      var hint: String?
      if let i = (0..<6).first(where: { near(Vein.mapIcon($0), 14) }) {
        hint =
          tr("Mină de ", "Mine • ") + Ore(rawValue: i % 3)!.title
          + tr("   •   Clic pentru traseu", "   •   Click to track")
      } else if let q = Quest.all.first(where: { near($0.mapPos, 14) }) {
        hint = q.npc + "   •   " + q.title
      } else if (0..<12).contains(where: {
        !g.profile.treasures.contains($0) && near(World.chest($0), 12)
      }) {
        hint = tr("Cufăr    •    150 de bani", "Chest    •    150 coins")
      } else if let i = (0..<6).first(where: { near(World.boss($0), 22) }) {
        hint = World.regions[i].boss.name + "   •   " + World.regions[i].name
      }
      if let hint {
        let u = min(mid - 115, max(175, mouse.x))
        let v = mouse.y - 41
        a.rect(u - 170, v - 19, 340, 38, ink, 10, 0.98)
        a.text(hint, u, v, 16, gold, bold)
      }
    }
    backButton(tr("Închide harta", "Close map"), "M")
    a.text(
      tr(
        "Mine    Q   Jad    W   Jar    E   Azur     •    ⌫   Șterge",
        "Mines    Q   Jade    W   Ember    E   Azure    •    ⌫   Clear"), mid + 332, y + 324, 14,
      mist, bold)
  }
}
