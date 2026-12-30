import Foundation

@main
struct MobileTest {
  static func main() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: folder) }
    let host = try Pocket(folder: folder)
    let g = host.g
    var time = 0.0
    func tick(_ count: Int) {
      for _ in 0..<count {
        time += 1.0 / 60
        host.frame(time)
      }
    }
    func touch(_ phase: Int, _ id: Int, _ x: D, _ y: D) {
      let s = host.layout.scale
      host.event(phase, id, x * s, y * s)
    }
    func press(_ k: UInt16, _ id: Int = 9, _ hold: Bool = false) {
      guard let b = host.buttons().first(where: { $0.key == k }) else {
        fatalError("Missing control \(k)")
      }
      touch(0, id, b.r.midX, b.r.midY)
      if !hold { touch(2, id, 0, 0) }
    }
    host.size(912, 410)
    let slot = host.layout.slotCard(1)
    touch(0, 1, slot.midX, slot.midY)
    touch(2, 1, 0, 0)
    precondition(g.playing && g.slot == 1)
    host.size(2372, 1080)
    for left in [true, false] {
      let inset: D = 120 / 2372
      host.setCutout(left: left ? inset : 0, right: left ? 0 : inset)
      let l = host.layout
      precondition(abs(l.w * l.scale - 2372) < 0.01)
      for b in host.buttons() where abs(b.r.midY - l.h / 2) < b.r.height / 2 + 52 {
        precondition(left ? b.r.minX >= inset * l.w : b.r.maxX <= (1 - inset) * l.w)
      }
      host.paint(CGContext())
      press(801, 3, true)
      precondition(g.mouse)
      touch(2, 3, 0, 0)
      touch(0, 1, 169 + (left ? inset * l.w - 30 : 0), l.h - 254)
      precondition(g.stick.y > 0 && abs(g.stick.x) < 0.001)
      touch(2, 1, 0, 0)
    }
    host.setCutout(left: 0, right: 0)
    for pair in [(844, 390), (1720, 820), (1180, 820), (2560, 1080)] {
      host.size(D(pair.0), D(pair.1))
      let a = g.pos
      let before = g.cam
      touch(0, 1, 169, host.layout.h - 254)
      touch(0, 2, host.layout.mid, 339)
      touch(1, 2, host.layout.mid + 125, 337)
      press(801, 3, true)
      tick(4)
      precondition(g.mouse && g.stick.y > 0 && length(g.pos - a) > 0 && g.cam != before)
      touch(2, 2, 0, 0)
      precondition(g.mouse && g.stick.y > 0)
      touch(3, 3, 0, 0)
      precondition(!g.mouse && g.stick.y > 0)
      touch(2, 1, 0, 0)
      precondition(g.stick == .zero)
      host.paint(CGContext())
      press(800)
      host.paint(CGContext())
      press(46)
      precondition(g.mode == .map)
      press(53)
      precondition(g.playing)
    }
    press(800)
    press(35)
    let name = host.layout.nickname
    touch(0, 2, name.midX, name.midY)
    touch(2, 2, 0, 0)
    precondition(g.mode == .rename)
    for key in ["K", "i", "t"] {
      let b = host.buttons().first(where: { $0.label == key })!.r
      touch(0, 2, b.midX, b.midY)
      touch(2, 2, 0, 0)
    }
    press(36)
    press(53)
    precondition(g.profile.hero == "Kit" && g.playing)
    g.retry()
    g.monsters = []
    let ore = Vein.all[0]
    g.pos = ore.pos + World.lateral(0) * 2.25
    press(11)
    press(801, 4, true)
    tick(53)
    precondition(g.holdingPick && g.rockLife(ore) < ore.capacity)
    host.suspend()
    precondition(!g.mouse && g.mode == .pause)
    let next = try Pocket(folder: folder)
    next.g.loadSlot(1)
    precondition(next.g.profile.hero == "Kit" && next.g.rockLife(ore) == g.rockLife(ore))
    try checkImport(folder)
    press(36)
    press(11)
    for p in Power.allCases {
      g.profile.active = p
      g.profile.ranks[p.i] = 500
      host.paint(CGContext())
      precondition(host.buttons().contains(where: { $0.key == 3 }))
    }
    print(
      "Mobile OK • cutouts on both edges, USB import, four layouts, multitouch, menus, rename, mining, suspend, reload and every power"
    )
  }
  static func checkImport(_ folder: URL) throws {
    let slots = GameFiles(directory: folder)
    let inbox = folder.appendingPathComponent("Import")
    try FileManager.default.createDirectory(at: inbox, withIntermediateDirectories: false)
    let staging = GameFiles(directory: inbox)
    let input = staging.path(0)
    let existing = try (0...1).map { try Data(contentsOf: slots.path($0)) }
    let missing = try slots.receiveSave(from: inbox)
    precondition(missing == nil)
    try Data("invalid".utf8).write(to: input)
    do {
      _ = try slots.receiveSave(from: inbox)
      fatalError("Invalid import accepted")
    } catch GameFiles.ImportError.invalid {}
    precondition(!slots.exists(2) && staging.exists(0))
    if let source = ProcessInfo.processInfo.environment["MOBILE_PROFILE"] {
      try Data(contentsOf: URL(fileURLWithPath: source)).write(to: input)
    } else {
      var fresh = slots.valid(0)!
      fresh.money += 5
      try fresh.save(input)
    }
    let copy = try Data(contentsOf: input)
    for _ in 0..<2 {
      try copy.write(to: input)
      let index = try slots.receiveSave(from: inbox)
      let saved = try Data(contentsOf: slots.path(2))
      precondition(index == 2 && !staging.exists(0) && copy == saved && slots.valid(2) != nil)
    }
    var extra = slots.valid(0)!
    extra.money += 7
    try extra.save(input)
    do {
      _ = try slots.receiveSave(from: inbox)
      fatalError("Overwrote an existing phone save")
    } catch GameFiles.ImportError.full {}
    let after = try (0...2).map { try Data(contentsOf: slots.path($0)) }
    precondition(after == existing + [copy] && staging.exists(0))
  }
}
