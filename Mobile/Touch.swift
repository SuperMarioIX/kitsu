import Foundation

#if os(iOS)
  import UIKit
  import simd
  typealias PanelSize = CGSize
#endif

// The hosts supply top-left coordinates in the same safe rectangle as the scene.
// Only the owner's finger can release a held control.
final class Pocket {
  let g = Arena(), hud = Overlay()
  var sheet = false, caps = true
  private var fingers = [Int: Finger]()
  private var mode = Mode.slots
  private var lastTime = 0.0
  var layout: Layout { Layout(hud.bounds.size) }
  private var cutoutLeft: D = 0, cutoutRight: D = 0
  // The camera notch touches the middle of the short edge. Do not shrink the
  // scene or shift world-space labels. Move only the controls beside the notch.
  func setCutout(left: D, right: D) {
    cutoutLeft = min(0.12, max(0, left))
    cutoutRight = min(0.12, max(0, right))
  }
  private var leftPad: D { cutoutLeft * layout.w }
  private var rightPad: D { cutoutRight * layout.w }
  private var stickX: D { 169 + max(0, leftPad - 30) }
  var music: Float {
    !g.profile.muted && g.opts.music && g.mode != .slots ? (g.playing ? 0.47 : 0.3) : 0
  }
  enum Finger {
    case look(Pt)
    case pad, hit
    case button(UInt16)
  }
  init(folder: URL) throws {
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    let lang = folder.appendingPathComponent("language.txt")
    Language.english = (try? String(contentsOf: lang, encoding: .utf8)) != "ro"
    g.languageChanged = {
      try? (Language.english ? "en" : "ro").write(to: lang, atomically: true, encoding: .utf8)
    }
    hud.game = g
    try g.configureSlots(folder)
    size(1500, 750)
  }
  func size(_ w: D, _ h: D) {
    cancel()
    hud.bounds = Rect(x: 0, y: 0, width: max(1, w), height: max(1, h))
  }
  func cancel() {
    fingers.removeAll()
    g.clearInput()
  }
  func suspend() {
    sheet = false
    cancel()
    if g.playing { tap(53) }
    if g.slot >= 0 { g.save() }
    lastTime = 0
  }
  func back() {
    if sheet {
      sheet = false
      cancel()
    } else {
      tap(53)
    }
  }
  private func sync() {
    if mode != g.mode {
      cancel()
      mode = g.mode
      sheet = false
      caps = true
      lastTime = 0
    }
  }
  func frame(_ now: Double) {
    let dt: Float = lastTime == 0 ? 1 / 60 : Float(min(0.075, max(0, now - lastTime)))
    lastTime = now
    if !sheet {
      let n = max(1, Int(ceil(dt * 60 - 0.05)))
      for _ in 0..<n { g.tick(dt / Float(n)) }
    }
    sync()
  }
  private func tap(_ k: UInt16) {
    g.key(k)
    g.key(k, false)
    sync()
  }
  private func pad(_ p: Pt) {
    let v = V2(Float(p.x - stickX), Float(layout.h - 169 - p.y))
    g.stick = length(v) < 14 ? .zero : v / max(96, length(v))
  }
  func event(_ phase: Int, _ id: Int, _ x: D, _ y: D) {
    sync()
    let l = layout
    let p = Pt(x: x / l.scale, y: y / l.scale)
    if phase == 2 || phase == 3 {
      switch fingers.removeValue(forKey: id) {
      case .hit: g.shoot(false)
      case .pad: g.stick = .zero
      default: break
      }
      return
    }
    if phase == 1 {
      switch fingers[id] {
      case .look(let old):
        g.lookVertical(Float(p.y - old.y))
        g.cam += Float(p.x - old.x) * 0.005 * g.opts.lens.effective
        if g.locked { g.facing = g.cam } else { g.manual = 1.4 }
        fingers[id] = .look(p)
      case .pad: pad(p)
      default: break
      }
      return
    }
    if let b = buttons().first(where: { $0.r.contains(p) }) {
      let k = b.key
      if k == 800 {
        sheet.toggle()
        cancel()
        return
      }
      if k == 801 {
        guard !g.mouse else { return }
        fingers[id] = .hit
        g.shoot(true)
        return
      }
      if k == 802 {
        caps.toggle()
        return
      }
      if k == 803 {
        g.editHero(b.label == "␣" ? " " : b.label)
        caps = false
        return
      }
      sheet = false
      fingers[id] = .button(k)
      tap(k)
      return
    }
    if sheet {
      sheet = false
      return
    }
    if !g.playing {
      if g.mode == .secret || g.mode == .rename { return }
      if let key = hud.action(Pt(x: x, y: hud.bounds.height - y)) { tap(key) }
      return
    }
    if g.opts.showRadar && !g.challenge && g.realm == nil && l.mapButton.contains(p) {
      tap(46)
    } else if p.x < stickX + 166 && p.y > l.h - 335 {
      if !fingers.values.contains(where: {
        if case .pad = $0 { return true }
        return false
      }) {
        fingers[id] = .pad
        pad(p)
      }
    } else {
      fingers[id] = .look(p)
    }
  }
  struct Button {
    let key: UInt16, label: String, r: Rect, color: Int, round: Bool
    let timer: Float
  }
  func buttons() -> [Button] {
    let l = layout
    let w = l.w
    let h = l.h
    let m = l.mid
    var items = [Button]()
    func add(
      _ k: UInt16, _ name: String, _ x: D, _ y: D, _ width: D, _ height: D = 69,
      _ col: Int = cream, _ round: Bool = false, _ cd: Float = 0
    ) {
      // Use a single rectangle for painting and hit testing, including after rotation.
      let clearCenter = abs(y - h/2) <= 52 + height/2
      let cx = clearCenter
        ? min(w - rightPad - width/2 - 8, max(leftPad + width/2 + 8, x)) : x
      items.append(
        Button(
          key: k, label: name,
          r: Rect(x: cx - width / 2, y: y - height / 2, width: width, height: height),
          color: col, round: round, timer: cd))
    }
    let back = tr("Înapoi", "Back")
    if sheet {
      let pages: [(UInt16, String)] = [
        (24, tr("Erou", "Hero")), (46, tr("Hartă", "Map")), (31, tr("Lumi", "Worlds")),
        (38, tr("Misiuni", "Quests")), (40, tr("Puteri", "Powers")),
        (5, "Gacha"), (15, tr("Rase", "Races")),
        (11, g.inTown ? tr("Arme", "Weapons") : tr("Târnăcop", "Pickaxe")),
        (32, tr("Armuri", "Armor")), (43, tr("Rucsac", "Mining bag")),
        (16, tr("Poțiuni", "Potions")), (4, tr("Portal", "Portal")), (34, "Spawn"),
        (48, "Shift lock"), (122, tr("Cod", "Code")),
        (18, tr("Viață", "Heal")), (19, tr("Furie", "Fury")), (20, tr("Scut", "Ward")),
        (35, tr("Setări", "Settings")), (37, tr("Salvări", "Saves")),
        (26, tr("Trezire 1", "Awaken 1")), (28, tr("Trezire 2", "Awaken 2")),
        (25, tr("Trezire 3", "Awaken 3")), (29, tr("Trezire 4", "Awaken 4")),
        (53, tr("Pauză", "Pause")),
      ]
      for (i, e) in pages.enumerated() {
        let color = i < 5 ? gold : i < 10 ? 0x7de9da : cream
        add(e.0, e.1, m + D(i % 5 - 2) * 209, h / 2 - 153 + D(i / 5) * 91, 198, 80, color)
      }
      add(800, back, m + 452, h / 2 - 260, 134, 62, gold)
    } else if g.mode == .rename || g.mode == .secret {
      let numeric = g.mode == .secret
      let rows = numeric ? ["1234567890"] : ["1234567890", "QWERTYUIOP", "ASDFGHJKL", "ZXCVBNM"]
      for (j, row) in rows.enumerated() {
        for (i, c) in row.enumerated() {
          let x = m + (D(i) - D(row.count - 1) / 2) * 94
          let label = caps ? String(c) : String(c).lowercased()
          add(numeric ? numberKeys[i] : 803, label, x, h / 2 - 117 + D(j) * 80, 86, 72)
        }
      }
      let y = h / 2 + 234
      add(53, back, m - 384, y, 164)
      if !numeric {
        add(802, "Aa", m - 218, y, 130)
        add(803, "␣", m - 42, y, 200)
      }
      add(51, "⌫", m + 150, y, 140)
      add(36, numeric ? "OK" : tr("Salvează", "Save"), m + 351, y, 225, 77, gold)
    } else if g.playing {
      add(24, "", 177, 66, 321, 96)
      add(800, tr("Meniu", "Menu"), w - 104, 58, 153, 77, gold)
      add(43, tr("Rucsac", "Bag"), w - 272, 58, 139)
      add(
        11,
        g.inTown && !g.holdingPick
          ? tr("Arme", "Arms") : g.holdingPick ? tr("Luptă", "Fight") : tr("Sapă", "Pick"), w - 423,
        58, 137, 69, 0x79edcc)
      let pick = g.holdingPick
      let hit = pick ? tr("Minerit", "Mine") : tr("Atac", "Hit")
      add(801, hit, w - 144, h - 151, 155, 155, pick ? 0x6ff9cb : gold, true)
      add(
        g.jumpKey, g.flight ? tr("Drept", "Level") : tr("Salt", "Jump"), w - 80, h - 305, 109, 109,
        cream, true)
      add(56, "Dash", w - 218 - max(0, rightPad - 17), h - 302, 110, 110, cream, true, g.dashCD)
      add(59, tr("Glisare", "Slide"), w - 302, h - 158, 105, 105, cream, true)
      if let text = g.newPrompt
        ?? (g.closestNPC != nil || g.altar != nil ? tr("Vorbește", "Talk") : nil)
      {
        add(36, text, m, h - 221, 350, 72, gold)
      } else {
        add(36, tr("Interacțiune", "Interact"), 171, 217, 239, 68, gold)
      }
      if g.inTown {
        add(5, "Gacha", m - 131, h - 91, 238, 92, gold)
        add(15, tr("Rase", "Races"), m + 131, h - 91, 238, 92, 0x9adfff)
      } else if !pick {
        if let p = g.power {
          let count = g.maxAbilities + 1
          let stride = min(101, (w - 754) / D(count))
          for i in 0..<count {
            let f = i == count - 1
            let j = f ? 5 : i
            let cd = f ? g.nova : g.cooldowns[i]
            let level = f && !g.isDragon ? 1 : p.skillLevels[j]
            let locked = g.profile.ranks[p.i] < level
            add(
              f ? 3 : skillKeys[i], skillLabels[j] + (locked ? " · \(level)" : ""),
              m + (D(i) - D(count - 1) / 2) * stride, h - 80, stride - 7, 85,
              locked ? mist : p.shade, false, cd)
          }
        }
        let item = g.profile.weapon
        add(21, g.useWeapon ? item.name : (g.power?.name ?? item.name), 178, 302, 254, 68, gold)
        if item.hasArts {
          for i in 0..<2 {
            add(
              i == 0 ? 23 : 22, "Art \(i+1)", D(108 + 140 * i) + max(0, leftPad - 34), 378, 132, 67, item.hue, false,
              g.weaponTimers[i])
          }
        }
      }
    } else {
      if (g.mode != .slots || g.slot >= 0)
        && ![
          .gacha, .races, .shop, .market, .workshop, .hero, .armor, .book, .gate, .risk, .abyss,
          .merchant, .pause, .fallen,
        ].contains(g.mode)
      {
        add(53, "‹", 47, g.mode == .map ? 54 : h / 2, 77, 77, gold, true)
      }
      if g.mode == .fallen || g.mode == .pause {
        add(36, "", m, h / 2 + 171, 360, 91)
      }
      if g.mode == .map {
        add(51, "×", 47, 153, 77, 77, cream, true)
        add(3, "F", 47, 252, 77, 77, cream, true)
      }
      if [.gacha, .races].contains(g.mode) {
        add(24, tr("Erou", "Hero"), 64, h - 62, 110)
      }
    }
    return items
  }

  func paint(_ c: CGContext) {
    let l = layout
    let w = l.w
    let h = l.h
    let m = l.mid
    let a = Canvas(c: c)
    let keyboard = g.mode == .rename || g.mode == .secret
    if !keyboard { hud.render(c, hud.bounds.size) }
    c.saveGState()
    c.translateBy(x: 0, y: hud.bounds.height)
    c.scaleBy(x: l.scale, y: -l.scale)
    defer { c.restoreGState() }
    if keyboard || sheet {
      a.rect(0, 0, w, h, ink, 0, keyboard ? 1 : 0.67)
      a.rect(m - 551, h / 2 - 308, 1102, 616, 0x192442, 34, 0.98)
      a.rect(m - 551, h / 2 - 308, 1102, 616, 0x6085ad, 34, 0.85, 2)
      a.foxMask(m - 488, h / 2 - 259, 35)
      let title =
        sheet
        ? tr("Meniu rapid", "Quick menu")
        : g.mode == .secret ? tr("Cod secret", "Secret code") : tr("Numele eroului", "Hero name")
      a.text(title, m - 433, h / 2 - 255, 35, gold, titleFont, 0)
      if keyboard {
        a.text(
          (g.mode == .secret ? g.input : g.draft) + "_", m + 238, h / 2 - 255, 34, ivory, heavy)
        if g.mode == .secret {
          a.fit(g.codeResponse, m, h / 2 + 12, 890, 34, gold, heavy)
          a.fit(g.boostInfo, m, h / 2 + 80, 890, 24, cream, bold)
        }
      }
    } else if g.playing {
      a.coin(56, 135, 18)
      a.text(String(g.profile.money), 82, 135, 23, gold, heavy, 0)
      let text = g.flight ? "\(Int(g.dragonLift)) m" : g.location
      let center = min(m, w - 706)
      a.rect(center - 170, 24, 340, 56, ink, 21, 0.87)
      a.fit(text, center, 52, 311, 23, cream, heavy)
      if let v = g.nearestVein, g.holdingPick {
        let hp = g.rockLife(v)
        let label = hp == 0 ? "\(Int(ceil(g.oreCooldown[v.id])))s" : "\(hp) / \(v.capacity)"
        bar(a, v.mineral.title + "   " + label, D(hp) / D(v.capacity), v.mineral.color)
      } else if let foe = g.monsters.first(where: {
        $0.kind.boss && $0.life > 0 && length($0.pos - g.pos) < 44
      }) {
        bar(a, foe.kind.name + "    \(Int(ceil(foe.life)))", D(foe.life / foe.maxLife), 0xff6555)
      } else if let target = g.trackedPoint {
        let v = target - g.pos
        a.rect(m - 212, 89, 424, 55, ink, 19, 0.87)
        a.local(m - 176, 117, 1.4, D(yaw(v) - g.cam)) { a.poly([-8, 8, 0, -12, 8, 8, 0, 3], gold) }
        a.fit(g.trackedName + "  \(Int(length(v))) m", m + 18, 117, 338, 21, gold, bold)
      }
      var hint = g.rewardTime > 0 ? g.rewardInfo : g.noticeTime > 0 ? g.notice : ""
      if g.digging.display > 0 && !g.digging.haul.isEmpty {
        hint = Mineral.allCases.reversed().compactMap { mat in
          g.digging.haul[mat].map { "\(mat.title) ×\($0)" }
        }.joined(separator: "  ·  ")
      }
      if !hint.isEmpty {
        a.rect(m - 307, 178, 614, 46, ink, 16, 0.88)
        a.fit(hint, m, 201, 588, 21, gold, heavy)
      }
      if g.holdingPick {
        a.rect(m - 164, h - 114, 328, 68, ink, 20, 0.9)
        a.fit(
          g.profile.pick.name + "  ·  \(g.profile.pick.damage)", m, h - 80, 300, 24,
          g.profile.pick.color, heavy)
      }
      a.local(stickX, h - 169) {
        a.circle(0, 0, 126, ink, 0, 0.47)
        a.circle(0, 0, 123, ivory, 3, 0.47)
        for i in 0..<4 {
          a.local(0, 0, 1, D(i) * .pi / 2) { a.poly([-14, -93, 0, -107, 14, -93], ivory, 0.8) }
        }
        let x = D(g.stick.x) * 77
        let y = -D(g.stick.y) * 77
        a.circle(x, y, 52, ink, 0, 0.66)
        a.circle(x, y, 49, cream, 0, 0.29)
        a.circle(x, y, 49, cream, 4, 0.96)
        a.diamond(x, y, 16, gold, 0.9)
      }
    }
    for b in buttons() where !b.label.isEmpty {
      let r = b.r
      let x = r.midX
      let y = r.midY
      let on =
        b.key == 801
        ? g.mouse
        : fingers.values.contains {
          if case .button(let k) = $0 { return k == b.key }
          return false
        }
      let primary = b.key == 801
      let radius = b.round ? r.width / 2 : min(20, r.height / 3)
      let accent = on || primary
      a.rect(r.minX, r.minY + 5, r.width, r.height, ink, radius, 0.48)
      a.rect(
        r.minX, r.minY, r.width, r.height, on ? ivory : primary ? b.color : ink, radius,
        accent ? 0.96 : 0.83)
      a.rect(r.minX, r.minY, r.width, r.height, b.color, radius, 0.82, 3)
      if primary { a.circle(x, y, r.width / 2 - 9, ink, 2, 0.5) }
      let label = b.timer > 0 ? String(format: "%.1f", Double(b.timer)) : b.label
      a.fit(
        label, x, y, r.width - 14, primary ? 34 : b.round ? 25 : 26,
        accent ? ink : b.timer > 0 ? mist : b.color, heavy)
    }
  }
  private func bar(_ a: Canvas, _ label: String, _ ratio: D, _ col: Int) {
    let m = layout.mid
    a.rect(m - 218, 87, 436, 75, ink, 16, 0.93)
    a.fit(label, m, 113, 398, 23, cream, heavy)
    a.rect(m - 194, 136, 388, 11, 0x4d5069, 5)
    if ratio > 0 { a.rect(m - 194, 136, 388 * min(ratio, 1), 11, col, 5) }
  }
}
