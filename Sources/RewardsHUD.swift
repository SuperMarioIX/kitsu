import AppKit

extension Layout {
  var armorTab: Rect { Rect(x: mid - 478, y: h / 2 + 310, width: 394, height: 43) }
  func board(_ i: Int, _ mode: Mode) -> Rect {
    if mode != .awaken { return land(i) }
    return Rect(x: mid - 562 + D(i) * 285, y: h / 2 - 232, width: 269, height: 410)
  }
}
extension HUD {
  func guaranteeBar(_ pity: Pity) {
    let x = mid - 390
    let y = h / 2 - 330
    let total: D = 780
    let width = (total - 120) / D(pity.steps.count)
    a.rect(x, y - 31, total, 62, ink, 15, 0.85)
    a.text("PITY", x + 56, y - 9, 16, gold, heavy, 0.5, 1, 2)
    a.fit("Roll #\(pity.next)", x + 56, y + 12, 99, 15, cream, bold)
    for (i, step) in pity.steps.enumerated() {
      let color = [0xffac57, 0xffdc72, 0xb8feff, 0x67edf4, 0xff9ce4][i]
      let start = x + 112 + width * D(i)
      let count = pity.rolls % step.every
      let ready = count == step.every - 1
      let active = pity.guaranteed == step.tier
      let cx = start + width * 0.5
      if active { a.rect(start + 2, y - 27, width - 4, 54, color, 11, 0.18) }
      let title = pity.label(step.tier)
      let progress = active ? tr("Garantat", "Guaranteed") : "\(count)/\(step.every)"
      if width > 200 {
        a.text(title, start + 16, y - 6, 17, color, heavy, 0)
        a.text(progress, start + width - 16, y - 6, 16, ready ? color : cream, bold, 1)
      } else {
        a.text(title, cx, y - 14, 14, color, heavy)
        a.text(progress, cx, y + 4, 14, ready ? color : cream, bold)
      }
      let span = width - 28
      a.rect(start + 14, y + 16, span, 5, 0x3e425c, 2.5)
      if count > 0 {
        a.rect(
          start + 14, y + 16, ready ? span : max(3, span * D(count) / D(step.every)), 5, color, 2.5)
      }
    }
  }
  func oddsHint(_ pity: Pity, _ regular: String) -> String {
    if let tier = pity.guaranteed {
      return tr("Roll garantat", "Guaranteed roll") + "   •   " + pity.label(tier)
        + "   •   #\(pity.next)"
    }
    return regular
  }
  func awakeningCard(_ i: Int, _ r: Rect, _ col: Int) {
    let t = r.minY
    let x = r.midX
    let d = Domain.allCases[min(2, i)]
    let armor = i == 3
    a.text(armor ? tr("Armură", "Armor") : d.aspect, x, t + 34, 21, col, heavy)
    switch i {
    case 0: portrait(g.race, x, t + 112, 44)
    case 1: a.local(x, t + 116, 0.38) { a.weapon(g.profile.weapon) }
    case 2:
      if let p = g.power {
        a.sigil(p, x, t + 114, 49, p.shade)
      } else {
        a.star(x, t + 114, 42, col)
      }
    default: a.local(x, t + 114, 0.48) { a.cuirass(g.profile.suit, g.profile.seal) }
    }
    a.fit(g.awakenedLabel(i), x, t + 192, 245, 22, ivory, heavy)
    let details =
      armor
      ? tr("Aurex   •   1 nucleu solar", "Aurex   •   1 solar core")
      : d.name + "   •   " + String(g.awakeningPrice(i))
    a.fit(details, x, t + 229, 241, 17, cream, bold)
    let bonus = [
      tr("+25% atac   •   −15% daune primite", "+25% attack   •   −15% incoming"),
      tr("Nivel 10   •   +80% atac", "Level 10   •   +80% attack"),
      tr("Nivel 20   •   +72% magie", "Level 20   •   +72% magic"),
      tr("−25% din daunele rămase", "−25% remaining damage"),
    ][i]
    a.fit(bonus, x, t + 262, 238, 16, col, bold)
    key(String((7 + i) % 10), x - 97, t + 322)
    a.fit(g.awakeName(i), x + 14, t + 322, 179, 20, col, heavy)
    let effect = [
      tr("+45 viață și scut timp de 3,5 s", "+45 HP and a 3.5 s shield"),
      tr("Atac în zonă, ×26 contra boșilor", "Area attack, ×26 against bosses"),
      tr("Îngheț și atac magic ×19", "Freeze and ×19 magic damage"),
      tr("Absoarbe 75 daune timp de 8 s", "Absorbs 75 damage for 8 s"),
    ][i]
    a.fit(effect, x, t + 356, 236, 16, cream, bold)
    let active = g.profile.awakened(i)
    a.text(
      active
        ? tr("Trezire activă", "Awakened")
        : tr("Reîncărcare", "Cooldown") + "   •   " + String(Int(Arena.recoveryTimes[i])) + " s", x,
      t + 383, 14, active ? 0x62f9c6 : mist, bold)
  }
}
