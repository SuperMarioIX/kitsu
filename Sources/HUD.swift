import AppKit
import simd

struct Layout {
  let w, h, scale: D
  init(_ size: CGSize) {
    scale = min(size.width / 1240, size.height / 750)
    w = size.width / scale
    h = size.height / scale
  }
  var mid: D { w / 2 }
  var gacha: Rect { Rect(x: w - 178, y: 81, width: 149, height: 43) }
  var dropClaim: Rect { Rect(x: mid - 469, y: h / 2 + 282, width: 390, height: 30) }
  var roll: Rect { Rect(x: mid - 433, y: h / 2 + 209, width: 318, height: 65) }
  var back: Rect { Rect(x: mid + 144, y: h / 2 + 239, width: 375, height: 57) }
  var resume: Rect { Rect(x: mid - 166, y: h / 2 + 135, width: 332, height: 58) }
  func item(_ i: Int) -> Rect {
    Rect(x: mid + 105, y: h / 2 - 224 + D(i) * 44, width: 458, height: 41)
  }
}
final class Overlay: NSView {
  var game: Arena!
  var hover: Pt?
  override func hitTest(_ point: NSPoint) -> NSView? { nil }
  override func draw(_ dirtyRect: NSRect) {
    render(NSGraphicsContext.current!.cgContext, bounds.size)
  }
  func action(_ point: Pt) -> UInt16? {
    let l = Layout(bounds.size)
    let p = Pt(x: point.x / l.scale, y: l.h - point.y / l.scale)
    if [.realms, .shop, .gacha, .races].contains(game.mode), l.flip(game.mode).contains(p) {
      return 48
    }
    if [.settings, .book, .journal].contains(game.mode), l.chapter.contains(p) { return 48 }
    switch game.mode {
    case .workshop:
      for i in 0..<4 where l.smithTab(i).contains(p) { return UInt16(610+i) }
      if game.digging.tab<2 {
        for i in 0..<game.workRows where l.smithRow(i).contains(p) { return numberKeys[i] }
      }
      if l.smithClose.contains(p) {return 53}
      if l.smithAction.contains(p) {return 36}
      if game.digging.tab==1 && l.smithAll.contains(p) {return 0}
    case .hero:
      if l.heroExit.contains(p) { return 53 }
      if l.storeSlot.contains(p) { return 1 }
      if l.useSlot.contains(p) { return 36 }
      for i in 0..<6 where l.vault(i).contains(p) { return numberKeys[i] }
      for i in Attribute.allCases.indices {
        for j in 0..<4 where l.statButton(i, j).contains(p) { return UInt16(400 + i * 4 + j) }
      }
    case .camera:
      if l.more.contains(p) { return 48 }
      for i in 0..<8 where l.lensRow(i).contains(p) {
        let r = l.lensRow(i)
        if p.x < r.maxX - 270 { return numberKeys[i] }
        return UInt16(310 + i * 2 + (p.x > r.maxX - 147 ? 1 : 0))
      }
    case .worlds, .contracts, .awaken:
      if game.mode == .contracts && l.huntButton.contains(p) { return 3 }
      if l.more.contains(p) { return 48 }
      if l.depart.contains(p) { return 36 }
      for i in 0..<(game.mode == .awaken ? 4 : 3) where l.board(i, game.mode).contains(p) {
        return numberKeys[i]
      }
    case .armor:
      if l.armorTab.contains(p) { return 48 }
      if l.trade.contains(p) { return 36 }
      if l.invasion.contains(p) { return 3 }
      if l.back.contains(p) { return 53 }
      for i in 0..<9 where l.plate(i).contains(p) { return numberKeys[i] }
    case .abyss, .risk, .merchant:
      if l.resume.contains(p) { return 36 }
      if l.cancel.contains(p) { return 53 }
    case .rename: if l.resume.contains(p) { return 36 }
    case .market:
      if l.trade.contains(p) { return 36 }
      if l.back.contains(p) { return 53 }
      for i in 0..<9 where l.product(i).contains(p) { return numberKeys[i] }
    case .realms:
      if l.depart.contains(p) { return 36 }
      for i in 0..<3 where l.land(i).contains(p) { return numberKeys[i] }
    case .slots:
      if l.languageButton(false).contains(p) { return 17 }
      for i in 0..<3 where l.slotCard(i).contains(p) { return numberKeys[i] }
    case .settings:
      let row = l.languageButton(true)
      if row.contains(p) {
        if p.x > row.maxX - 275 && (p.x > row.maxX - 142) == Language.english { return nil }
        return 17
      }
      if l.nickname.contains(p) { return 45 }
      if l.meshSetting.contains(p) { return 5 }
      if l.spaceSetting.contains(p) { return 49 }
      if l.setting(9).contains(p) { return 29 }
      if l.setting(10).contains(p) {
        guard game.inTown else { return nil }
        return l.difficultyArrow(true).contains(p) ? 123 : 3
      }
      if l.back.contains(p) { return 53 }
      for i in 0..<9 where l.setting(i).contains(p) { return numberKeys[i] }
    case .secret:
      if l.resume.contains(p) { return 36 }
    case .journal:
      if l.back.contains(p) { return 36 }
      for i in 0..<8 where l.entry(i).contains(p) { return numberKeys[i] }
    case .talk:
      if l.respond.contains(p) { return 36 }
    case .victory: if l.resume.contains(p) { return 36 }
    case .gate:
      if l.resume.contains(p) { return 36 }
      if l.close.contains(p) { return 53 }
    case .book:
      if l.back.contains(p) { return 53 }
    case .races:
      if l.buy.contains(p) { return 36 }
      if l.back.contains(p) { return 53 }
      for i in 0..<6 where l.zone(i).contains(p) { return numberKeys[i] }
    case .gacha:
      if l.dropClaim.contains(p), let selected = game.preview, game.profile.drops.contains(selected)
      {
        return 14
      }
      if l.roll.contains(p) { return 15 }
      if l.back.contains(p) { return 53 }
      for i in 0..<10 where l.item(i).contains(p) { return numberKeys[i] }
    case .battle:
      if l.heroChip.contains(p) { return 24 }
      for i in 0...3 where game.profile.awakened(i) && l.invoke(i).contains(p) {
        return numberKeys[i + 6]
      }
      if game.holdingPick && l.combatStyle.contains(p) {return 11}
      if l.combatStyle.contains(p) { return game.transformed ? 17 : 21 }
      if !game.holdingPick && game.profile.weapon.hasArts {
        for k in 0...1 where l.artSlot(k).contains(p) { return k == 0 ? 23 : 22 }
      }
      if game.inTown && l.shortcut(6).contains(p) { return 32 }
      for i in 0..<6 where l.shortcut(i).contains(p) && (!game.challenge || i == 3) {
        return [38, 46, 37, 35, 31, 16][i]
      }
      if l.interact.contains(p)
        && (game.closestNPC != nil || game.altar != nil || game.newPrompt != nil)
      {
        return 36
      }
      if game.opts.showRadar && l.mapButton.contains(p) && !game.challenge { return 46 }
      if l.book.contains(p) { return 40 }
      if game.inTown && l.portal.contains(p) { return 4 }
      if l.race.contains(p) { return 15 }
      if !game.inTown && game.power != nil {
        if p.y > l.h - 104 && p.y < l.h - 14 {
          if abs(p.x - l.w + 172) < 43 { return 3 }
          if abs(p.x - l.w + 81) < 43 { return 56 }
        }
        for i in 0..<game.maxAbilities where l.action(i).contains(p) { return skillKeys[i] }
      }
      if l.gacha.contains(p) { return 34 }
      if game.inTown {
        if l.stall(0).contains(p) { return 5 }
        if l.stall(1).contains(p) { return 11 }
        if l.stall(2).contains(p) { return 15 }
      }
    case .shop:
      if l.buy.contains(p) { return 36 }
      if l.back.contains(p) { return 53 }
      if l.improve.contains(p) { return 32 }
      for i in weaponKeys.indices where l.arm(i).contains(p) { return weaponKeys[i] }
    case .map:
      if game.inCave {
        for j in 0..<3 where l.pointRow(j+2).contains(p) { return numberKeys[j] }
        return l.back.contains(p) ? 46 : nil
      }
      if game.realm != nil { return l.back.contains(p) ? 46 : nil }
      if game.trailPage {
        if l.trailSwitch.contains(p) { return 25 }
        if l.sideAction.contains(p) { return 36 }
        if l.sideWarp.contains(p) { return 3 }
        for i in 0..<7 where l.sideRow(i).contains(p) { return numberKeys[i] }
        for (i,v) in (game.land.guides+Domain.shrines).enumerated() where i != 3 || game.met(3) {
          let q=l.chartPoint(v,game.atlasScale)
          if hypot(q.x-p.x,q.y-p.y)<15 { return numberKeys[i] }
        }
        return nil
      }
      if !game.localMap {
        if l.trailSwitch.contains(p) {return 25}
        if game.atHome && game.met(3) && l.caveButton.contains(p) { return 8 }
        if l.searchSites.contains(p) { return 29 }
        var closest: D = 12
        var selected: Int?
        for site in game.land.outposts where site.kind.charted {
          let q = l.chartPoint(site.center,game.atlasScale)
          let distance = hypot(q.x - p.x, q.y - p.y)
          if distance < closest {
            selected = site.id
            closest = distance
          }
        }
        if let index = selected { return Outpost.keyStart + UInt16(index) }
        if game.atHome && l.more.contains(p) { return 48 }
        if l.back.contains(p) { return 46 }
        if game.dawn {
          for i in 0...2 where l.peakButton(i).contains(p) { return UInt16(340 + i) }
        }
        for (i, v) in (game.land.stations + game.land.camps).enumerated() {
          let q = l.chartPoint(v,game.atlasScale)
          if l.pointRow(i).contains(p) || hypot(q.x - p.x, q.y - p.y) < 12 {
            return UInt16(330 + i)
          }
        }
        return nil
      }
      if l.chapter.contains(p) { return 48 }
      if l.back.contains(p) { return 46 }
      for i in 0..<6 where l.travel(i).contains(p) { return UInt16(200 + i) }
      func near(_ v: V2, _ radius: D) -> Bool {
        hypot(p.x - l.mid + 245 - D(v.x) * 2.02, p.y - l.h / 2 - D(v.y) * 2.02) < radius
      }
      for i in 0..<6 where near(Vein.mapIcon(i), 14) { return UInt16(250 + i) }
      for q in Quest.all where near(q.mapPos, 13) { return UInt16(220 + q.i) }
      for i in 0..<12 where !game.profile.treasures.contains(i) && near(World.chest(i), 12) {
        return UInt16(230 + i)
      }
      for i in 0..<6 {
        let v = World.boss(i)
        let point = Pt(x: l.mid - 245 + D(v.x) * 2.02, y: l.h / 2 + D(v.y) * 2.02)
        if l.zone(i).contains(p) || hypot(p.x - point.x, p.y - point.y) < 33 {
          return numberKeys[i]
        }
      }
    case .fallen, .pause: if l.resume.contains(p) { return 36 }
    }
    return nil
  }
  func render(_ c: CGContext, _ size: CGSize) {
    let l = Layout(size)
    let mouse = hover.map { Pt(x: $0.x / l.scale, y: l.h - $0.y / l.scale) }
    c.saveGState()
    c.translateBy(x: 0, y: size.height)
    c.scaleBy(x: l.scale, y: -l.scale)
    let hud = HUD(a: Canvas(c: c), g: game, l: l, mouse: mouse)
    if game.mode == .workshop {hud.smithPanel()}
    else if game.mode == .hero {
      hud.heroPanel()
    } else if [.contracts, .awaken, .worlds].contains(game.mode) {
      hud.boards()
    } else if game.mode == .camera {
      hud.cameraPanel()
    } else if game.mode == .merchant {
      hud.merchant()
    } else if game.mode == .armor {
      hud.armors()
    } else if game.mode == .risk {
      hud.risk()
    } else if game.mode == .abyss || (game.mode == .victory && game.apex) {
      hud.crown()
    } else if game.mode == .rename {
      hud.rename()
    } else if game.mode == .market {
      hud.alchemy()
    } else if game.mode == .realms {
      hud.lands()
    } else if game.mode == .slots {
      hud.slots()
    } else if game.mode == .settings {
      hud.settings()
      hud.outlineButton(
        l.chapter, tr("Cameră și sensibilitate", "Camera & sensitivity"), "Tab", cream)
    } else if game.mode == .secret {
      hud.secret()
    } else if game.mode == .journal {
      hud.journal()
      hud.outlineButton(l.chapter, tr("Misiuni de trezire", "Awakening quests"), "Tab", gold)
    } else if game.mode == .talk {
      hud.talk()
    } else if game.mode == .races {
      hud.races()
    } else if game.mode == .book {
      hud.book()
      hud.outlineButton(l.chapter, tr("Trezire", "Awakening"), "Tab", gold)
    } else if game.mode == .gate || game.mode == .victory {
      hud.gate()
    } else if game.mode == .map {
      if game.inCave { hud.caveMap() }
      else if let land = game.realm {
        hud.realmMap(land)
      } else if game.localMap {
        hud.map()
        hud.outlineButton(l.chapter, tr("Continent", "Continent"), "Tab", cream)
      } else {
        hud.expanseMap()
      }
    } else if game.mode == .shop {
      hud.shop()
    } else if game.mode == .gacha {
      hud.gacha()
    } else {
      hud.arena()
      if !game.playing { hud.veil() }
    }
    if game.mode == .victory && game.rewardTime > 0 {
      hud.a.fit(game.rewardInfo, l.mid, l.h - 43, 725, 17, gold, heavy)
    }
    if game.saveFailed {
      hud.a.text(
        tr("Salvarea locală a eșuat", "Failed to save locally"), l.mid, 108, 17, 0xff5342, heavy)
    }
    c.restoreGState()
  }
}
struct HUD {
  let a: Canvas, g: Arena, l: Layout, mouse: Pt?
  var w: D { l.w }
  var h: D { l.h }
  var mid: D { l.mid }
  func over(_ r: Rect) -> Bool { mouse.map(r.contains) ?? false }
  func key(_ s: String, _ x: D, _ y: D, _ width: D = 28, _ dark: Bool = false) {
    a.rect(x - width / 2, y - 13, width, 28, dark ? ink : cream, 6, 0.98)
    a.text(s, x, y + 1, 14, dark ? cream : ink, heavy)
  }
  func money() {
    a.rect(w - 178, 26, 149, 45, ink, 23, 0.93)
    a.rect(w - 177, 27, 147, 43, gold, 22, 0.67, 1.3)
    a.coin(w - 150, 48, 15.5)
    let value = g.profile.money
    a.text(String(value), w - 91, 49, value > 99999 ? 17 : 23, gold, heavy)
  }
  func button(
    _ r: Rect, _ name: String, _ hotkey: String, _ cost: Bool = false, _ enabled: Bool = true
  ) {
    let fill = enabled ? (over(r) ? 0xffe490 : gold) : 0x4c5369
    let edge = enabled ? 0xb56828 : 0x292944
    a.rect(r.minX, r.minY + 4, r.width, r.height, edge, 14)
    a.rect(r.minX, r.minY, r.width, r.height, fill, 14)
    a.rect(r.minX + 3, r.minY + 3, r.width - 6, r.height - 6, cream, 11, enabled ? 0.65 : 0.18, 1.5)
    let ky = hotkey.count > 1
    key(hotkey, r.minX + (ky ? 54 : 36), r.midY, ky ? 68 : 30, true)
    a.text(
      name, r.midX + (cost ? -30 : (ky ? 37 : 17)), r.midY + 1, 22, enabled ? ink : mist, heavy)
    if cost {
      a.line([r.maxX - 112, r.midY - 15, r.maxX - 112, r.midY + 15], ink, 1.5, 0.28)
      a.coin(r.maxX - 84, r.midY, 13)
      a.text(
        String(g.profile.price), r.maxX - 41, r.midY + 1, g.profile.price > 9999 ? 15 : 20, ink,
        heavy)
    }
  }
  func arena() {
    let s = Scene(g, Float(w / h))
    if g.damage > 0 {
      let k = D(g.damage)
      a.gradient(Rect(x: 0, y: 0, width: w, height: h), [0xff1a14, 0xff1a14, 0xff1a14], [k, 0, k])
    }
    a.gradient(Rect(x: 0, y: 0, width: w, height: 110), [ink, ink], [0.42, 0])
    a.gradient(Rect(x: 0, y: h - 147, width: w, height: 147), [ink, ink], [0, 0.68])
    for e in g.monsters
    where !e.kind.guardian && !e.kind.sovereign && e.kind != .nadir && e.kind != .aster
      && e.life > 0
      && length(e.pos - g.pos) < (e.kind.boss ? 28 : 18)
    {
      let p = s.screen(
        xyz(e.pos, g.altitude(of: e) + e.size * 2.09 + (e.kind.flies ? 0.94 * e.size : 0)))
      if let p, p.x > 0.02, p.x < 0.98, p.y > 0.09, p.y < 0.94 {
        let x = D(p.x) * w
        let y = D(p.y) * h
        let width: D = e.kind.boss ? 116 : (e.kind == .brute ? 73 : 56)
        a.rect(x - width / 2 - 2, y - 2, width + 4, 10, ink, 5, 0.93)
        a.rect(
          x - width / 2, y, width * D(e.life / e.maxLife), 6, e.ice > 0 ? 0x6ff7ff : 0xff5447, 3)
        if e.kind.boss {
          a.rect(x - 59, y - 29, 118, 23, ink, 7, 0.87)
          a.text(e.kind.name, x, y - 17, 14, gold, heavy)
        }
        if e.wind > 0 {
          let x = e.kind.boss ? x + 75 : x
          a.diamond(x, y - 16, 10, 0xff4426)
          a.text("!", x, y - 15, 14, ivory, heavy)
        } else if g.aimID == e.id && !g.profile.autoAim {
          a.poly([x - 7, y - 14, x + 7, y - 14, x, y - 6], gold)
        }
      } else if g.fighting {
        let d = unit(e.pos - g.pos)
        let x = D(dot(d, dir(g.cam + pi / 2)))
        let y = -D(dot(d, dir(g.cam)))
        let rot = atan2(x, -y)
        a.local(mid + x * (mid - 35), h * 0.49 + y * (h * 0.37), 1, rot) {
          a.poly([-9, 9, 0, -9, 9, 9, 0, 5], 0xff5235)
        }
      }
    }
    if g.profile.autoAim, let id = g.aimID,
      let e = g.monsters.first(where: { $0.id == id && $0.life > 0 }),
      let pt = s.screen(xyz(e.pos, g.altitude(of: e) + e.height))
    {
      let x = D(pt.x) * w
      let y = D(pt.y) * h
      a.circle(x, y, 15, ink, 5, 0.68)
      a.circle(x, y, 15, 0x78ffd1, 2.5)
      for d: D in [-1, 1] {
        a.line([x + d * 10, y, x + d * 21, y], ivory, 2.2)
        a.line([x, y + d * 10, x, y + d * 21], ivory, 2.2)
      }
    }
    labels(s)
    var labelsOnScreen = [Pt]()
    for m in g.messages where g.opts.showHits || m.value.hasPrefix("+") {
      if let p = s.screen(m.pos) {
        let x = D(p.x) * w
        var y = D(p.y) * h
        if m.foe != nil {
          while y > 120
            && labelsOnScreen.contains(where: { abs($0.y - y) < 23 && abs($0.x - x) < 82 })
          { y -= 24 }
          labelsOnScreen.append(Pt(x: x, y: y))
        }
        let f = D(min(1, m.time * 3))
        let plus = m.value.hasPrefix("+")
        a.text(m.value, x + 1.5, y + 2, plus ? 26 : 23, ink, heavy, 0.5, f)
        a.text(m.value, x, y, plus ? 26 : 23, m.color, heavy, 0.5, f)
        if plus { a.coin(x - 38, y, 10) }
      }
    }
    #if KITSU_TOUCH
    vitality()
    if !g.challenge && g.realm == nil && g.opts.showRadar { mini() }
    #else
    vitality()
    worldHUD()
    defenseHUD()
    if !g.holdingPick {styleHUD()}
    miningOverlay()
    if g.rewardTime > 0 {
      a.rect(mid - 267, 192, 534, 30, ink, 11, 0.91)
      a.fit(g.rewardInfo, mid, 207, 510, 15, 0x7fffd9, heavy)
    }
    if g.flight {
      let wing = g.dragon.wings
      let mode = wing.dive > 0.25 ? tr("PICAJ","DIVE") : wing.climb > 0.25 ? tr("URCARE","CLIMB") : tr("ZBOR","FLIGHT")
      let color = wing.dive > 0.25 ? gold : 0x72e9ff
      let y: D = 181
      a.rect(197,y-20,179,40,ink,12,0.91)
      a.text(mode,210,y,13,color,heavy,0)
      a.text(String(Int(g.dragonLift.rounded()))+" m",358,y,14,ivory,heavy,1)
      a.rect(282,y-14,3,28,mist,1.5,0.4)
      a.line([278,y,289,y],mist,1)
      let marker = y - D(wing.pitch) * 15
      a.diamond(283.5,marker,5,color)
      if g.noticeTime <= 0 && abs(wing.target)>0.065 && !g.inTown {
        let key = g.jumpKey == 49 ? tr("Spațiu","Space") : "`"
        a.rect(197,y+23,179,24,ink,9,0.89)
        a.fit(key + tr("   •   Nivelare","   •   Level flight"),286,y+35,161,13,cream,bold)
      }
    }
    #endif
  }
  func gacha() {
    let time = D(g.age)
    let x = mid - 274
    let y = h / 2
    let spinning = g.reveal > 0
    let seen =
      spinning ? Power(rawValue: Int((g.age - g.rollTime) * 15) % Power.allCases.count) : g.preview
    let hue = seen?.shade ?? 0x80e9ff
    a.gradient(
      Rect(x: 0, y: 0, width: w, height: h), [0x0d1228, 0x202345, 0x101127], [0.98, 0.985, 0.99])
    a.glow(x, y - 72, 482, hue, 0.16)
    var r = Random(84370)
    for i in 0..<174 {
      let cx = D(r.next()) * w
      let cy = D(r.next()) * h
      a.star(
        cx, cy, D(r.range(1, 4.5)), i % 3 == 0 ? gold : ivory, 0.45 + 0.34 * sin(time * 2 + D(i)))
    }
    for d: D in [1, -1] {
      a.c.saveGState()
      a.c.translateBy(x: d == 1 ? 0 : w, y: h)
      a.c.scaleBy(x: d, y: -1)
      for j in 0..<5 {
        let cx = D(j) * 99
        let cy = 86 - D(j) * 24
        for i in 1...9 { a.circle(cx, cy, D(i) * 10, 0x9fa4ed, 1.4, 0.096) }
      }
      a.c.restoreGState()
    }
    a.text("GACHA", 53, 51, 34, gold, titleFont, 0, 1, 1.6)
    let pity = g.profile.powerPity
    let pool = g.profile.powerPool
    guaranteeBar(pity)
    money()
    let cy = y - 94
    a.glow(x, cy, 216, hue, 0.25)
    a.local(x, cy, 1, time * 0.104 + (spinning ? time * 2 : 0)) {
      for j in 0..<48 {
        let rad = D(j) * D.pi / 24
        a.local(0, 0, 1, rad) {
          if j % 4 == 0 {
            a.poly([0, -203, 21, -135, 0, -84, -21, -135], hue, 0.077)
            a.line([-14, -156, 0, -198, 14, -156], hue, 1.25, 0.53)
            a.diamond(0, -194, 5, gold)
          }
          a.line([0, -159, 0, -167], gold, 1.6, 0.75)
        }
      }
      for radius: D in [122, 130, 154, 174] {
        a.circle(0, 0, radius, radius == 174 ? gold : hue, 1.3, 0.48)
      }
      for i in Power.allCases.indices {
        let phase = D(i) * 2 * D.pi / D(Power.allCases.count) - time * 0.36
        a.local(0, 0, 1, phase) {
          let p = Power(rawValue: i)!
          a.circle(0, -143, 20, ink)
          a.circle(0, -143, 19, p.shade, 1.4)
          a.sigil(p, 0, -143, 11, p.shade)
        }
      }
    }
    let flash = spinning ? 0 : max(0, 1 - (time - D(g.rollTime) - 1) * 2.6)
    let f = g.result != nil ? flash : 0
    a.glow(x, cy, 254, ivory, f * 0.68)
    a.crystal(
      seen, x, cy + sin(time * 2.55) * 6, (spinning ? 61 : 89) + 21 * f, 0.046 * sin(time * 2))
    let info: String
    if spinning {
      info = tr("Se alege puterea…", "Rolling power…")
    } else if let p = seen {
      let level = g.profile.ranks[p.i]
      let flag =
        (g.result == p
          ? g.lastRollInfo
          : (g.power == p
            ? tr("Echipată", "Equipped")
            : level > 0 ? tr("În istoric", "In history") : tr("Nedeblocată", "Undiscovered")))
      let bonus = g.result == p && pity.previous != nil ? "PITY   ✦   " : ""
      info = bonus + "\(p.rarity)    /    \(flag)"
    } else {
      info = tr("19 puteri", "19 powers")
    }
    a.text(info, x, y + 114, 17, hue, bold)
    a.text(
      spinning ? "✦" : seen.map(g.profile.title) ?? tr("Prima putere", "First power"), x, y + 148,
      36, ivory, heavy)
    a.text(
      spinning
        ? " "
        : (seen == .aether && g.profile.progress.awakened
          ? tr("Razele lovesc acum și inamicii din jur.", "Rays now hit nearby enemies too.")
          : seen?.text)
          ?? tr("Dă un roll ca să deblochezi o putere.", "Roll to unlock a power."), x, y + 184, 17,
      cream,
      medium)
    let affordable = g.profile.money >= g.profile.price && g.profile.totalWeight > 0
    button(l.roll, spinning ? "Roll…" : "Roll", "R", true, affordable && !spinning)
    let hint =
      g.profile.money < g.profile.price
      ? tr(
        "Mai ai nevoie de \(g.profile.price-g.profile.money) de bani.",
        "You need \(g.profile.price-g.profile.money) more coins.")
      : tr(
        "=   Salvează puterea activă înainte de roll.",
        "=   Save your current power before rolling.")
    if let p = seen, !spinning {
      let rank = g.profile.ranks[p.i]
      let xp =
        rank == Profile.cap
        ? tr("Nivel maxim", "Max level")
        : rank == 0
          ? tr("Nedeblocată", "Undiscovered") : "\(g.profile.xp[p.i]) / \(g.profile.needed(p)) XP"
      if g.profile.drops.contains(p) {
        let r = l.dropClaim
        let confirm = g.confirmDrop == p
        let caption =
          confirm
          ? tr("E din nou   •   Înlocuiește puterea activă", "E again   •   Replace active power")
          : tr("E   •   Ia recompensa", "E   •   Claim drop") + "   " + p.name
            + (rank == 0 ? "" : rank == Profile.cap ? " MAX" : " +\(min(5,Profile.cap-rank))")
        a.rect(r.minX, r.minY, r.width, r.height, confirm ? 0xff9769 : gold, 10, over(r) ? 1 : 0.86)
        a.fit(caption, x, r.midY, 372, 16, ink, heavy)
      } else {
        a.fit(g.profile.title(p) + "   •   " + xp, x, y + 300, 448, 16, hue, bold)
      }
      a.fit(
        tr("K   Abilități   •   ", "K   Skills   •   ") + skillSummary(p),
        x, y + 322, 448, 15, cream, medium)
    }
    a.text(hint, x, y + 347, 14, mist, medium)
    let left = mid + 105
    a.text(tr("Șanse la roll", "Roll odds"), left + 3, y - 271, 27, ivory, heavy, 0)
    a.text("\(g.profile.discovered) / 19", left + 451, y - 270, 20, gold, heavy, 1)
    let hintOdds = oddsHint(
      pity,
      tr(
        "0–9   Detalii     •     +50 bani pe roll după primele 10",
        "0–9   Details     •     +50 coins per roll after the first 10"))
    let drops = g.profile.drops
    let tip =
      tr("◆   Recompense  ", "◆   Drops  ") + String(drops.count)
      + tr(
        "    •    Tab   Pagină    •    E   Ia puterea",
        "    •    Tab   Page    •    E   Claim power")
    a.fit(
      drops.isEmpty ? hintOdds : tip, left + 4, y - 242, 458, 15,
      drops.isEmpty && pity.guaranteed == nil ? mist : gold, bold, 0)
    pager()
    for p in Power.allCases.dropFirst(g.powerOffset).prefix(10) {
      let row = l.item(p.i % 10)
      let cx = row.minX
      let cy = row.midY
      let unlocked =
        g.profile.ranks[p.i] > 0
        && (!spinning || g.result != p || g.lastRollInfo != tr("Nouă", "New"))
      let current = g.power == p && !spinning
      let hue = p.shade
      a.rect(
        cx, row.minY, row.width, row.height, current ? hue : 0x596588, 13,
        current ? 0.17 : over(row) ? 0.49 : 0.21)
      if current || over(row) {
        a.rect(cx, row.minY, row.width, row.height, hue, 13, current ? 0.95 : 0.47, 1.6)
      }
      a.text("\((p.i+1)%10)", cx + 22, cy + 1, 16, mist, bold)
      a.circle(cx + 66, cy, 18, ink)
      a.sigil(p, cx + 66, cy, 12, hue)
      if drops.contains(p) { a.diamond(cx + 94, cy, 6, gold) }
      a.fit(g.profile.title(p), cx + 105, cy - 8, 125, 17, ivory, heavy, 0)
      a.text(p.rarity, cx + 105, cy + 10, 13, hue, medium, 0)
      if unlocked {
        a.text(
          "\(g.profile.ranks[p.i]) / 500", cx + 275, cy, 16, cream,
          bold)
        if current { a.line([cx + 333, cy, cx + 339, cy + 6, cx + 350, cy - 7], hue, 3) }
      } else {
        a.rect(cx + 273, cy - 10, 12, 16, mist, 6, 0.65, 2)
        a.rect(cx + 270, cy - 3.5, 18, 13, mist, 3)
        a.circle(cx + 279, cy + 2, 1.8, ink)
      }
      a.text(pool.chance(p), row.maxX - 20, cy, 16, hue, heavy, 1)
    }
    let back = l.back
    a.rect(back.minX, back.minY, back.width, back.height, 0x434e75, 13, over(back) ? 0.89 : 0.53)
    a.rect(back.minX, back.minY, back.width, back.height, cream, 13, 0.5, 1)
    key("Esc", back.minX + 42, back.midY, 45)
    a.text(
      tr("Înapoi în sat", "Back to town"), back.midX + 12, back.midY + 1, 20,
      ivory, heavy)
  }
  func veil() {
    a.rect(0, 0, w, h, 0x080d23, 0, 0.74)
    let y = h / 2
    let dead = g.mode == .fallen
    a.rect(mid - 290, y - 240, 580, 473, ink, 28, 0.96)
    a.rect(mid - 289, y - 239, 578, 471, gold, 28, 0.62, 1.4)
    a.foxMask(mid, y - 189, 32)
    a.text(
      dead ? tr("Ai fost învins", "Defeated") : tr("Pauză", "Paused"), mid, y - 129, 36, cream,
      heavy)
    if dead {
      a.text(
        tr(
          "Sigilii \(g.profile.crests.count)/6    •    \(g.profile.kills) monștri învinși în total",
          "Seals \(g.profile.crests.count)/6    •    \(g.profile.kills) monsters defeated"),
        mid, y - 55,
        20, ivory)
      a.text(
        tr("Ai păstrat banii și toate puterile.", "Your coins and powers are safe."), mid, y - 7,
        18, mist)
      #if KITSU_TOUCH
      a.text(tr("Apasă Dash când vezi un cerc roșu.", "Tap Dash to escape red circles."),
        mid, y + 52, 20, gold)
      #else
      a.text(
        tr("Încearcă Shift când apare cercul roșu.", "Dodge with Shift when a red circle appears."),
        mid, y + 52, 19, gold)
      #endif
    } else {
      #if KITSU_TOUCH
      let guide = [
        tr("Mișcă joystickul cu degetul stâng.", "Move with your left thumb."),
        tr("Trage pe ecran pentru a roti camera.", "Drag the view to turn the camera."),
        tr("Ține Atac pentru a lovi repetat.", "Hold Hit for repeated attacks."),
        tr("Lângă un filon, apasă Sapă și ține Minerit.", "Beside a vein, tap Pick and hold Mine."),
        tr("Meniu deschide harta, lumile și setările.", "Open Menu for maps, worlds and settings."),
      ]
      for (i,text) in guide.enumerated() { a.fit(text,mid,y-61+D(i)*39,518,21,ivory,medium) }
      #else
      let levels = g.profile.skillUnlocks(g.power ?? .wind)
      let keys = skillLabels.prefix(levels.count).joined(separator: " / ")
      let requirements =
        tr("Niveluri ", "Levels ") + levels.map(String.init).joined(separator: ", ")
      let rows = [
        ("J / Enter", tr("Misiuni / Interacțiune", "Quests / Interact")),
        ((g.jumpKey == 49 ? tr("Spațiu","Space") : "`") + " / Ctrl / Shift",
         tr("Salt / Alunecare / Avânt","Jump / Slide / Dash")),
        ("L / P", tr("Salvări / Setări", "Save slots / Settings")),
        (tr("WASD / săgeți", "WASD / arrows"), tr("Mișcare", "Move")),
        (
          g.attackKey == 49 ? tr("Spațiu / clic","Space / click") : tr("Clic / `","Click / `"),
          g.profile.autoAim
            ? tr("Atac cu țintire automată", "Attack with auto-aim")
            : g.transformed
              ? tr("Gheare în arc", "Sweeping claws") : tr("Atac de bază", "Basic attack")
        ),
        g.isDragon
          ? ("F / T / T × 2", tr("Zbor / Alfa / Hibrid", "Flight / Alpha / Hybrid"))
          : ("Shift / F", tr("Eschivă / undă de șoc", "Dodge / shockwave")),
        (
          tr("Q, E / clic dreapta tras", "Q, E / right drag"),
          g.flight ? tr("Direcție / urcare / picaj","Steer / climb / dive") : tr("Rotește camera", "Rotate camera")
        ),
        ("I / M", tr("Înapoi în sat / Hartă", "Return to town / Map")),
        (tr("G / B în sat", "G / B in town"), tr("Gacha / Arme", "Gacha / Weapons")),
        (keys, requirements),
        ("K / R / H", tr("Abilități / Rase / Portal", "Skills / Races / Portal")),
        ("O / Y / Tab", tr("Lumi / Alchimie / Shift Lock", "Worlds / Alchemy / Shift Lock")),
        ("1, 2, 3", tr("Vindecare / Furie / Aegis", "Heal / Fury / Aegis")),
        (
          "4   /   5, 6", tr("Armă sau putere / Tehnici de armă", "Weapon or power / Weapon skills")
        ),
      ]
      for (i, pair) in rows.enumerated() {
        let row = y - 84 + D(i) * 15.7
        a.text(pair.0, mid - 238, row, 15, gold, bold, 0)
        a.text(pair.1, mid + 237, row, 15, ivory, medium, 1)
      }
      #endif
    }
    if !dead {
      let label = g.profile.difficultyMode.label
      let hp = String(format: "%+.0f%%", (g.profile.healthFactor * g.profile.difficulty - 1) * 100)
      let atk = String(format: "%+.0f%%", (g.profile.attackFactor * g.profile.difficulty - 1) * 100)
      let detail =
        g.challenge
        ? tr("Daunele bossului cresc cu viața ta maximă", "Boss damage scales with max HP")
        : tr(
          "\(g.profile.kills) eliminări   •   \(hp) viață   \(atk) atac",
          "\(g.profile.kills) kills   •   \(hp) HP   \(atk) attack")
      a.fit(label + "   •   " + detail, mid, y - 105, 518, 14, gold, bold)
    }
    #if KITSU_TOUCH
    let label = dead ? tr("Înapoi în sat","Back to town") : tr("Continuă","Resume")
    a.rect(l.resume.minX,y+132,l.resume.width,77,gold,18)
    a.text(label,mid,y+171,28,ink,heavy)
    #else
    button(
      l.resume, dead ? tr("Înapoi în sat", "Back to town") : tr("Continuă", "Continue"), "Enter")
    #endif
  }
}
