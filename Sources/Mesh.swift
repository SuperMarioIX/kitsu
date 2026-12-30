import Foundation
import simd

// The Metal vertex is still 32 bytes. Half precision color frees space for
// world-space shading normals and a surface tag without a larger vertex stream.
#if KITSU_PC || arch(x86_64)
// Swift's Float16 SIMD conformance differs between x86 toolchains. Fixed-point
// attributes retain the 32-byte vertex stride and exactly encode material IDs.
struct Half4 {
  private var bits: SIMD4<Int16>
  init(_ value: V4) {
    let scaled = value * 2048
    let lower = scaled.replacing(with: V4(repeating: -32768), where: scaled .< -32768)
    let bounded = lower.replacing(with: V4(repeating: 32767), where: lower .> 32767)
    bits = SIMD4<Int16>(bounded.rounded(.toNearestOrEven))
  }
  var x: Float { Float(bits.x) / 2048 }
  var y: Float { Float(bits.y) / 2048 }
  var z: Float { Float(bits.z) / 2048 }
  var w: Float { Float(bits.w) / 2048 }
}
#else
typealias Half4 = SIMD4<Float16>
#endif
struct Vertex {
  private var position: V4
  var p: V3 {
    get { V3(position.x, position.y, position.z) }
    set { position = V4(newValue, position.w) }
  }
  var tint: Half4
  var surface: Half4
  init(p: V3, tint: Half4, surface: Half4) {
    // Keep the local height in w for camera clipping after terrain displacement.
    position = V4(p, p.y)
    self.tint = tint
    self.surface = surface
  }
  // Dynamic meshes have their local height in p.y, freeing the fourth component
  // for two 12-bit texture coordinates. Preserve them when animating the mesh.
  mutating func texture(_ u: Float, _ v: Float) {
    let x = clamp((u*128+2048).rounded(),0,4095)
    let y = clamp((v*128+2048).rounded(),0,4095)
    position.w = x + 4096*y
  }
  mutating func rotateNormal(_ q: simd_quatf) {
    let n = q.act(V3(Float(surface.x), Float(surface.y), Float(surface.z)))
    surface = Half4(V4(n, Float(surface.w)))
  }
}

private enum Geometry {
  static let circles: [[V2]] = (0...32).map { count in
    (0...count).map { index -> V2 in
      let angle = Float(index) * tau / Float(max(1, count))
      return V2(cos(angle), sin(angle))
    }
  }
  // Build each unit sphere once. Scale positions and inverse-scale the normals
  // when reusing it for heads, armor, foliage and ellipsoidal joints.
  static func sphere(_ slices: Int, _ bands: Int) -> [V3] {
    var points = [V3]()
    for row in 0..<bands {
      func point(_ j: Int, _ i: Int) -> V3 {
        let latitude = pi * (Float(j) / Float(bands) - 0.5)
        let v = circles[slices][i] * cos(latitude)
        return V3(v.x, sin(latitude), v.y)
      }
      for i in 0..<slices {
        let a = point(row, i)
        let b = point(row, i + 1)
        let c = point(row + 1, i + 1)
        let d = point(row + 1, i)
        if row > 0 { points.append(contentsOf: [a, b, c]) }
        if row < bands - 1 { points.append(contentsOf: [a, c, d]) }
      }
    }
    return points
  }
  static let small = sphere(8, 4)
  static let medium = sphere(11, 6)
  static let large = sphere(20, 12)
  static let portrait = sphere(28, 17)
}

struct Mesh {
  var vertices = [Vertex]()
  var dragonVertices = 0
  #if KITSU_PC
  // Stable entity ranges let the PC renderer match animated vertices across frames.
  var actorRanges = [Int: Range<Int>]()
  #endif
  var detailed = false, scenery = false
  var material: Float = 0
  func direction(_ v: V3) -> V3 { right * v.x + up * v.y + forward * v.z }
  func vertex(_ p: V3, _ col: Half4, _ n: V3 = .zero) -> Vertex {
    var v = Vertex(p: point(p), tint: col, surface: Half4(V4(direction(n), material)))
    if material == 5 { v.texture(p.z+0.54*p.x, p.y-0.36*p.x) }
    if material == 6 { v.texture(p.x+0.57*p.z, p.y+0.29*p.z) }
    return v
  }
  var center = V3.zero, right = V3(1, 0, 0), forward = V3(0, 0, 1), scale: Float = 1
  var tint = V3(repeating: 1), flash: Float = 0
  mutating func pose(_ c: V3 = .zero, _ a: Float = pi, _ s: Float = 1) {
    center = c
    right = xyz(dir(a - pi / 2))
    forward = xyz(dir(a))
    scale = s
    tint = V3(repeating: 1)
    flash = 0
  }
  func point(_ p: V3) -> V3 { center + (right * p.x + up * p.y + forward * p.z) * scale }
  func color(_ c: Int, _ glow: Float) -> V4 { V4(rgb(c) * tint + V3(repeating: flash), glow) }
  mutating func tri(_ a: V3, _ b: V3, _ c: V3, _ n: Int, _ glow: Float = 0) {
    let col = Half4(color(n, glow))
    vertices.append(vertex(a, col))
    vertices.append(vertex(b, col))
    vertices.append(vertex(c, col))
  }
  mutating func quad(_ a: V3, _ b: V3, _ c: V3, _ d: V3, _ n: Int, _ glow: Float = 0) {
    tri(a, b, c, n, glow)
    tri(a, c, d, n, glow)
  }
  mutating func box(_ p: V3, _ sizes: V3, _ n: Int, _ glow: Float = 0, _ angle: Float = 0) {
    let x = V3(cos(angle), sin(angle), 0) * sizes.x * 0.5
    let y = V3(-sin(angle), cos(angle), 0) * sizes.y * 0.5
    let z = V3(0, 0, sizes.z * 0.5)
    // Narrow bevels catch the light along shields, armor, beams and shop trim.
    let edge = min(sizes.x, sizes.y, sizes.z)
    if detailed && edge > (scenery ? 0.16 : 0.05) && glow < 0.95 {
      let axes = [x, y, z]
      let bevel = min(scenery ? Float(0.085) : 0.036, edge * 0.16)
      let inset = axes.map { $0 - normalize($0) * bevel }
      for i in 0..<3 {
        let j = (i + 1) % 3
        let k = (i + 2) % 3
        let u = inset[j]
        let v = inset[k]
        for s: Float in [-1, 1] {
          let base = p + axes[i] * s
          quad(base - u - v, base + u - v, base + u + v, base - u + v, n, glow)
          for d: Float in [-1, 1] {
            let a = base + u * d
            let b = p + inset[i] * s + axes[j] * d
            quad(a - v, b - v, b + v, a + v, n, glow)
            if i == 0 {
              for e: Float in [-1, 1] {
                let c = p + inset[i] * s + u * d + axes[k] * e
                tri(a + v * e, b + v * e, c, n, glow)
              }
            }
          }
        }
      }
      return
    }
    let corners = [p - x - y, p + x - y, p + x + y, p - x + y]
    for i in 0..<4 {
      let a = corners[i]
      let b = corners[(i + 1) % 4]
      quad(a - z, a + z, b + z, b - z, n, glow)
    }
    for d: Float in [-1, 1] {
      quad(corners[0] + z * d, corners[1] + z * d, corners[2] + z * d, corners[3] + z * d, n, glow)
    }
  }
  mutating func rod(
    _ a: V3, _ b: V3, _ r: Float, _ end: Float, _ n: Int, _ sides: Int = 7, _ glow: Float = 0
  ) {
    if length_squared(b - a) < 0.000001 { return }
    let v = normalize(b - a)
    let u = normalize(cross(v, abs(v.y) > 0.95 ? V3(0, 0, 1) : up))
    let w = cross(v, u)
    let hero = material == 5 || material == 6
    let curved = (sides >= 6 || (hero && sides >= 5)) && sides <= 24 && glow < 1
    let dense = curved && detailed && max(r, end) * scale > (scenery ? 0.24 : 0.08)
    let count = dense ? max(sides, scenery ? 12 : hero ? 20 : 14) : sides
    let circle = count <= 32 ? Geometry.circles[count] : nil
    let col = Half4(color(n, glow))
    let taper = curved ? v * ((r - end) / length(b - a)) : .zero
    var m = u
    for i in 1...count {
      let axis: V2
      if let circle {
        axis = circle[i]
      } else {
        let t = Float(i) * tau / Float(count)
        axis = V2(cos(t), sin(t))
      }
      let l = u * axis.x + w * axis.y
      let a1 = a + m * r
      let a2 = a + l * r
      let b1 = b + m * end
      let b2 = b + l * end
      let n1 = curved ? m + taper : .zero
      let n2 = curved ? l + taper : .zero
      if r > 0 {
        vertices.append(vertex(a1, col))
        vertices.append(vertex(a, col))
        vertices.append(vertex(a2, col))
        vertices.append(vertex(a1, col, n1))
        vertices.append(vertex(a2, col, n2))
        vertices.append(vertex(b1, col, n1))
      }
      if end > 0 {
        vertices.append(vertex(b1, col))
        vertices.append(vertex(b2, col))
        vertices.append(vertex(b, col))
        vertices.append(vertex(b1, col, n1))
        vertices.append(vertex(b2, col, n2))
        vertices.append(vertex(a2, col, n2))
      }
      m = l
    }
  }
  mutating func post(
    _ p: V3, _ h: Float, _ r: Float, _ e: Float, _ n: Int, _ sides: Int = 8, _ glow: Float = 0
  ) {
    rod(p, p + up * h, r, e, n, sides, glow)
  }
  mutating func gem(_ p: V3, _ s: V3, _ n: Int, _ glow: Float = 0, _ count: Int = 7) {
    let extent = max(s.x, s.y, s.z) * scale
    if glow < 1 && count >= 6 && extent > 0.065 && (detailed || !scenery) {
      let points: [V3]
      if !detailed {
        points = Geometry.small
      } else if scenery {
        points = material == 1 ? Geometry.medium : Geometry.small
      } else {
        let large = extent > 0.32
        let focus = (material == 6 && extent > 0.34) || (material == 5 && extent > 0.78)
        points = focus ? Geometry.portrait : large ? Geometry.large : Geometry.medium
      }
      let col = Half4(color(n, glow))
      let inv = 1 / simd_max(abs(s), V3(repeating: 0.0001))
      let radius = s * V3(0.92, 1, 0.92)
      for q in points {
        let smooth = normalize(q * inv * V3(1.087,1,1.087))
        if material == 1 && detailed {
          let shade = 0.82 + 0.23 * q.y + 0.12 * q.x
          let leaf = rgb(n) * shade + V3(0.17,0.056,0.025) * (1+q.y)
          vertices.append(vertex(p+q*radius, Half4(V4(leaf,glow)),smooth))
        } else {
          vertices.append(vertex(p + q * radius, col, smooth))
        }
      }
      return
    }
    func v(_ i: Int, _ top: Bool) -> V3 {
      let a = (Float(i) + (top ? 0.5 : 0)) * tau / Float(count)
      return p + V3(cos(a) * 0.89, top ? 0.41 : -0.39, sin(a) * 0.89) * s
    }
    var a = v(0, false)
    var b = v(0, true)
    for i in 1...count {
      let c = v(i, false)
      let d = v(i, true)
      tri(p + up * s.y, b, d, n, glow)
      tri(b, c, d, n, glow)
      tri(a, b, c, n, glow)
      tri(a, c, p - up * s.y, n, glow)
      a = c
      b = d
    }
  }
  mutating func ring(
    _ p: V3, _ radius: Float, _ width: Float, _ n: Int, _ glow: Float = 0, _ sides: Int = 60,
    _ amount: Float = 1, _ rotate: Float = 0
  ) {
    var a = xyz(dir(rotate))
    for i in 1...sides {
      let b = xyz(dir(rotate + Float(i) * tau * amount / Float(sides)))
      quad(
        p + a * radius, p + a * (radius - width), p + b * (radius - width), p + b * radius, n, glow)
      a = b
    }
  }
  mutating func tree(_ p: V3, _ s: Float, _ type: Int, _ rng: inout Random) {
    let bark = 0x56353f
    let palette = [
      [0xde3e2e, 0xf25928, 0xff8d31, 0xab2730], [0xf48718, 0xffb222, 0xffd355, 0xd24a24],
      [0xc72941, 0xe33239, 0xf86236, 0x892645],
    ][type]
    let a = V3(rng.range(-0.4, 0.4), 1.9, 0.1) * s + p
    let b = a + V3(rng.range(-0.8, 0.8), 1.55, 0.02) * s
    rod(p - up * 0.5, a, 0.44 * s, 0.25 * s, bark)
    rod(a, b, 0.29 * s, 0.13 * s, bark)
    for i in 0..<7 {
      let angle = Float(i) * 2.4
      let d = xyz(dir(angle)) * s
      let root = i < 4 ? a : b
      let branch = root + d * rng.range(0.6, 1.7) + up * 0.44 * s
      let end = branch + d * 0.54 + up * rng.range(0.5, 1.18) * s
      rod(root, branch, 0.17 * s, 0.12 * s, bark, 5)
      rod(branch, end, 0.13 * s, 0.055 * s, bark, 5)
      let size = V3(rng.range(1.3, 2.2), rng.range(0.58, 1.12), rng.range(1.3, 2.0)) * s
      material = 1
      gem(end, size, palette[i % 4])
      gem(end + up * s * 0.4 - d * 0.27, size * 0.84, palette[1 + i % 2])
      if detailed {
        for j in 0..<9 {
          let rad = xyz(dir(Float(j) * 2.4 + angle))
          let p = end + size * (rad * 0.72 + up * (Float(j % 3) * 0.39 - 0.23))
          let side = cross(up, rad) * 0.34 * s
          let tip = p + rad * s * 0.76 - up * s * 0.31
          tri(p, p + side, tip, palette[(j + i) % 4])
          tri(p, p - side, tip, palette[(j + 1 + i) % 4])
        }
      }
      material = 0
    }
  }
  mutating func lantern(_ p: V3, _ s: Float) {
    let slate = 0x3d3945
    let gold = 0xffb945
    post(p, 0.28 * s, 0.49 * s, 0.34 * s, slate, 6)
    post(p + up * 0.25 * s, s, 0.21 * s, 0.12 * s, 0x776164, 6)
    post(p + up * 1.1 * s, 0.16 * s, 0.43 * s, 0.43 * s, slate, 6)
    post(p + up * 1.26 * s, 0.58 * s, 0.28 * s, 0.35 * s, gold, 6, 1.2)
    post(p + up * 1.84 * s, 0.4 * s, 0.61 * s, 0.1 * s, slate, 6)
    gem(p + up * 2.32 * s, V3(repeating: 0.18) * s, gold)
  }
  mutating func gate(_ p: V3, _ angle: Float, _ s: Float) {
    pose(p, angle, s)
    let red = 0xcb3425
    let roof = 0x27263c
    let gilt = 0xffbe48
    for d: Float in [-1, 1] {
      let base = V3(3.8 * d, 0, 0)
      rod(base, V3(3.28 * d, 7.4, 0), 0.41, 0.32, red, 10)
      post(base, 1.32, 0.55, 0.48, roof)
      for h: Float in [0.25, 1.3, 5.1, 6.78] {
        post(base + V3(-0.068 * d * h, h, 0), 0.13, 0.49, 0.49, gilt)
      }
      box(V3(5.17 * d, 7.5, 0), V3(2.55, 0.51, 1.14), roof, 0, 0.18 * d)
      box(V3(5.13 * d, 7.19, 0), V3(2.45, 0.12, 1.18), gilt, 0, 0.18 * d)
      box(V3(4.39 * d, 6.93, 0), V3(1.2, 0.34, 0.75), red, 0, 0.16 * d)
      post(V3(d * 4.7, 4.45, 0), 1.04, 0.045, 0.045, roof)
      gem(V3(d * 4.7, 4.23, 0), V3(0.43, 0.61, 0.43), 0xff6424, 0.84, 9)
      post(V3(d * 4.7, 3.24, 0), 0.42, 0.06, 0.13, gilt)
    }
    box(V3(0, 5.5, 0), V3(10.8, 0.43, 0.43), red)
    box(V3(0, 6.8, 0), V3(8.45, 0.61, 0.83), red)
    box(V3(0, 7.3, 0), V3(8.25, 0.53, 1.16), roof)
    box(V3(0, 7, 0), V3(8.27, 0.1, 1.19), gilt)
    box(V3(0, 6.02, 0.39), V3(1.07, 1.69, 0.3), gilt)
    box(V3(0, 6.02, 0.55), V3(0.88, 1.48, 0.1), roof)
    box(V3(0, 6.02, 0.63), V3(0.48, 0.48, 0.07), gilt, 0.2, pi / 4)
    var last = V3(-3.4, 5.28, 0)
    for i in 1...24 {
      let x = Float(i) / 12 - 1
      let next = V3(3.4 * x, 4.15 + 1.13 * x * x, 0)
      rod(last, next, 0.047, 0.047, 0xe9ac59, 4)
      if i % 3 == 0 { box(next - up * 0.27, V3(0.17, 0.52, 0.04), 0xffefcb, 0, 0.21) }
      last = next
    }
    pose()
  }
}
extension Mesh {
  static func island(detailed: Bool = false) -> Mesh {
    var m = Mesh()
    m.detailed = detailed
    m.scenery = true
    var r = Random(4567)
    let stones = [0xc8b48e, 0xc4b798, 0xc1ae8c, 0xcbb991, 0xcbbda0, 0xbeb295]
    m.landscape()
    // Stone court inlaid with brass, built in individually cut slabs.
    m.post(V3(0, -0.06, 0), 0.064, 11.41, 11.41, 0x857665, 96)
    if detailed { m.material = 9 }
    for j in 0..<7 {
      let radius = Float(j) * 1.58 + 0.04
      let n = (j + 1) * 6
      for i in 0..<n {
        let t = (Float(i) + Float(j) * 0.46) * tau / Float(n)
        let a = dir(t + 0.0025)
        let b = dir(t + tau / Float(n) - 0.0025)
        m.quad(
          xyz(a * radius, 0.009), xyz(a * (radius + 1.549), 0.009),
          xyz(b * (radius + 1.549), 0.009), xyz(b * radius, 0.009), stones[Int(r.next() * 6)])
      }
    }
    m.material = 0
    for rr: Float in [3.35, 5, 8.3, 11.4] {
      m.ring(up * 0.017, rr, 0.28, 0x83604d, 0, 96)
      m.ring(up * 0.019, rr - 0.06, 0.115, 0xffc75a, 0.22, 96)
    }
    for i in 0..<24 {
      let a = Float(i) * tau / 24
      let v = xyz(dir(a))
      let u = xyz(dir(a + pi / 2))
      let c = v * 9.72 + up * 0.02
      let x: Float = i % 3 == 0 ? 0.66 : 0.32
      for k: Float in [1, 0.7] {
        let p = c + up * (0.004 / k)
        m.quad(
          p - v * (x * 1.7 * k), p + u * (x * k), p + v * (x * 1.7 * k), p - u * (x * k),
          k == 1 ? 0x876449 : 0xfacc6b)
      }
      if i % 3 == 0 {
        let p = up * 0.022
        m.quad(p + v * 1.15, p + v * 2 + u * 0.5, p + v * 3.05, p + v * 2 - u * 0.5, 0xb68654)
        m.tri(p + v * 1.15, p + v * 2 + u * 0.5, p + v * 3.05, 0xffda79)
      }
    }
    for i in 0..<780 {
      let a = xyz(dir(r.range(0, tau)))
      let b = cross(a, up)
      let p = xyz(dir(r.range(0, tau)) * r.range(i % 3 == 0 ? 1 : 8, 17), 0.033)
      m.quad(
        p - a * 0.12, p + b * 0.048, p + a * 0.13, p - b * 0.075,
        [0xce5722, 0xfda62a, 0xffdb63, 0xe36925][i % 4])
    }
    m.ring(up * 0.035, 16.9, 0.14, 0xffdf88, 0.55, 100)
    m.village()
    return m
  }
}
