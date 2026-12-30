import AppKit
import MetalKit

final class GameView: MTKView {
  var g: Arena!
  var hud: Overlay!
  private var captured = false
  func syncMouse(_ want: Bool) {
    guard captured != want else { return }
    if want {
      guard let window, window.isKeyWindow, let screen = NSScreen.screens.first else { return }
      let p = window.convertPoint(
        toScreen: convert(CGPoint(x: bounds.midX, y: bounds.midY), to: nil))
      guard CGWarpMouseCursorPosition(CGPoint(x: p.x, y: screen.frame.maxY - p.y)) == .success,
        CGAssociateMouseAndMouseCursorPosition(0) == .success
      else { return }
      hud.hover = nil
      NSCursor.hide()
    } else {
      CGAssociateMouseAndMouseCursorPosition(1)
      NSCursor.unhide()
    }
    captured = want
  }
  func lookAround(_ e: NSEvent) {
    guard g.playing, g.locked else { return }
    g.lookVertical(Float(e.deltaY))
    g.cam += Float(e.deltaX) * 0.007 * g.opts.lens.effective
    g.facing = g.cam
  }
  override var acceptsFirstResponder: Bool { true }
  override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
  override func keyDown(with e: NSEvent) {
    if g.mode == .rename {
      if e.modifierFlags.contains(.command) {
        if e.keyCode == 9 {
          g.editHero(NSPasteboard.general.string(forType: .string) ?? "")
        } else {
          super.keyDown(with: e)
        }
      } else if [UInt16(36), 53, 51, 76].contains(e.keyCode) {
        if !e.isARepeat || e.keyCode == 51 { g.key(e.keyCode) }
      } else if !e.modifierFlags.contains(.control) {
        g.editHero(e.characters ?? "")
      }
      hud.needsDisplay = true
      return
    }
    if e.modifierFlags.contains(.command) {
      super.keyDown(with: e)
      return
    }
    if !e.isARepeat {
      if g.mode == .map, e.modifierFlags.contains(.shift),
        let index = numberKeys.prefix(6).firstIndex(of: e.keyCode)
      {
        g.key(UInt16(200 + index))
      } else {
        g.key(e.keyCode == 18 && e.modifierFlags.contains(.option) ? 122 : e.keyCode)
      }
      hud.needsDisplay = true
    }
  }
  override func keyUp(with e: NSEvent) { g.key(e.keyCode, false) }
  override func flagsChanged(with e: NSEvent) {
    if e.keyCode == 59 || e.keyCode == 62 { g.key(e.keyCode, e.modifierFlags.contains(.control)) }
    if e.keyCode == 56 || e.keyCode == 60 { g.key(e.keyCode, e.modifierFlags.contains(.shift)) }
  }
  override func mouseDown(with e: NSEvent) {
    if g.playing && g.locked {
      g.shoot(true)
      return
    }
    let p = convert(e.locationInWindow, from: nil)
    if let k = hud.action(p) {
      g.key(k)
      g.key(k, false)
    } else {
      g.shoot(true)
    }
    hud.needsDisplay = true
  }
  override func mouseMoved(with e: NSEvent) {
    if g.locked && g.playing {
      lookAround(e)
    } else {
      hud.hover = convert(e.locationInWindow, from: nil)
    }
  }
  override func mouseDragged(with e: NSEvent) { lookAround(e) }
  override func mouseUp(with e: NSEvent) { g.shoot(false) }
  override func rightMouseDragged(with e: NSEvent) {
    if g.locked {
      lookAround(e)
      return
    }
    if g.playing {
      g.lookVertical(Float(e.deltaY))
      g.cam += Float(e.deltaX) * 0.009 * g.opts.lens.effective
      g.manual = 1.4
    }
  }
  override func layout() {
    super.layout()
    guard bounds.width > 0, bounds.height > 0 else { return }
    let s = min(window?.backingScaleFactor ?? 2, min(1920 / bounds.width, 1260 / bounds.height))
    let size = CGSize(width: round(bounds.width * s), height: round(bounds.height * s))
    if drawableSize != size { drawableSize = size }
  }
}
final class Controller: NSObject, NSApplicationDelegate, NSWindowDelegate, MTKViewDelegate {
  var window: NSWindow!, view: GameView!, hud: Overlay!, renderer: Renderer!, game: Arena!,
    audio: Audio?
  var last: Double = 0, frames = 0
  let verify = CommandLine.arguments.contains("--verify")
  func updateLanguage() {
    let root = NSMenu()
    let menu = NSMenu(title: "Kitsu")
    let sub = NSMenu(title: tr("Fereastră", "Window"))
    for m in [menu, sub] {
      let i = NSMenuItem()
      root.addItem(i)
      i.submenu = m
    }
    menu.addItem(
      withTitle: tr("Ascunde Kitsu", "Hide Kitsu"), action: #selector(NSApplication.hide(_:)),
      keyEquivalent: "h")
    menu.addItem(.separator())
    menu.addItem(
      withTitle: tr("Închide Kitsu", "Quit Kitsu"), action: #selector(NSApplication.terminate(_:)),
      keyEquivalent: "q"
    )
    sub.addItem(
      withTitle: tr("Minimizează", "Minimize"), action: #selector(NSWindow.miniaturize(_:)),
      keyEquivalent: "m")
    let full = sub.addItem(
      withTitle: tr("Ecran complet", "Full Screen"),
      action: #selector(NSWindow.toggleFullScreen(_:)),
      keyEquivalent: "f")
    full.keyEquivalentModifierMask = [.control, .command]
    sub.addItem(
      withTitle: tr("Închide", "Close"), action: #selector(NSWindow.performClose(_:)),
      keyEquivalent: "w")
    NSApp.mainMenu = root
    window?.title = tr("Kitsu 12.1  ·  Forja Tigrului", "Kitsu 12.1  ·  Tiger Forgery")
  }
  func applicationDidFinishLaunching(_ n: Notification) {
    if !verify { Language.read(.standard) }
    updateLanguage()
    let screen = NSScreen.main!.visibleFrame
    let width = floor(min(1500, screen.width * 0.965, (screen.height - 46) * 1.65))
    let rect = NSRect(x: 0, y: 0, width: width, height: width / 1.65)
    window = NSWindow(
      contentRect: rect, styleMask: [.titled, .resizable, .closable, .miniaturizable],
      backing: .buffered, defer: false)
    window.title = tr("Kitsu 12.1  ·  Forja Tigrului", "Kitsu 12.1  ·  Tiger Forgery")
    window.titlebarAppearsTransparent = true
    window.appearance = NSAppearance(named: .darkAqua)
    window.backgroundColor = ns(ink)
    window.contentMinSize = CGSize(width: 810, height: 500)
    window.contentAspectRatio = CGSize(width: 1.65, height: 1)
    window.isReleasedWhenClosed = false
    window.acceptsMouseMovedEvents = true
    window.collectionBehavior.insert(.fullScreenPrimary)
    do {
      guard let device = MTLCreateSystemDefaultDevice() else {
        throw NSError(domain: tr("Metal indisponibil", "Metal unavailable"), code: 1)
      }
      renderer = try Renderer(device)
      game = Arena()
      game.languageChanged = { [weak self] in
        guard let self else { return }
        if !self.verify { Language.write(.standard) }
        self.updateLanguage()
      }
      if !verify { try game.configureSlots(Profile.url.deletingLastPathComponent()) }
      audio = Audio()
      if !verify { game.play = { [weak self] effect in self?.audio?.play(effect) } }
      let content = NSView(frame: rect)
      content.wantsLayer = true
      view = GameView(frame: rect, device: device)
      view.autoResizeDrawable = false
      view.colorPixelFormat = .bgra8Unorm
      view.colorspace = CGColorSpace(name: CGColorSpace.sRGB)
      view.autoresizingMask = [.width, .height]
      view.preferredFramesPerSecond = 60
      hud = Overlay(frame: rect)
      hud.wantsLayer = true
      hud.layer?.isOpaque = false
      hud.autoresizingMask = [.width, .height]
      hud.game = game
      view.g = game
      view.hud = hud
      content.addSubview(view)
      content.addSubview(hud)
      window.contentView = content
      window.delegate = self
      window.center()
      window.makeFirstResponder(view)
      view.delegate = self
      if verify {
        window.orderBack(nil)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { self.check() }
      } else {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
      }
      view.needsLayout = true
    } catch {
      if verify {
        print(error)
        exit(1)
      }
      NSAlert(error: error).runModal()
      NSApp.terminate(nil)
    }
  }
  func windowDidResignKey(_ n: Notification) {
    if verify { return }
    view.syncMouse(false)
    if game.fighting { game.key(53) }
    game.clearInput()
    audio?.update(game, false)
    view.isPaused = true
    hud.needsDisplay = true
  }
  func windowDidBecomeKey(_ n: Notification) {
    last = 0
    view.isPaused = false
  }
  func applicationWillTerminate(_ note: Notification) {
    view?.syncMouse(false)
    if !verify && game?.digging.dirty == true {game.save()}
  }
  func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
  func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) { hud?.needsDisplay = true }
  func draw(in v: MTKView) {
    guard let out = v.currentDrawable else { return }
    let now = CACurrentMediaTime()
    let dt: Float = last == 0 ? 1 / 60 : Float(min(now - last, 0.075))
    last = now
    // Even substeps avoid tiny extra simulation ticks when display timing drifts.
    let steps = max(1, Int(ceil(dt * 60 - 0.05)))
    let step = dt / Float(steps)
    for _ in 0..<steps { game.tick(step) }
    if !verify {
      view.syncMouse(game.locked && game.playing && window.isKeyWindow)
      audio?.update(
        game,
        window.isKeyWindow && game.mode != .slots && (game.mode != .battle || game.power != nil))
    }
    let cmd = renderer.frame(out.texture, game)
    cmd.present(out)
    cmd.commit()
    hud.needsDisplay = true
    frames += 1
    let hz = game.fighting ? game.opts.frames : game.mode == .pause ? 12 : 30
    if v.preferredFramesPerSecond != hz { v.preferredFramesPerSecond = hz }
  }
}
let app = NSApplication.shared
if CommandLine.arguments.contains("--icon") {
  let icon = image(1024, 1024) { c in
    let a = Canvas(c: c)
    let bounds = Rect(x: 54, y: 54, width: 916, height: 916)
    c.addPath(CGPath(roundedRect: bounds, cornerWidth: 212, cornerHeight: 212, transform: nil))
    c.clip()
    a.gradient(bounds, [0x3d1431, 0xd53c22, 0xf49421])
    c.translateBy(x: 0, y: 1024)
    c.scaleBy(x: 1, y: -1)
    a.circle(512, 512, 391, gold, 19)
    a.circle(512, 512, 360, ink)
    a.star(512, 132, 44, ivory)
    a.foxMask(512, 549, 396)
  }
  png(icon, CommandLine.arguments.last!)
  exit(0)
}
let controller = Controller()
app.setActivationPolicy(controller.verify ? .accessory : .regular)
app.delegate = controller
app.run()
