import AVFoundation
import MetalKit
import UIKit

@main
final class App: UIResponder, UIApplicationDelegate {
  func application(
    _ app: UIApplication, configurationForConnecting session: UISceneSession,
    options: UIScene.ConnectionOptions
  ) -> UISceneConfiguration {
    let cfg = UISceneConfiguration(name: nil, sessionRole: session.role)
    cfg.delegateClass = GameScene.self
    return cfg
  }
}

final class GameScene: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?
  let game = GameController()
  func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions
  ) {
    guard let scene = scene as? UIWindowScene else { return }
    let win = UIWindow(windowScene: scene)
    win.rootViewController = game
    win.makeKeyAndVisible()
    window = win
  }
  func sceneWillResignActive(_ scene: UIScene) { game.suspend() }
  func sceneDidBecomeActive(_ scene: UIScene) { game.screen?.isPaused = false }
  func sceneDidDisconnect(_ scene: UIScene) { game.suspend() }
}

final class TouchView: UIView {
  let pocket: Pocket
  init(_ engine: Pocket) {
    pocket = engine
    super.init(frame: .zero)
    isMultipleTouchEnabled = true
    isOpaque = false
    backgroundColor = .clear
    contentMode = .redraw
  }
  required init?(coder: NSCoder) { nil }
  override func draw(_ rect: CGRect) {
    guard let c = UIGraphicsGetCurrentContext() else { return }
    c.translateBy(x: 0, y: bounds.height)
    c.scaleBy(x: 1, y: -1)
    pocket.paint(c)
  }
  func route(_ touches: Set<UITouch>, _ phase: Int) {
    for t in touches {
      let p = t.location(in: self)
      pocket.event(phase, Int(bitPattern: ObjectIdentifier(t)), p.x, p.y)
    }
  }
  override func touchesBegan(_ t: Set<UITouch>, with e: UIEvent?) { route(t, 0) }
  override func touchesMoved(_ t: Set<UITouch>, with e: UIEvent?) { route(t, 1) }
  override func touchesEnded(_ t: Set<UITouch>, with e: UIEvent?) { route(t, 2) }
  override func touchesCancelled(_ t: Set<UITouch>, with e: UIEvent?) { route(t, 3) }
}

final class GameController: UIViewController, MTKViewDelegate {
  var screen: MTKView?
  private var overlay: TouchView?
  private var renderer: Renderer?
  private var audio: Audio?
  override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }
  override var prefersStatusBarHidden: Bool { true }
  override var prefersHomeIndicatorAutoHidden: Bool { true }
  override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .all }
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = UIColor(red: 0.06, green: 0.09, blue: 0.17, alpha: 1)
    do {
      guard let device = MTLCreateSystemDefaultDevice() else { throw NoGPU() }
      let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
      let game = try Pocket(folder: dir)
      let surface = MTKView(frame: .zero, device: device)
      surface.autoResizeDrawable = false
      surface.preferredFramesPerSecond = 30
      let touch = TouchView(game)
      let audio = Audio()
      self.audio = audio
      game.g.play = { [weak audio] in audio?.play($0) }
      renderer = try Renderer(device)
      screen = surface
      overlay = touch
      view.addSubview(surface)
      view.addSubview(touch)
      surface.delegate = self
      #if targetEnvironment(simulator)
        if CommandLine.arguments.contains("--touch-demo") {
          DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            let rect = game.layout.slotCard(0)
            let s = game.layout.scale
            game.event(0, 1, rect.midX * s, rect.midY * s)
            game.event(2, 1, rect.midX * s, rect.midY * s)
          }
        }
      #endif
    } catch {
      let label = UILabel(frame: view.bounds.insetBy(dx: 40, dy: 40))
      label.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      label.textColor = .white
      label.numberOfLines = 0
      label.text = "Kitsu\n\(error)"
      view.addSubview(label)
      NSLog("Kitsu failed to start %@", String(describing: error))
    }
  }
  struct NoGPU: Error {}
  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    guard let screen, let overlay else { return }
    let frame = view.safeAreaLayoutGuide.layoutFrame
    guard frame.width > 0 && frame.height > 0 else { return }
    screen.frame = frame
    overlay.frame = frame
    overlay.pocket.size(frame.width, frame.height)
    let factor = min(view.window?.screen.scale ?? 2, 1550 / frame.width, 925 / frame.height)
    screen.drawableSize = CGSize(
      width: (frame.width * factor).rounded(), height: (frame.height * factor).rounded())
  }
  func suspend() {
    screen?.isPaused = true
    if let game = overlay?.pocket {
      game.suspend()
      audio?.update(game.g, false)
    }
  }
  func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}
  func draw(in view: MTKView) {
    guard let renderer, let overlay, let drawable = view.currentDrawable else { return }
    let game = overlay.pocket
    game.frame(CACurrentMediaTime())
    let fps = game.g.playing && !game.sheet ? game.g.opts.frames : 30
    if view.preferredFramesPerSecond != fps { view.preferredFramesPerSecond = fps }
    audio?.update(game.g, game.music > 0)
    let commands = renderer.frame(drawable.texture, game.g)
    commands.present(drawable)
    commands.commit()
    overlay.setNeedsDisplay()
  }
}
