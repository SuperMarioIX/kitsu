import Foundation
import KitsuNative

// All engine entry points run on the GLSurfaceView thread, including lifecycle events.
private var engine: Pocket?
private var loaded = -1
private var moving = Mesh()

@_cdecl("gameStart")
func gameStart(_ path: UnsafePointer<CChar>, _ incoming: UnsafePointer<CChar>?) -> Int32 {
  do {
    precondition(MemoryLayout<Vertex>.stride == 32 && MemoryLayout<Scene>.stride == 368)
    loaded = -1
    if engine == nil {
      let game = try Pocket(folder: URL(fileURLWithPath: String(cString: path), isDirectory: true))
      game.g.play = { kAudio(Int32($0.rawValue), 0.30) }
      engine = game
      if let incoming, let files = game.g.files {
        let inbox = URL(fileURLWithPath: String(cString: incoming), isDirectory: true)
        do {
          if let slot = try files.receiveSave(from: inbox) {
            game.g.openSlots()
            game.g.selection = slot
            return Int32(slot + 2)
          }
        } catch GameFiles.ImportError.full { return -2 }
          catch { return -1 }
      }
    }
    return 1
  } catch { return 0 }
}

@_cdecl("gameResize")
func gameResize(_ w: Int32, _ h: Int32) { engine?.size(D(w), D(h)) }
@_cdecl("gameInsets")
func gameInsets(_ left: Float, _ right: Float) {
  engine?.setCutout(left: D(left), right: D(right))
}
@_cdecl("gameSuspend")
func gameSuspend() { engine?.suspend() }
@_cdecl("gameBack")
func gameBack() { engine?.back() }
@_cdecl("gameTouch")
func gameTouch(_ phase: Int32, _ id: Int32, _ x: Float, _ y: Float) {
  engine?.event(Int(phase), Int(id), D(x), D(y))
}
private func scenery(_ g: Arena) {
  let detailed = g.opts.detailedMeshes
  let key = (g.inCave ? 20 : g.realm.map { 10 + $0.i } ?? g.land.i) + (detailed ? 100 : 0)
  if g.challenge || loaded == key { return }
  kWorld(nil, 0)
  var world: Mesh
  if g.inCave {
    world = Mesh.geode(detailed)
  } else if let realm = g.realm {
    world = Mesh.realmMesh(realm, detailed: detailed)
  } else if g.land == .kitsu {
    world = Mesh.island(detailed: detailed)
  } else {
    world = Mesh.overworld(g.land, detailed: detailed)
  }
  let domain: Domain? = g.surface ? g.land : nil
  // Most corners recur across adjacent triangles or stacked building pieces.
  // Cache only exact horizontal positions and discard the cache on world change.
  var heights = [(point: V2, height: Float)](
    repeating: (V2(repeating: .infinity), 0), count: 4096)
  for i in world.vertices.indices where world.vertices[i].surface.w != 11 {
    let p = xz(world.vertices[i].p)
    let hash = (p.x.bitPattern &* 0x9e3779b1) ^ (p.y.bitPattern &* 0x85ebca6b)
    let key = Int(hash >> 20)
    if heights[key].point != p {
      heights[key] = (p, g.inCave ? Jade.height(p) : domain?.elevation(p) ?? World.height(p))
    }
    world.vertices[i].p.y += heights[key].height
  }
  let count = Int32(world.vertices.count)
  _ = world.vertices.withUnsafeBytes { kWorld($0.baseAddress, count) }
  loaded = key
}
@_cdecl("gameFrame")
func gameFrame(_ time: Double) -> Int32 {
  guard let game = engine else { return 15 }
  game.frame(time)
  let g = game.g
  kAudio(-1, game.music)
  switch g.mode {
  case .slots, .map, .shop, .settings, .journal, .secret, .market, .realms, .rename, .armor, .abyss,
    .merchant, .camera, .contracts, .awaken, .worlds, .workshop:
    break
  default:
    scenery(g)
    var s = Scene(g, Float(game.layout.w / game.layout.h))
    moving.detailed = g.opts.detailedMeshes
    moving.dynamic(g)
    s.environment.z = Float(moving.dragonVertices)
    s.environment.w = g.dragon.size
    let count = Int32(moving.vertices.count)
    _ = moving.vertices.withUnsafeBytes {
      kRender(&s, $0.baseAddress, nil, count, g.challenge ? 1 : 0)
    }
  }
  return g.playing && !game.sheet ? Int32(g.opts.frames) : 30
}
@_cdecl("gamePaint")
func gamePaint() { engine?.paint(CGContext()) }
