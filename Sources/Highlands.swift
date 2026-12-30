import Foundation
import simd

extension Mesh {
  static func overworld(_ d: Domain, detailed: Bool = false) -> Mesh {
    var m = Mesh()
    m.detailed = detailed
    m.scenery = true
    m.highlands(d)
    m.city(d)
    return m
  }
  mutating func highlands(_ d: Domain) {
    var rng = Random(UInt64(300 + d.i))
    let palette = d.palette
    let color = d.color
    let count = Domain.segments
    var prev = [V3](repeating: V3(0, -0.09, 0), count: count)
    let coast = (0..<count).map { j -> V2 in
      let v = dir(Float(j) * tau / Float(count))
      return v * d.rim(v)
    }
    // Share normals at the same terrain sample so mountain lighting is continuous.
    func groundNormal(_ p: V3) -> V3 {
      let q = xz(p)
      let x = V2(0.46, 0)
      let z = V2(0, 0.46)
      let dx = d.elevation(q - x) - d.elevation(q + x)
      let dz = d.elevation(q - z) - d.elevation(q + z)
      return normalize(V3(dx, 0.92, dz))
    }
    var previousRow = [Vertex]()
    material = 4
    let bands = 178
    for n in 1...bands {
      let t = Float(n) / Float(bands)
      var next = [V3]()
      for j in 0..<count {
        let v = coast[j]
        let r = length(v)
        let p = v * (t * min(1, 260 / r) + t * t * max(0, 1 - 260 / r))
        next.append(xyz(p, -0.09))
      }
      var row = [Vertex]()
      if detailed { row.reserveCapacity(count) }
      for j in 0..<count {
        let k = (j + 1) % count
        let p = xz(next[j])
        let region = d.region(p)
        var base = palette[region]
        let h = d.elevation(p)
        if h > (length(p) > 234 ? 24 : 11) {
          let snow = d == .solar ? 0xffd2ad : d == .coral ? 0xcffff5 : 0xfbf7ff
          let rock = [0x817d92, 0x4e879c, 0xa54f44][d.i]
          if h + rng.range(-1, 1) > 13 { base = rock }
          if h + rng.range(-1.6, 1.6) > (length(p) > 234 ? 61 : 26) { base = snow }
          if length(p - Domain.haven) < 48 { base = 0x759582 }
        }
        if n >= bands - 2 { base = d == .solar ? 0xec9e5e : 0xf4cd8d }
        let value = rng.range(0.94, 1.07)
        let second = rng.range(0.93, 1.06)
        if detailed {
          tint = V3(repeating: 0.84 + 0.08 * (value + second))
          var surfaceColor = rgb(base)
          if length(p) > 239 && n < bands - 2 {
            let boulder = rgb([0x776981, 0x487f96, 0x904553][d.i])
            let ice = rgb([0xf5f6ff, 0xcaffff, 0xffcd94][d.i])
            let grass = length(p - Domain.haven) < 86 ? V3(0.38, 0.61, 0.47) : rgb(palette[region])
            let foot = length(p - Domain.haven) < 125 ? Float(45) : 16
            let shade = grass + (boulder - grass) * easeStroke((h - foot) / 12)
            surfaceColor = shade + (ice - shade) * easeStroke((h - 58) / 15)
          }
          let col = Half4(V4(surfaceColor * tint, 0))
          row.append(vertex(next[j], col, groundNormal(next[j])))
        } else {
          tint = V3(repeating: value)
          tri(prev[j], prev[k], next[j], base)
          tint = V3(repeating: second)
          tri(next[j], next[k], prev[k], base)
        }
      }
      if detailed {
        // Reuse the same colored sample at every triangle sharing a corner.
        if previousRow.isEmpty { previousRow = prev.map { vertex($0, row[0].tint, up) } }
        for j in 0..<count {
          let k = (j + 1) % count
          let a = previousRow[j]
          let b = previousRow[k]
          let c = row[j]
          let e = row[k]
          vertices.append(contentsOf: [a, b, c, c, e, b])
        }
        previousRow = row
      }
      prev = next
    }
    material = 0
    tint = V3(repeating: 1)
    refineTerrain(d)
    ocean(d)
    beyond(d)
    waterways(d)
    forgeHouse(d)
    settlements(d)
    meadow(d)
    wilderness(d)
    for route in d.routes {
      for j in 1..<route.count {
        let gap = route[j] - route[j - 1]
        let side = xyz(dir(yaw(gap) + pi / 2))
        let count = Int(length(gap) / 1.7) + 1
        for k in 0..<count {
          let p = xyz(route[j - 1] + gap * Float(k) / Float(count), 0.016)
          let end = p + xyz(gap) / Float(count)
          let road = d == .coral ? 0xe3ccaa : 0xce9366
          let u = side * 1.88
          quad(p - u, end - u, end + u, p + u, road)
          if k % 9 == 0 {
            let lamp = p + side * (k % 2 == 0 ? 2.28 : -2.28)
            post(lamp, 1.45, 0.123, 0.096, 0x543343, 5)
            gem(lamp + up * 1.52, V3(0.195, 0.35, 0.195), color, 1.1, 5)
          }
        }
      }
    }
    for (n, top) in d.peaks.enumerated() {
      let p = xyz(top.position)
      for j in 0..<14 {
        let angle = Float(j) * tau / 14 + Float(n)
        if j % 4 == 0 { continue }
        let v = xyz(dir(angle))
        let root = p + v * (top.radius * rng.range(0.41, 0.68))
        let tip = root + up * rng.range(9, 22) - v * 4
        let w = rng.range(3.5, 6)
        let rock = [0x545375, 0x4a7394, 0x783342][d.i]
        rod(root - up * 5, tip, w, 0.5, rock, 5)
        let mid = root + (tip - root) * 0.72
        rod(mid, tip + up * 1.42, w * 0.4, 0, d == .solar ? 0xffb23c : 0xf1fffc, 5, 0.26)
      }
      post(p, 0.25, 3.6, 3.38, 0x32304c, 10)
      ring(p + up * 0.29, 3, 0.085, color, 1.14)
      post(p + up * 0.25, 1.15, 0.89, 0.54, 0x484463)
      post(p + up * 1.31, 0.22, 0.53, 1.05, 0xffbc50)
      for j in 0..<5 {
        let v = xyz(dir(Float(j) * tau / 5))
        rod(p + v * 0.96 + up * 1.34, p + v * 1.32 + up * 2.23, 0.21, 0, 0xffc562, 5)
      }
    }
    for k in 0..<16 {
      let a = Float(k) * tau / 16
      let p = xyz(d.throne) + xyz(dir(a)) * 16.4
      if k % 4 != 0 {
        let h = Float(k % 2 == 0 ? 11 : 6)
        post(p, h, 1.2, 0.91, 0x382d44, 6)
        post(p + up * (h - 0.79), 0.32, 1.23, 1.23, color, 6, 1.13)
        post(p + up * h, 2, 1, 0, 0xfdd88b, 6)
      }
    }
    ring(xyz(d.throne, 0.12), 14, 0.28, color, 0.84, 96)
    ring(xyz(d.throne, 0.13), 12, 0.08, color, 1.1, 96)
    for j in 0..<7 {
      let p = xyz(d.throne) + xyz(dir(tau * Float(j) / 7)) * 4.6
      ring(p + up * 0.1, 4.5, 0.079, color, 0.97, 38)
    }
    for p in d.camps {
      for i in -1...1 {
        let x = xyz(p) + xyz(dir(Float(i) * 1.18)) * 8
        post(x, 3.82, 3.39, 0.11, i == 0 ? 0xfad588 : color, 6)
        post(x + up * 3.6, 1.65, 0.082, 0.076, 0x56354c)
        tri(x + up * 5.23, x + up * 4.5, x + V3(2.32, 4.76, 0), 0xdb3b47)
      }
      ring(xyz(p, 0.06), 1.21, 0.39, 0x543442)
      for j in 0..<5 {
        gem(xyz(p + dir(Float(j) * 2.39) * 0.48, 0.65), V3(0.41, 1.18, 0.41), 0xff742f, 1.28, 4)
      }
    }
    for k in 0..<850 {
      let u = dir(rng.range(0, tau))
      let radius = sqrt(rng.next()) * (d.oldRim(u) - 4)
      if radius < (d == .kitsu ? 126 : 25) { continue }
      let p = u * radius
      if d.stations.contains(where: { length($0 - p) < 15 })
        || d.camps.contains(where: { length($0 - p) < 9 })
      {
        continue
      }
      let b = xyz(p, -0.27)
      let s = rng.range(0.61, 1.68)
      if d == .coral {
        let c = [0xff7898, 0x4cdbcb, 0x8269ff, 0xf49bbb][k % 4]
        post(b, 2.62 * s, 0.44 * s, 0.28 * s, 0x464c70, 5)
        for n in -1...1 {
          let root = b + up * 1.65 * s
          let tip = b + V3(Float(n) * 1.3, 3.1 + cos(Float(n) * 1.81), 0.73 * sin(Float(k))) * s
          rod(root, tip, 0.29 * s, 0.15 * s, c, 5, 0.36)
          gem(tip, V3(1.1, 0.72, 0.94) * s, c, 0.24, 5)
        }
      } else if d == .solar {
        let top = b + up * 5.21 * s
        post(b, 5.21 * s, 1.01 * s, 0.5 * s, 0x7c3948, 5)
        post(top - up * 0.69 * s, 0.21 * s, 0.84 * s, 0.82 * s, 0xffb547, 5, 1)
        post(top, 1.41 * s, 0.53 * s, 0, 0xff6a28, 5, 0.77)
      } else {
        post(b, 3.6 * s, 0.32 * s, 0.21 * s, 0x533447, 5)
        for j in 0..<3 {
          post(
            b + up * Float(j + 1) * s, 3.35 * s, (1.64 - Float(j) * 0.24) * s, 0,
            j == 2 && d.elevation(p) > 12 ? 0xf8f8ff : 0x245566, 6)
        }
      }
    }
    for _ in 0..<67 {
      let p = xyz(dir(rng.range(0, tau)) * rng.range(73, 640), rng.range(103, 164))
      for j in 0..<3 {
        let rise: Float = detailed && j == 1 ? 3 : Float(j % 2)
        gem(
          p + V3(Float(j) * 6, rise, 0), V3(9, 2.5 + rise * 0.45, 4), 0xfff5f0, 0.55,
          detailed ? 7 : 5)
      }
    }
  }
  // An uneven snow line follows the flutes on each ridge. Keep the skyline
  // deterministic and independent of the random placement of gameplay props.
  mutating func distantPeak(_ d: Domain, _ p: V3, _ height: Float, seed: Int) {
    material = 12
    defer { material = 0 }
    let phase = Float(seed) * 1.72
    let lean = xyz(dir(phase)) * (6 + 4 * sin(phase * 2.7))
    let stone = [0x494863, 0x326184, 0x813a4c][d.i]
    let cap = d == .solar ? d.color : 0xe1f4ff
    let slices = 16
    var previous = [V3]()
    for level in 0...5 {
      var ring = [V3]()
      for j in 0..<slices {
        let a = Float(j) * tau / Float(slices)
        let ridge = 0.135 * sin(a * 3 + phase) + 0.09 * cos(a * 7 - phase)
        let snow = 0.72 + 0.065 * sin(2 * a - phase) - 0.35 * ridge
        let t: Float = [0, 0.38 + 0.25 * ridge, 0.56 + 0.3 * ridge, snow, 0.9 + ridge * 0.19, 1][
          level]
        let axis = xyz(dir(a + 0.17 * t))
        let width = 26 + 5 * sin(phase + 2 * a) + 17 * ridge
        let center = p + up * (height * t) + lean * t * t
        ring.append(center + axis * (width * pow(1 - t, 0.91)))
      }
      if level > 0 {
        for j in 0..<slices {
          let k = (j + 1) % slices
          let base = level > 3 ? cap : stone
          let light = 0.73 + 0.068 * Float(level) + 0.085 * sin(phase + 2.9 * Float(j))
          tint = V3(repeating: light)
          tri(previous[j], ring[j], previous[k], base)
          if level < 5 { tri(previous[k], ring[j], ring[k], base) }
        }
      }
      previous = ring
    }
    tint = V3(repeating: 1)
  }
  mutating func city(_ d: Domain) {
    let lagoon = d == .coral
    let c = d.color
    let beam = lagoon ? 0x255480 : 0x682941
    post(V3(0, -0.096, 0), 0.12, 18.4, 18.4, lagoon ? 0xd2c2a6 : 0xd0986d, 32)
    ring(up * 0.071, 16.92, 0.18, c, 1.17)
    for j in 0..<32 {
      let v = xyz(dir(Float(j) * tau / 32))
      let a = v * 12 + up * 0.069
      let b = cross(up, v)
      quad(a - v * 0.97, a - b * 0.6, a + v * 0.97, a + b * 0.6, beam)
      if j % 4 == 0 { lantern(v * 15.6, 1.4) }
    }
    for j in 0..<4 { ring(up * 0.063, Float(2 + j) * 1.72, 0.11, beam, 0.27) }
    for (j, v) in d.houses.enumerated() {
      pose(xyz(v), yaw(-v), j == 0 && !lagoon ? 1.45 : 1)
      let wall = lagoon ? 0xffefa9 : 0xb95437
      let roof = lagoon ? (j % 2 == 0 ? 0x128d9e : 0x5572d3) : 0x472442
      let floors = j % 2 + 1
      for k in 0..<floors {
        let b = up * Float(k) * 4.35
        box(b + up * 1.95, V3(5.37, 4.08, 4.77), wall)
        for sign: Float in [-1, 1] {
          box(b + V3(sign * 2.41, 2, 2.48), V3(0.32, 4.1, 0.32), beam)
          box(b + V3(sign * 1.65, 2.41, 2.42), V3(1.08, 1.64, 0.2), beam)
          box(b + V3(sign * 1.65, 2.41, 2.55), V3(0.84, 1.39, 0.09), 0xffb640, 1.1)
          box(b + V3(sign * 1.65, 2.41, 2.63), V3(0.064, 1.39, 0.07), beam)
        }
        box(b + V3(0, 1.32, 2.44), V3(1.8, 2.68, 0.24), beam)
        post(b + up * 4.02, 0.3, 4.56, 4.42, beam, 4)
        box(b + up * 3.83, V3(6.21, 0.18, 5.39), 0xf6c76d, 0.57)
      }
      let top = up * Float(floors) * 4.35
      if lagoon {
        gem(top, V3(3.17, 2.91, 3.14), roof, 0.13, 12)
        for k in 0..<3 {
          ring(top + up * Float(k) * 0.56, 3.15 - 0.27 * Float(k), 0.13, 0xffd770, 0.69)
        }
      } else {
        post(top, 3.6, 4.62, 0.44, roof, 4)
        for s: Float in [-1, 1] {
          rod(top + V3(3.4 * s, 0, 0), top + up * 3.6, 0.15, 0.17, 0xffc259, 5, 0.67)
        }
      }
      post(top + up * 2.6, 3.35, 0.1, 0.08, beam)
      gem(top + up * 5.91, V3(0.31, 0.65, 0.31), c, 1.22)
      tri(top + up * 5.6, top + up * 4.2, top + V3(2.26, 5.15, 0), lagoon ? 0xee557e : 0xffc94a)
    }
    pose()
    marketSquare(d)
    atelier(V2(-10.4, -2.7), c)
    for s: Float in [-1, 1] {
      let a = V3(s * 3.75, 0, -19)
      post(a, 9.9, 0.91, 0.66, beam, 7)
      post(a + up * 8.9, 0.41, 0.93, 0.98, c, 8, 1)
      gem(a + up * 10.3, V3(0.72, 1.63, 0.72), c, 0.74)
    }
    box(V3(0, 8.39, -19), V3(9.42, 0.68, 0.76), beam)
    if lagoon {
      for s: Float in [-1, 1] {
        for j in 0..<56 {
          let a = Float(j) * 2.45 - 67
          let p = V3(s * 23 + sin(a * 0.09) * 4, 0.05, a)
          let v = V3(s * 23 + sin((a + 2.45) * 0.09) * 4, 0.05, a + 2.45)
          let w = V3(3.68, 0, 0)
          quad(p - w, p + w, v + w, v - w, 0x218fba, -1)
        }
        for j in -9...9 {
          box(V3(s * 23 + Float(j) * 0.54, 0.125, 0), V3(0.5, 0.18, 4.92), 0x9c553c)
        }
      }
    } else {
      for j in 0..<20 {
        let a = Float(j) * tau / 20
        if j % 5 == 0 { continue }
        let p = xyz(dir(a) * 31)
        post(p, 9, 1.65, 1.21, beam, 5)
        post(p + up * 8.84, 0.43, 1.51, 1.54, 0xffb052, 6, 0.93)
        post(p + up * 9.22, 2.8, 1.3, 0, 0x602349, 5)
      }
    }
  }
  mutating func frontier(_ g: Arena) {
    let d = g.land
    trailArt(g)
    outdoorTreasure(g)
    for h in g.fieldHazards {
      ring(xyz(h.center, 0.18), h.radius, 0.18, 0xff2728, 1.22)
      ring(xyz(h.center, 0.19), h.radius * max(0.01, 1 - h.delay), 0.12, 0xff9121, 1.3)
    }
    for (j, v) in d.locals.enumerated() where length(g.pos - v) < 45 {
      let c = [d.color, 0x84dbff, 0xff85cc][j]
      pose(xyz(v), yaw(g.pos - v))
      let a = up * (1.54 + 0.057 * sin(g.t * 3 + Float(j)))
      post(up * 0.12, 1.13, 0.59, 0.37, 0x352648, 8)
      post(up * 0.36, 0.11, 0.58, 0.52, c, 7, 0.77)
      gem(a, V3(0.62, 0.58, 0.61), 0x252242)
      for s: Float in [-1, 1] {
        gem(a + V3(0.189 * s, 0.03, 0.56), V3(0.073, 0.105, 0.06), c, 1.12)
        gem(a + V3(0.54 * s, -0.49, 0), V3(0.24, 0.36, 0.24), c, 0.39)
      }
      if j == 0 {
        post(a + up * 0.32, 0.58, 1.0, 0.02, c, 9)
      } else if j == 1 {
        for s: Float in [-1, 1] {
          rod(a + V3(0.34 * s, 0.29, 0), a + V3(0.68 * s, 0.99, -0.25), 0.23, 0, c, 5)
        }
      } else {
        ring(a + up * 0.78, 0.66, 0.072, c, 1.2)
        post(V3(-0.61, 0, 0.28), 2.39, 0.067, 0.047, 0xffcb5c)
        gem(V3(-0.61, 2.52, 0.28), V3(0.19, 0.36, 0.19), c, 1.15)
      }
      if !g.profile.saga.claimed.contains(g.contractID(j)) {
        gem(a + up * 1.85, V3(0.13, 0.29, 0.13), g.done(j) ? 0x6eff83 : 0xffdc60, 1.26)
      }
      pose()
    }
    for (j, v) in d.peaks.enumerated() where length(g.pos - v.position) < 125 {
      let lit = g.profile.saga.beacons.contains(g.contractID(j))
      let a = xyz(v.position, 1.57)
      if lit { post(a, 18, 0.18, 0.043, d.color, 6, 1.03) }
      for k in 0..<8 {
        let n = Float(k)
        let b = a + xyz(dir(n * tau / 8 + g.t)) * 0.51 + up * (0.8 + sin(g.t * 3 + n) * 0.52)
        gem(b, V3(0.13, lit ? 0.92 : 0.32, 0.13), lit ? 0xffc446 : 0x8ebcca, lit ? 1.21 : 0.33, 5)
      }
    }
    if length(g.pos - d.throne) < 65 && !g.monsters.contains(where: { $0.kind == d.enemy }) {
      gateFX(xyz(d.throne, 2.8), 2.35, d.color, g.t)
    }
    if g.opts.vibrant && d != .kitsu {
      for j in 0..<78 {
        let n = Float(j)
        let v = g.pos + dir(n * 6.38 + g.t * 0.097) * (4 + abs(sin(n * 4)) * 22)
        let y = (g.t * 1.2 + n * 7.23).truncatingRemainder(dividingBy: 8)
        gem(xyz(v, y), V3(repeating: 0.04), j % 2 == 0 ? d.color : 0xffebae, 1.07, 4)
      }
    }
  }
  mutating func sovereign(_ e: Foe, _ t: Float) {
    let d = Domain(rawValue: e.kind.rawValue - Breed.roc.rawValue)!
    let c = d.color
    pose(xyz(e.pos), e.face, e.size)
    if e.flash > 0 { flash = 0.51 }
    let center = up * (1.4 + 0.093 * sin(t * 3))
    let dark = 0x282039
    gem(center, V3(0.91, 1.11, 0.84), dark)
    gem(center + V3(0, 0, 0.71), V3(0.32, 0.52, 0.2), c, 1.25)
    let head = center + up * 0.99
    gem(head, V3(0.72, 0.67, 0.71), dark)
    for s: Float in [-1, 1] {
      gem(head + V3(s * 0.263, 0.07, 0.64), V3(0.176, 0.079, 0.068), c, 1.34)
      rod(head + V3(s * 0.41, 0.32, 0), head + V3(s * 0.84, 1.24, -0.45), 0.24, 0, c, 5, 0.86)
      if d == .kitsu {
        for k in 0..<10 {
          let f = Float(k) / 10
          let a = center + V3(s * 0.55, 0.34, -0.28)
          let b = center + V3(s * (3.28 - f * 1.94), 1.92 - 3.1 * f + sin(t * 3) * 0.39, -0.29)
          rod(a, b, 0.32, 0, k % 2 == 0 ? 0xffd060 : 0xa93642, 5, 0.58)
        }
        rod(head + V3(0, -0.15, 0.46), head + V3(0, -0.41, 1.33), 0.281, 0, 0xffcc39, 6)
      } else if d == .coral {
        for k in 0..<4 {
          var start = center
          for j in 1...9 {
            let f = Float(j) / 9
            let point =
              center
              + V3(s * f * 2.12, cos(f * 4 + t + Float(k)) * f - 0.29, Float(k - 2) * f * 1.1)
            rod(start, point, 0.22 - 0.17 * f, 0.187 - 0.17 * f, k % 2 == 0 ? c : 0x358dce, 5, 0.48)
            start = point
          }
        }
      } else {
        let hand = center + V3(1.37 * s, 0.31 * sin(t * 4 + s), 0.54)
        rod(center, hand, 0.46, 0.27, 0xb73c29)
        gem(hand, V3(repeating: 0.4), 0xffaf43, 0.57)
        rod(hand, hand + V3(0.81 * s, 2.52, 0.37), 0.27, 0, c, 4, 1.12)
        post(center - up * 1.44, 1.28, 1.4, 0.76, 0x7d244d, 9)
      }
    }
    ring(head + up * 0.92, 1.04, 0.063, c, 1)
    pose()
  }
}
