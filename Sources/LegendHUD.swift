import AppKit

extension Layout {
  var combatStyle: Rect { Rect(x: 25, y: h - 211, width: 282, height: 44) }
  func artSlot(_ k: Int) -> Rect { Rect(x: 25 + D(k) * 144, y: h - 255, width: 138, height: 37) }
  func flip(_ mode: Mode) -> Rect {
    let y = h / 2
    switch mode {
    case .realms: return Rect(x: mid - 76, y: y - 326, width: 152, height: 34)
    case .shop: return Rect(x: mid + 407, y: y - 280, width: 154, height: 34)
    case .races: return Rect(x: mid + 407, y: y - 290, width: 154, height: 34)
    default: return Rect(x: mid + 298, y: y - 288, width: 154, height: 34)
    }
  }
}
extension HUD {
  func percent(_ value: Float) -> String {
    let tenths = Int((value * 1000).rounded())
    return tenths % 10 == 0
      ? String(tenths / 10) + "%" : String(format: "%.1f%%", Float(tenths) / 10)
  }
  func pager() {
    let r = l.flip(g.mode)
    let page: Int
    switch g.mode {
    case .shop: page = g.weaponOffset / 15
    case .gacha: page = g.powerOffset / 10
    case .races: page = g.raceOffset / 6
    default: page = g.realmOffset / 3
    }
    let total = g.mode == .races ? 3 : 2
    a.rect(r.minX, r.minY, r.width, r.height, ink, 10, 0.89)
    a.rect(r.minX, r.minY, r.width, r.height, gold, 10, over(r) ? 1 : 0.59, 1)
    key("Tab", r.minX + 33, r.midY, 46)
    a.text("\(page+1) / \(total)    ›", r.minX + 103, r.midY, 17, gold, heavy)
  }
  func styleHUD() {
    let r = l.combatStyle
    let item = g.profile.weapon
    let p = g.power
    let c = g.useWeapon ? item.hue : (p?.shade ?? cream)
    a.rect(r.minX, r.minY, r.width, r.height, ink, 12, 0.93)
    a.rect(r.minX, r.minY, r.width, r.height, c, 12, over(r) ? 1 : 0.75, 1.4)
    key(g.transformed ? "T" : "4", r.minX + 23, r.midY, 27)
    let label =
      g.transformed ? g.dragon.form.name : g.useWeapon ? item.name : p.map(g.profile.title) ?? ""
    let sword = g.useWeapon && item.isSword
    let caption: String
    if g.transformed {
      let reduction = percent(g.dragonReduction)
      let bonus = percent(g.dragonMastery.damageBonus)
      caption = tr(
        "−\(reduction) PRIMITE   •   +\(bonus) ATAC", "−\(reduction) TAKEN   •   +\(bonus) DMG")
    } else if sword {
      caption =
        g.combo == 2
        ? tr("LOVITURA URMĂTOARE ×2", "NEXT HIT ×2")
        : tr("SABIE   •   A TREIA ×2", "SWORD   •   3RD HIT ×2")
    } else {
      let action =
        g.useWeapon
        ? (item.melee ? tr("CONTACT", "MELEE") : tr("ARC", "RANGED")) : tr("PUTERE", "POWER")
      caption = action + (g.attackKey == 49 ? tr("   •   CLIC / SPAȚIU", "   •   CLICK / SPACE") : tr("   •   CLIC","   •   CLICK"))
    }
    a.fit(
      caption, r.minX + 48, r.midY - 9, 176, 11,
      sword && g.combo == 2 ? gold : c, heavy, 0)
    a.fit(label, r.minX + 48, r.midY + 8, 149, 17, ivory, heavy, 0)
    let value =
      g.transformed
      ? g.dragonDamage * 1.34 : g.useWeapon ? g.profile.weaponDamage : p.map(g.profile.dmg) ?? 0
    a.fit("\(Int(value.rounded())) ATK", r.maxX - 11, r.midY + 7, 73, 14, c, heavy, 1)
    if sword || (!g.useWeapon && p?.hasCombo == true) {
      for n in 0..<3 {
        a.diamond(
          r.maxX - 18 - D(2 - n) * 13, r.midY - 10, 4, n < g.combo ? gold : mist,
          n < g.combo ? 1 : 0.37)
      }
    }
    if item.hasArts {
      for k in 0...1 {
        let b = l.artSlot(k)
        let cd = g.weaponTimers[k]
        a.rect(b.minX, b.minY, b.width, b.height, ink, 11, 0.94)
        a.rect(b.minX, b.minY, b.width, b.height, item.hue, 11, over(b) ? 0.36 : 0.13)
        key(String(k + 5), b.minX + 22, b.midY, 24)
        a.fit(
          cd > 0 ? "\(Int(ceil(cd))) s" : item.art(k), b.minX + 85, b.midY, 96, 14,
          cd > 0 ? mist : item.hue, heavy)
      }
    }
  }
  func merchant() {
    guard let v = g.realm else { return }
    let item = v.signature
    let c = item.hue
    let y = h / 2
    let owned = g.profile.owned.contains(item)
    let x = mid - 271
    backdrop(c, x, y - 63)
    money()
    a.text(tr("NEGUSTOR ASCUNS", "HIDDEN MERCHANT"), mid - 524, y - 302, 16, gold, heavy, 0, 1, 2.3)
    a.text(v.vendorName + "    /    " + v.title, mid - 524, y - 260, 30, ivory, titleFont, 0)
    a.glow(x, y - 28, 274, c, 0.24)
    a.circle(x, y - 28, 187, c, 1.5, 0.7)
    for j in 0..<36 {
      a.local(x, y - 28, 1, D(j) * D.pi / 18 + D(g.t) * 0.31) {
        a.diamond(0, -187, j % 3 == 0 ? 6 : 2, j % 3 == 0 ? gold : c)
      }
    }
    a.local(x, y - 22 + sin(2 * D(g.age)) * 7, 1.08) { a.weapon(item) }
    let left = mid + 3
    a.text(item.name, left, y - 186, 38, c, heavy, 0)
    a.text(item.info, left, y - 143, 19, ivory, bold, 0)
    for k in 0...1 {
      let cy = y - 63 + D(k) * 93
      a.rect(left, cy - 39, 516, 81, ink, 16, 0.81)
      key(String(5 + k), left + 34, cy)
      a.text(item.art(k), left + 71, cy - 13, 21, c, heavy, 0)
      a.fit(item.artInfo(k), left + 71, cy + 14, 431, 16, cream, medium, 0)
    }
    a.text(
      tr(
        "Aceste tehnici rămân active și în modul Putere.", "These skills also work in Power mode."),
      left, y + 95, 16, mist, bold, 0)
    let can = owned || g.profile.money >= item.cost
    let msg = owned ? tr("Echipează", "Equip") : tr("Cumpără", "Buy") + "  ·  \(item.cost)"
    button(l.resume, msg, "Enter", false, can)
    outlineButton(l.cancel, tr("Pleacă", "Leave"), "Esc", cream)
    if !can {
      a.text(
        tr("Îți lipsesc ", "You need ") + String(item.cost - g.profile.money)
          + tr(" de bani.", " more coins."), mid, y + 293, 16, gold, bold)
    }
  }
}
extension Canvas {
  func secretArt(_ w: Weapon) {
    let c = w.hue
    let metal = 0x464769
    local(0, 0, 1, w == .petals || w == .coral ? 0 : 0.55) {
      switch w {
      case .hourglass, .falcon:
        for d: D in [-1, 1] {
          line([0, 0, 36, d * 68, -11, d * 139], c, 15)
          line([-11, d * 139, -54, 0], cream, 3)
          poly([0, d * 28, 53, d * 91, 9, d * 73], gold)
        }
        line([-75, 0, 112, 0], cream, 4)
        poly([119, 0, 69, -16, 82, 0, 69, 16], c)
        diamond(0, 0, 16, gold)
      case .chain:
        for j in 0..<9 {
          let y = D(j) * 20 - 57
          circle(sin(D(j) * 0.65) * 31, y, 13, j % 2 == 0 ? c : gold, 6)
        }
        local(0, -80) {
          for j in 0..<8 {
            local(0, 0, 1, D(j) * D.pi / 4) { poly([-14, -21, 0, -70, 14, -21], c) }
          }
          circle(0, 0, 36, metal)
          diamond(0, 0, 23, c)
        }
      case .anchor:
        line([0, 130, 0, -98], gold, 14)
        line([-46, 71, 46, 71], c, 13)
        circle(0, 134, 18, gold, 8)
        for d: D in [-1, 1] {
          poly(
            [0, -118, d * 68, -89, d * 96, -29, d * 41, -53, d * 62, -57, d * 38, -79, 0, -83], c)
        }
        diamond(0, -97, 22, cream)
      case .petals, .inferno, .zenith, .coral, .sunfall:
        let count = w == .petals || w == .coral ? 2 : 1
        for j in 0..<count {
          local(0, 0, 1, count == 1 ? 0 : (j == 1 ? -0.6 : 0.6)) {
            line([0, 135, 0, 20], gold, 12)
            for k in 0..<5 { line([-8, 125 - D(k) * 11, 8, 121 - D(k) * 11], metal, 6) }
            let r: D = w == .zenith ? 41 : 23
            let bend: D = w == .inferno ? 47 : 0
            poly([-r, 39, -r, -88, bend, -151, r, -87, r, 39, 0, 57], c)
            poly([-r + 7, 36, -r + 7, -88, bend, -151, 0, -74, 0, 39], ivory)
            poly([0, 34, 5, -71, bend, -151, r - 7, -86, r - 7, 31], metal)
            poly([-61, 9, 0, 42, 61, 9, 35, 52, 0, 63, -35, 52], gold)
            diamond(0, 47, 17, c)
            if w == .coral || w == .sunfall {
              for j in 0...3 {
                let y = D(j) * 26 - 73
                for d: D in [-1, 1] {
                  poly([d * 20, y + 22, d * 46, y - 21, d * 36, y + 12, d * 20, y + 33], c)
                  if w == .coral { circle(d * 46, y - 21, 5, 0xffbda3) }
                }
              }
            }
            if w == .zenith {
              for d: D in [-1, 1] { poly([d * 43, 31, d * 55, -63, d * 68, -17], c) }
            }
          }
        }
      default: break
      }
    }
  }
}
