import MetalKit
import simd

func look(_ eye: V3, _ f: V3) -> M4 {
  let right = normalize(cross(f, up))
  let vertical = cross(right, f)
  var view = M4(V4(right, 0), V4(vertical, 0), V4(-f, 0), V4.zero).transpose
  view.columns.3 = V4(-dot(eye, right), -dot(eye, vertical), dot(eye, f), 1)
  return view
}
struct Scene {
  var vp, shadow: M4
  var eye, sun, right, vertical, forward, player, options: V4
  var summitA: V4, summitB: V4, summitC: V4, environment: V4
  var fireSource = V4.zero, fireTarget = V4.zero
  var spellLight = V4.zero, impactLight = V4.zero
  init(_ g: Arena, _ aspect: Float) {
    let land = g.land
    let mountains = land.peaks
    let scale = V4(1, 1, 1, g.surface ? 1 : 0)
    summitA = mountains[0].vector * scale
    summitB = mountains[1].vector * scale
    summitC = mountains[2].vector * scale
    environment = V4(g.inCave ? -2 : g.surface ? Float(land.i) : -1, g.dawn ? 1 : 0, 0, 0)
    func ground(_ p: V2) -> Float {
      if g.inCave { return Jade.height(p) }
      return g.surface ? land.elevation(p) : World.height(p)
    }
    let floorHeight = ground(g.pos)
    let light = normalize(V3(-0.57, 0.92, -0.41))
    var ortho = M4(1)
    ortho.columns.0.x = 1 / 28
    ortho.columns.1.y = 1 / 28
    ortho.columns.2.z = -1 / 80
    shadow = ortho * look(xyz(g.pos, floorHeight) + light * 40, -light)
    // Anchor the shadow camera to whole texels so edges don't crawl during movement.
    shadow.columns.3.x = (shadow.columns.3.x * 1024).rounded() / 1024
    shadow.columns.3.y = (shadow.columns.3.y * 1024).rounded() / 1024
    let f = xyz(dir(g.cam))
    let lens = g.opts.lens
    let rush = 2.2 * g.burstPose + 4 * g.dragon.wings.dive + 1.3 * g.motion.crouch
    let h: Float = tan((Float(lens.field) + rush) * pi / 360)
    let visual = g.opts
    let time = visual.sky == 3 ? (g.t / 90).truncatingRemainder(dividingBy: 4) : Float(visual.sky)
    let twilight: Float = g.challenge ? 0 : 1 - min(abs(time - 1), abs(time - 3), 1)
    let night: Float = g.challenge ? 0 : max(0, 1 - abs(time - 2))
    options = V4(visual.vibrant ? 1 : 0, twilight, night, g.t)
    let jitter = visual.shake ? sin(g.t * 92) * g.damage * 0.14 : 0
    let boss = g.apex || g.expedition?.fighting == true
    let guardian = g.surface ? g.guardianView : 0
    let close: Float = lens.chase ? g.nearCombat : 0
    let zoom = Float(lens.zoom) / 100
    func blendView(_ normal: Float, _ wide: Float) -> Float { normal + (wide - normal) * guardian }
    var height = blendView(boss ? 8.6 : g.challenge ? 7.55 : 4.15 + 3 * close, 8.25) * zoom
    var distance = blendView(boss ? 13.3 : g.challenge ? 10.1 : 7.1 - 0.96 * close, 14.7) * zoom
    var pitch = blendView(boss ? 0.33 : g.challenge ? 0.32 : 0.283 + 0.51 * close, 0.297)
    let mining=g.digging.focus
    distance-=4.02*mining*zoom
    height-=1.03*mining*zoom
    pitch+=0.07*mining
    if visual.shake {height+=0.064*mining*sin(49*g.digging.impact)*g.digging.impact*4}
    let alpha = easeStroke(g.dragon.size)
    let humanoid = g.dragon.form == .hybrid
    // Keep the landing circle in view as the dragon rises above it.
    let slam = g.dragon.slam
    let lift = g.dragonLift - (slam?.windup ?? 0) * (humanoid ? 4 : 6)
      + g.motion.height * 0.61 - 0.32 * g.motion.crouch - 0.085 * g.motion.compression
    let flying = g.dragon.wings
    let climbAngle = flying.pitch * 0.91 * flying.air * (g.dragon.diving ? 0 : 1)
    let followLift = min(lift,7)
    let pullback = slam.map { min(1, $0.age * 5, (0.65 - $0.after) * 2.5) } ?? 0
    let impact = max(0, 1 - abs(slam?.after ?? 1) * 4)
    let toss = g.dragon.grab?.lift ?? 0
    let breath = clamp(min(2.82 - g.dragon.beam, g.dragon.beam) / 0.48, 0, 1)
    let shoulder = breath * breath * (3 - 2 * breath)
    let side = 3.92*mining*zoom + shoulder * (4.5 + alpha * (humanoid ? 5.5 : 11))
    let wide = max(alpha, min(1, lift / 7), min(1, toss / 9))
    height +=
      ((humanoid ? 9.8 : 15.6) * zoom - height) * alpha + followLift * 0.19 + toss * 0.13 + shoulder * 2
    distance +=
      ((humanoid ? 15.8 : 22) * zoom - distance) * alpha + (1 - alpha)
      * min(6, followLift * 0.65 + toss * 0.44)
    distance += pullback * 4.5 + flying.dive * alpha * 2.8
    height += pullback * 2.6
    if visual.shake { height += sin(g.t * 62) * 0.29 * impact }
    pitch +=
      (0.46 - pitch) * wide - (humanoid ? 0.12 * alpha : 0) + followLift * 0.016 - toss
      * (0.031 - 0.017 * alpha) - shoulder * alpha
      * 0.09
    // Orbit the point between the shoulders as the ground slopes up or down.
    let ahead = xz(f) * 7
    let grade = g.surface ? (land.elevation(g.pos + ahead) - land.elevation(g.pos - ahead)) / 14 : 0
    let blend = clamp((abs(grade) - 0.10) / 0.31, 0, 1)
    let gradeTurn = clamp(atan(grade) * blend * 0.94, -0.58, 0.79) * (1 - 0.79 * wide)
    let turn = clamp(gradeTurn + climbAngle, -0.78, 0.86)
    let radius = hypot(distance, height - 1.45)
    let angle = min(1.37,atan2(height - 1.45, distance) - turn)
    let offset = g.clearView(-xz(f), radius * cos(angle))
    let behind = g.pos - xz(f) * offset + xz(cross(f, up)) * side
    let minEye: Float = g.surface || g.inCave ? ground(behind) + 1.64 : floorHeight + 0.73
    let desired = 1.45 + radius * sin(angle)
    let eyeHeight = max(minEye, floorHeight + desired + lift)
    let rise = atan2(eyeHeight - floorHeight - lift - 1.45, offset) - angle
    let p = xyz(g.pos, eyeHeight + jitter) - f * offset + cross(f, up) * (jitter + side)
    let slope = atan(pitch) - turn + rise + flying.dive * alpha * 0.052 - (g.inCave ? 0.095 : 0)
    let tilt = Float(lens.tilt) * pi / 180
    let lensAim = normalize(f - cross(f, up) * (side / (distance + 13 - mining*11.86)))
    let d = normalize(
      lensAim - up * tan(clamp(slope + tilt + (visual.shake ? g.damage * 0.025 : 0), -0.95, 1.4)))
    let r = normalize(cross(d, up))
    let near: Float = 0.08 + min(0.55, g.dragonLift*0.0015)
    let far: Float = g.surface ? 2900 : 315
    let z = far / (near - far)
    let proj = M4(
      V4(1 / (h * aspect), 0, 0, 0), V4(0, 1 / h, 0, 0), V4(0, 0, z, -1), V4(0, 0, z * near, 0))
    vp = proj * look(p, d)
    eye = V4(p, 1)
    sun = V4(light, visual.detailedMeshes ? 1 : 0)
    right = V4(r * h * aspect, 0)
    vertical = V4(cross(r, d) * h, 0)
    forward = V4(d, 0)
    if g.dragon.beam > 0 {
      let a = g.muzzle
      let b = g.beamEnd
      let h1 = ground(xz(a))
      let h2 = ground(xz(b))
      fireSource = V4(a + up * h1, shoulder)
      fireTarget = V4(b + up * h2, g.dragon.fire ? 1 : 0)
    }
    if let rain = g.dragon.shower {
      let last = max(0, rain.landed - 1)
      let time = rain.age - rain.impact(last)
      let energy = time < 0 ? 0 : exp(-time * 6) * (last == rain.form.showerWaves ? 1.65 : 0.74)
      spellLight = V4(
        xyz(rain.center, 3 + (ground(rain.center))),
        energy)
    }
    if let slam = g.dragon.slam, slam.impacted {
      impactLight = V4(
        xyz(slam.land, 2 + (ground(slam.land))),
        1.85 * exp(-slam.after * 6))
    }
    player = V4(xyz(g.pos, g.bodyLift), g.realm.map { Float($0.i + 3) } ?? (g.challenge ? 2 : 1))
  }
  func screen(_ p: V3) -> V2? {
    let z = environment.x == -2 ? Jade.height(xz(p)) : Domain(rawValue: Int(environment.x))?.elevation(xz(p)) ?? World.height(xz(p))
    let clip = vp * V4(p + up * z, 1)
    guard clip.w > 0.3 else { return nil }
    return V2(clip.x, -clip.y) / clip.w * 0.5 + V2(repeating: 0.5)
  }
}
func resource(_ name: String) -> URL { Bundle.main.resourceURL!.appendingPathComponent(name) }
final class Renderer {
  let device: MTLDevice, queue: MTLCommandQueue
  let main, shadow, sky, finish: MTLRenderPipelineState
  let highlights, blur: MTLRenderPipelineState
  let depth: MTLDepthStencilState
  var staticCount: Int { village.count }
  let village: LandscapeBuffer
  private var islands = [Int: LandscapeBuffer]()
  private var recent = [Int]()
  private(set) var visibleCount = 0, shadowCount = 0
  // Keep a small LRU so visiting all realms in both detail modes has bounded cost.
  func landscape(_ g: Arena) -> LandscapeBuffer {
    let detailed = g.opts.detailedMeshes
    if g.challenge || (g.surface && g.land == .kitsu && !detailed) { return village }
    let key = (g.inCave ? 20 : g.realm.map { 10 + $0.i } ?? g.land.i) + (detailed ? 100 : 0)
    recent.removeAll { $0 == key }
    recent.append(key)
    if let mesh = islands[key] { return mesh }
    if recent.count > 3 { islands.removeValue(forKey: recent.removeFirst()) }
    let mesh: Mesh
    if g.inCave { mesh = Mesh.geode(detailed) }
    else if let island = g.realm {
      mesh = Mesh.realmMesh(island, detailed: detailed)
    } else if g.land == .kitsu {
      mesh = Mesh.island(detailed: detailed)
    } else {
      mesh = Mesh.overworld(g.land, detailed: detailed)
    }
    let ground = LandscapeBuffer(mesh, g.surface ? g.land : nil, device: device, cave: g.inCave)
    islands[key] = ground
    return ground
  }
  var dynamic = Mesh(), buffers = [MTLBuffer](), index = 0
  let limit = DispatchSemaphore(value: 3)
  var depthMap, msaa, scene, zbuf, bloomA, bloomB: MTLTexture!
  init(_ device: MTLDevice) throws {
    self.device = device
    queue = device.makeCommandQueue()!
    let source = try String(contentsOf: resource("Kitsu.metal"), encoding: .utf8)
    let compile = MTLCompileOptions()
    #if arch(x86_64)
    compile.preprocessorMacros = ["KITSU_FIXED": NSNumber(value: 1)]
    #endif
    let library = try device.makeLibrary(source: source, options: compile)
    func pipe(_ v: String, _ f: String?, _ samples: Int, _ format: MTLPixelFormat, _ z: Bool = true)
      throws -> MTLRenderPipelineState
    {
      let desc = MTLRenderPipelineDescriptor()
      desc.vertexFunction = library.makeFunction(name: v)!
      if let f { desc.fragmentFunction = library.makeFunction(name: f)! }
      desc.colorAttachments[0].pixelFormat = format
      desc.depthAttachmentPixelFormat = z ? .depth32Float : .invalid
      desc.rasterSampleCount = samples
      return try device.makeRenderPipelineState(descriptor: desc)
    }
    highlights = try pipe("screen", "highlights", 1, .rgba16Float, false)
    blur = try pipe("screen", "blur", 1, .rgba16Float, false)
    main = try pipe("geom", "shade", 4, .rgba16Float)
    sky = try pipe("screen", "sky", 4, .rgba16Float)
    shadow = try pipe("shadow", nil, 1, .invalid)
    finish = try pipe("screen", "post", 1, .bgra8Unorm, false)
    let ds = MTLDepthStencilDescriptor()
    ds.depthCompareFunction = .lessEqual
    ds.isDepthWriteEnabled = true
    depth = device.makeDepthStencilState(descriptor: ds)!
    precondition(MemoryLayout<Vertex>.stride == 32)
    village = LandscapeBuffer(Mesh.island(), .kitsu, device: device)
    for _ in 0..<3 {
      buffers.append(device.makeBuffer(length: 4 * 1024 * 1024, options: .storageModeShared)!)
    }
    depthMap = texture(2048, 2048, .depth32Float)
  }
  func texture(_ w: Int, _ h: Int, _ format: MTLPixelFormat, _ multi: Bool = false) -> MTLTexture {
    let td = MTLTextureDescriptor.texture2DDescriptor(
      pixelFormat: format, width: w, height: h, mipmapped: false)
    #if targetEnvironment(simulator) || arch(x86_64)
    td.storageMode = .private
    #else
    td.storageMode = multi ? .memoryless : .private
    #endif
    td.usage = multi ? .renderTarget : [.renderTarget, .shaderRead]
    if multi {
      td.textureType = .type2DMultisample
      td.sampleCount = 4
    }
    return device.makeTexture(descriptor: td)!
  }
  func frame(_ output: MTLTexture, _ g: Arena) -> MTLCommandBuffer {
    // Full-screen illustrated pages cover the entire Metal view.
    if [
      .slots, .map, .shop, .settings, .journal, .secret, .market, .realms, .rename, .armor, .abyss,
      .merchant, .camera, .contracts, .awaken, .worlds, .workshop,
    ].contains(
      g.mode)
    {
      let cmd = queue.makeCommandBuffer()!
      let pass = MTLRenderPassDescriptor()
      pass.colorAttachments[0].texture = output
      pass.colorAttachments[0].loadAction = .clear
      pass.colorAttachments[0].storeAction = .store
      pass.colorAttachments[0].clearColor = MTLClearColorMake(0.07, 0.09, 0.18, 1)
      cmd.makeRenderCommandEncoder(descriptor: pass)!.endEncoding()
      return cmd
    }
    let w = output.width
    let h = output.height
    if scene?.width != w || scene?.height != h {
      scene = texture(w, h, .rgba16Float)
      bloomA = texture(max(1, w / 4), max(1, h / 4), .rgba16Float)
      bloomB = texture(max(1, w / 4), max(1, h / 4), .rgba16Float)
      msaa = texture(w, h, .rgba16Float, true)
      zbuf = texture(w, h, .depth32Float, true)
    }
    limit.wait()
    let cmd = queue.makeCommandBuffer()!
    cmd.addCompletedHandler { [limit] _ in limit.signal() }
    var s = Scene(g, Float(w) / Float(h))
    dynamic.detailed = g.opts.detailedMeshes
    dynamic.dynamic(g)
    s.environment.z = Float(dynamic.dragonVertices)
    s.environment.w = g.dragon.size
    let bytes = dynamic.vertices.count * MemoryLayout<Vertex>.stride
    index = (index + 1) % 3
    if buffers[index].length < bytes {
      buffers[index] = device.makeBuffer(length: bytes * 2, options: .storageModeShared)!
    }
    let stream = buffers[index]
    dynamic.vertices.withUnsafeBytes {
      stream.contents().copyMemory(from: $0.baseAddress!, byteCount: bytes)
    }
    let ground = landscape(g)
    func draw(_ enc: MTLRenderCommandEncoder, sunPass: Bool) {
      enc.setDepthStencilState(depth)
      enc.setVertexBytes(&s, length: MemoryLayout<Scene>.stride, index: 1)
      let count = g.challenge ? 0 : ground.draw(enc, matrix: sunPass ? s.shadow : s.vp)
      if sunPass { shadowCount = count } else { visibleCount = count }
      enc.setVertexBuffer(stream, offset: 0, index: 0)
      // Keep equipment and the character visible while clipping foreground scenery.
      enc.drawPrimitives(
        type: .triangle, vertexStart: 0, vertexCount: dynamic.vertices.count,
        instanceCount: 1, baseInstance: 1)
      if !sunPass {
        enc.setRenderPipelineState(sky)
        enc.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
      }
      enc.endEncoding()
    }
    let a = MTLRenderPassDescriptor()
    a.depthAttachment.texture = depthMap
    a.depthAttachment.loadAction = .clear
    a.depthAttachment.storeAction = .store
    let sun = cmd.makeRenderCommandEncoder(descriptor: a)!
    sun.setRenderPipelineState(shadow)
    sun.setDepthBias(0.00012, slopeScale: 1.18, clamp: 0.003)
    draw(sun, sunPass: true)
    let b = MTLRenderPassDescriptor()
    b.depthAttachment.texture = zbuf
    b.depthAttachment.loadAction = .clear
    b.depthAttachment.storeAction = .dontCare
    let ms = b.colorAttachments[0]!
    ms.texture = msaa
    ms.loadAction = .dontCare
    ms.resolveTexture = scene
    ms.storeAction = .multisampleResolve
    let paint = cmd.makeRenderCommandEncoder(descriptor: b)!
    paint.setFragmentBytes(&s, length: MemoryLayout<Scene>.stride, index: 1)
    paint.setRenderPipelineState(main)
    paint.setFragmentTexture(depthMap, index: 0)
    draw(paint, sunPass: false)
    // Isolate bright details once at quarter resolution, then blur in two axes.
    func glowPass(
      _ pipeline: MTLRenderPipelineState, _ source: MTLTexture, _ destination: MTLTexture,
      _ axis: V2
    ) {
      let pass = MTLRenderPassDescriptor()
      pass.colorAttachments[0].texture = destination
      pass.colorAttachments[0].loadAction = .dontCare
      pass.colorAttachments[0].storeAction = .store
      let glow = cmd.makeRenderCommandEncoder(descriptor: pass)!
      glow.setRenderPipelineState(pipeline)
      glow.setFragmentTexture(source, index: 0)
      var vector = axis
      glow.setFragmentBytes(&vector, length: MemoryLayout<V2>.stride, index: 0)
      glow.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
      glow.endEncoding()
    }
    glowPass(highlights, scene, bloomA, V2(1 / Float(w), 1 / Float(h)))
    glowPass(blur, bloomA, bloomB, V2(1 / Float(bloomA.width), 0))
    glowPass(blur, bloomB, bloomA, V2(0, 1 / Float(bloomA.height)))
    let c = MTLRenderPassDescriptor()
    c.colorAttachments[0].texture = output
    c.colorAttachments[0].loadAction = .dontCare
    c.colorAttachments[0].storeAction = .store
    let post = cmd.makeRenderCommandEncoder(descriptor: c)!
    post.setRenderPipelineState(finish)
    post.setFragmentTexture(scene, index: 0)
    post.setFragmentTexture(bloomA, index: 1)
    post.setFragmentBytes(&s, length: MemoryLayout<Scene>.stride, index: 1)
    post.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
    post.endEncoding()
    return cmd
  }
}
