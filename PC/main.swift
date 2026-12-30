import Foundation
import KitsuNative

struct Preferences: Codable {
  var english = true
  var quality: Int32 = 0
  var rayTracing = false
}

final class Client {
  let g = Arena(), hud = Overlay(), context = CGContext()
  let settingsURL: URL
  var preferences: Preferences
  var graphics = false, quit = false
  var terrain = -1, mesh = Mesh(), lastMesh = Mesh()
  var oldPositions: [V4] = []
  var lastEye = V4.zero, lastDirection = V4.zero
  var resetHistory = true
  var lastTime: Double = 0
  let width: D, height: D

  init(folder: URL) throws {
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    settingsURL = folder.appendingPathComponent("graphics.json")
    preferences =
      (try? JSONDecoder().decode(Preferences.self, from: Data(contentsOf: settingsURL)))
      ?? Preferences()
    Language.english = preferences.english
    guard
      kOpen(folder.path, max(0, min(3, preferences.quality)), preferences.rayTracing ? 1 : 0) != 0
    else {
      throw NativeError()
    }
    let display = kDisplay()
    width = D(display.width)
    height = D(display.height)
    precondition(MemoryLayout<Vertex>.stride == 32 && MemoryLayout<Scene>.stride == 368)
    hud.game = g
    hud.bounds = Rect(x: 0, y: 0, width: width, height: height)
    try g.configureSlots(folder)
    g.languageChanged = { [weak self] in self?.storeOptions() }
    g.play = { kAudio(Int32($0.rawValue), 0.30) }
  }

  func storeOptions() {
    let d = kDisplay()
    preferences = Preferences(english: Language.english, quality: d.dlss, rayTracing: d.rt != 0)
    do { try JSONEncoder().encode(preferences).write(to: settingsURL, options: .atomic) } catch {
      print("Could not save graphics settings", error)
    }
  }

  func adjust(_ key: UInt16) {
    let d = kDisplay()
    if key == 53 || key == 36 || key == 1000 {
      graphics.toggle()
      g.clearInput()
    } else if key == 18 && d.canDLSS != 0 {
      kSettings((d.dlss + 1) % 4, d.rt)
      storeOptions()
    } else if key == 19 && d.canRT != 0 {
      kSettings(d.dlss, 1 - d.rt)
      storeOptions()
    }
    resetHistory = true
    lastTime = 0
  }

  func event(_ e: KEvent) {
    let key = UInt16(truncatingIfNeeded: e.key)
    let point = Pt(x: D(e.x), y: height - D(e.y))
    switch e.kind {
    case 1:
      if graphics || key == 1000 {
        adjust(key)
        return
      }
      if g.mode == .rename && ![36, 53, 51, 76].contains(key) { return }
      if e.x != 0 && g.mode == .map, let i = numberKeys.prefix(6).firstIndex(of: key) {
        g.key(UInt16(200 + i))
      } else {
        g.key(key)
      }
    case 2: g.key(key, false)
    case 3:
      if graphics {
        let scale = Layout(hud.bounds.size).scale
        let x = (D(e.x) - width / 2) / scale
        let y = (D(e.y) - height / 2) / scale
        if abs(x) < 310 {
          if abs(y + 29) < 31 { adjust(18) }
          if abs(y - 43) < 31 { adjust(19) }
          if y > 112 && y < 178 { adjust(53) }
        }
      } else if g.locked && g.playing {
        g.shoot(true)
      } else if let k = hud.action(point) {
        g.key(k)
        g.key(k, false)
      } else {
        g.shoot(true)
      }
    case 4: g.shoot(false)
    case 5:
      if !graphics {
        if g.playing && (g.locked || e.key != 0) {
          g.lookVertical(Float(e.y))
          g.cam += Float(e.x) * (g.locked ? 0.007 : 0.009) * g.opts.lens.effective
          if g.locked { g.facing = g.cam } else { g.manual = 1.4 }
        }
      }
    case 6: hud.hover = point
    case 7:
      if !graphics && g.mode == .rename, let c = Unicode.Scalar(UInt32(e.key)) {
        g.editHero(String(c))
      }
    case 8:
      if g.fighting && !graphics { g.key(53) }
      g.clearInput()
      lastTime = 0
      resetHistory = true
    case 9: quit = true
    default: break
    }
  }

  func drawGraphics(_ d: KDisplay) {
    let a = Canvas(c: context)
    let scale = Layout(hud.bounds.size).scale
    let unavailable = tr("Indisponibil", "Unavailable")
    let off = tr("Oprit", "Off")
    let quality = [
      off, tr("Calitate", "Quality"), tr("Echilibrat", "Balanced"),
      tr("Performanță", "Performance"),
    ]
    a.local(width / 2, height / 2, scale) {
      a.c.scaleBy(x: 1, y: -1)
      if !graphics {
        if g.mode == .settings || g.mode == .slots {
          a.rect(-147, -373, 294, 32, ink, 12, 0.94)
          a.text(tr("F8   •   Grafică PC", "F8   •   PC Graphics"), 0, -357, 16, gold, heavy)
        }
        return
      }
      a.rect(
        -width / scale, -height / scale, 2 * width / scale, 2 * height / scale, 0x080e27, 0, 0.65)
      a.rect(-347, -210, 694, 420, ink, 24, 0.99)
      a.rect(-347, -210, 694, 420, 0x6abced, 24, 0.6, 2)
      a.star(-296, -158, 22, gold)
      a.text(tr("Grafică PC", "PC Graphics"), -255, -158, 32, cream, titleFont, 0)
      a.text("DIRECTX 12", 303, -158, 15, 0x72f8d5, heavy, 1)
      a.fit(String(cString: kAdapter()), 0, -102, 606, 17, mist, medium)
      func row(_ y: D, _ label: String, _ value: String, _ enabled: Bool) {
        a.rect(-310, y - 31, 620, 62, 0x39597d, 11, 0.49)
        a.text(label, -287, y, 19, ivory, bold, 0)
        a.text(value, 287, y, 18, enabled ? 0x72f8d5 : mist, heavy, 1)
      }
      row(
        -29, "1    DLSS Super Resolution", d.canDLSS == 0 ? unavailable : quality[Int(d.dlss)],
        d.dlss != 0)
      row(
        43, tr("2    Umbre prin ray tracing", "2    Ray-traced shadows"),
        d.canRT == 0 ? unavailable : (d.rt == 1 ? tr("Pornit", "On") : off), d.rt == 1)
      a.text("\(d.rw) × \(d.rh)    →    \(d.width) × \(d.height)", 0, 100, 17, mist, medium)
      a.rect(-175, 124, 350, 50, gold, 12)
      a.text(tr("F8   •   Înapoi", "F8   •   Back"), 0, 149, 18, ink, heavy)
    }
  }

  func loadWorld(_ key: Int) throws {
    var world = Mesh()
    let detail = g.opts.detailedMeshes
    if !g.challenge {
      if g.inCave { world = Mesh.geode(detail) }
      else if let r = g.realm {
        world = Mesh.realmMesh(r, detailed: detail)
      } else if g.land == .kitsu {
        world = Mesh.island(detailed: detail)
      } else {
        world = Mesh.overworld(g.land, detailed: detail)
      }
    }
    let domain: Domain? = g.surface ? g.land : nil
    for i in world.vertices.indices {
      let p = xz(world.vertices[i].p)
      if world.vertices[i].surface.w != 11 {
        world.vertices[i].p.y += g.inCave ? Jade.height(p) : domain?.elevation(p) ?? World.height(p)
      }
    }
    let n = Int32(world.vertices.count)
    guard world.vertices.withUnsafeBytes({ kWorld($0.baseAddress, n) }) != 0 else {
      throw NativeError()
    }
    terrain = key
    resetHistory = true
    lastTime = 0
  }

  func render(_ display: KDisplay) throws {
    let covered =
      [
        .slots, .map, .shop, .settings, .journal, .secret, .market, .realms, .rename, .armor,
        .abyss, .merchant, .camera, .contracts, .awaken, .worlds, .workshop,
      ] as [Mode]
    if covered.contains(g.mode) {
      resetHistory = true
      guard kRender(nil, nil, nil, 0, 1) != 0 else { throw NativeError() }
    } else {
      let key =
        g.challenge
        ? 300 : (g.inCave ? 20 : g.realm.map { 10 + $0.i } ?? g.land.i) + (g.opts.detailedMeshes ? 100 : 0)
      if key != terrain { try loadWorld(key) }
      var scene = Scene(g, Float(width / height))
      mesh.detailed = g.opts.detailedMeshes
      mesh.dynamic(g)
      scene.environment.z = Float(mesh.dragonVertices)
      scene.environment.w = g.dragon.size
      let count = mesh.vertices.count
      let cut =
        resetHistory || length(scene.eye - lastEye) > 6 || dot(lastDirection, scene.forward) < 0.75
      lastEye = scene.eye
      lastDirection = scene.forward
      oldPositions.removeAll(keepingCapacity: true)
      if display.dlss != 0 && !cut {
        oldPositions.reserveCapacity(count)
        for v in mesh.vertices { oldPositions.append(V4(v.p, 1)) }
        // Changing effects have no stable mesh identity. Never match a new entity to a
        // different entity that happened to occupy the same vertex indices last frame.
        for (id, indices) in mesh.actorRanges {
          guard let before = lastMesh.actorRanges[id], before.count == indices.count else {
            continue
          }
          for (now, old) in zip(indices, before) {
            let pos = lastMesh.vertices[old].p
            if length_squared(pos - mesh.vertices[now].p) < 25 { oldPositions[now] = V4(pos, 1) }
          }
        }
      }
      let ok = mesh.vertices.withUnsafeBytes { verts in
        oldPositions.withUnsafeBytes { old in
          kRender(
            &scene, verts.baseAddress, old.isEmpty ? nil : old.baseAddress, Int32(count),
            cut ? 1 : 0)
        }
      }
      guard ok != 0 else { throw NativeError() }
      swap(&lastMesh, &mesh)
      resetHistory = false
    }
    hud.render(context, hud.bounds.size)
    drawGraphics(kDisplay())
    let hz = graphics ? 30 : g.fighting ? g.opts.frames : g.mode == .pause ? 12 : 30
    if kPresent(Int32(hz)) == 0 { throw NativeError() }
  }

  // Exercise real capability checks and wait for completed GPU work. All progress
  // for this automated run is stored in a disposable directory.
  func checkGPU() throws {
    g.loadSlot(0)
    g.play = nil
    let caps = kDisplay()
    var modes: [(Int32, Int32)] = [(0, 0)]
    if caps.canDLSS != 0 { modes += [(1, 0), (2, 0), (3, 0)] }
    if caps.canRT != 0 { modes.append((0, 1)) }
    if caps.canDLSS != 0 && caps.canRT != 0 { modes.append((1, 1)) }
    modes.append((0, 0))
    for (quality, ray) in modes {
      kSettings(quality, ray)
      resetHistory = true
      for _ in 0..<24 {
        var e = KEvent()
        while kNext(&e) != 0 {
          if e.kind == 9 || (e.kind == 1 && e.key == 53) {
            print("Check cancelled.")
            return
          }
        }
        g.tick(1 / 60)
        g.cam += 0.012
        try render(kDisplay())
      }
      guard kValidate(quality, ray) != 0 else { throw ProbeFailure.mode }
    }
    print("All available graphics modes completed. Unsupported modes were skipped.")
  }

  func run() throws {
    while !quit {
      var e = KEvent()
      while kNext(&e) != 0 { event(e) }
      if quit { break }
      let d = kDisplay()
      let active = d.active != 0
      let capture = active && !graphics && g.locked && g.playing
      kMouse(capture ? 1 : 0)
      if capture { hud.hover = nil }
      let music =
        active && !g.profile.muted && g.opts.music && g.mode != .slots
        && (!g.fighting || g.power != nil)
      kAudio(-1, music ? (g.fighting ? 0.47 : 0.30) : 0)
      if !active {
        Thread.sleep(forTimeInterval: 0.05)
        continue
      }
      let now = ProcessInfo.processInfo.systemUptime
      let dt: Float = lastTime == 0 ? 1 / 60 : Float(min(0.075, max(0, now - lastTime)))
      lastTime = now
      if !graphics {
        let steps = max(1, Int(ceil(dt * 60 - 0.05)))
        for _ in 0..<steps { g.tick(dt / Float(steps)) }
      }
      try render(d)
    }
    if g.slot >= 0 { g.save() }
  }
}

enum ProbeFailure: Error { case mode }
struct NativeError: Error, CustomStringConvertible {
  let description = String(cString: kError())
}
do {
  let base =
    ProcessInfo.processInfo.environment["LOCALAPPDATA"] ?? FileManager.default.currentDirectoryPath
  if CommandLine.arguments.contains("--check-gpu") {
    let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: dir) }
    let client = try Client(folder: dir)
    try client.checkGPU()
    kClose()
  } else {
    let client = try Client(
      folder: URL(fileURLWithPath: base, isDirectory: true).appendingPathComponent("Kitsu"))
    try client.run()
    kClose()
  }
} catch {
  kClose()
  print("Kitsu could not continue.", error)
  exit(1)
}
