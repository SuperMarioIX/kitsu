import Foundation
import simd

// Color changes across the cut faces, with a narrow beveled shoulder and
// a separate tip. Crystal highlights and internal veins run in world space.
extension Mesh {
  private mutating func prism(_ root: V3, _ tip: V3, _ width: Float, _ hue: Int, _ seed: Float) {
    let delta = tip - root
    let axis = normalize(delta)
    let a = normalize(cross(axis, abs(axis.x) < 0.9 ? V3(1, 0, 0) : up))
    let b = cross(axis, a)
    let n = 6
    let old = material
    material = 14
    func ray(_ i: Int) -> V3 {
      let angle = Float(i) * tau / Float(n) + seed
      return (a * cos(angle) + b * sin(angle)) * width
    }
    for i in 0..<n {
      let x = ray(i)
      let y = ray(i + 1)
      let top = root + delta * 0.74
      let hip = root + delta * 0.15
      let shade = Float(i % 3) * 0.14 + 0.64
      tint = V3(repeating: shade)
      quad(root + x * 0.7, root + y * 0.7, hip + y, hip + x, hue)
      quad(hip + x, hip + y, top + y * 0.88, top + x * 0.88, hue)
      let neck = top + delta * 0.048
      tint = V3(repeating: 1)
      quad(
        top + x * 0.88, top + y * 0.88, neck + y * 0.82, neck + x * 0.82,
        i % 2 == 0 ? 0x67ffe7 : hue)
      tri(neck + x * 0.82, neck + y * 0.82, tip, i % 2 == 0 ? hue : 0x8cefff)
      if width > 0.52 {
        let w = (y - x) * 0.025
        quad(hip + x, hip + x + w, top + x * 0.88 + w, top + x * 0.88, 0x83ffff, 0.74)
        tri(neck + x * 0.82, neck + x * 0.82 + w, tip, 0xb2ffff, 1.12)
      }
    }
    tint = V3(repeating: 1)
    material = old
  }

  private mutating func cluster(_ at: V3, _ height: Float, _ hue: Int, _ rng: inout Random) {
    prism(at, at + up * height, height * 0.147, hue, 0.26)
    for k in 0..<6 {
      let v = xyz(dir(Float(k) * 2.4)) * height
      let start = at + v * 0.105
      let end = start + v * 0.219 + up * height * rng.range(0.22, 0.79)
      prism(start, end, height * rng.range(0.045, 0.105), k % 3 == 0 ? 0x2975ff : hue, Float(k))
    }
  }

  private mutating func geodeArch(_ outside: Bool) {
    var rng = Random(485)
    material = 12
    let wall = outside ? 0x3a4555 : 0x28384e
    let center = V3(0, 0, -4.6)
    // Recess the mouth and ring it with stepped, irregular basalt columns.
    for i in 0...24 {
      let f = pi * Float(i) / 24
      let base = V3(11.9 * cos(f), 16.5 * sin(f) - 0.55, 0)
      let r = rng.range(2.35, 3.7)
      gem(base - up * 0.44, V3(r * 1.23, r * 1.38, 4.46), wall, 0, 5)
      for k in 0...1 {
        let p = V3(cos(f), sin(f), 0)
        gem(
          base + p * (4 + Float(k) * 4) - V3(0, 0, 3.42), V3(4.61, 6.32, 4.37),
          k == 1 ? 0x55506b : 0x454456, 0, 5)
      }
      if i < 24 {
        let v = pi * Float(i + 1) / 24
        let q = V3(11.9 * cos(v), 16.5 * sin(v) - 0.55, 0)
        let back = V3(0, 0, -4.71)
        quad(base, q, q + back, base + back, 0x122234)
        tri(base + back, q + back, center, outside ? 0x031323 : 0x61dfda, outside ? 0.0 : 1.14)
      }
    }
    material = 0
    for sign: Float in [-1, 1] {
      cluster(V3(sign * 9, -0.71, 3.1), 12.4, 0x0be29d, &rng)
      cluster(V3(sign * 5.88, -0.21, 4.92), 5.11, 0x248cff, &rng)
      for j in 0..<4 {
        let q = V3(sign * Float(4 + j), 12.46, 0.4)
        prism(q, q - up * rng.range(1.6, 4.4), 0.45, 0x42f7df, sign)
      }
    }
    let seal = V3(0, 13.9, 3.5)
    prism(seal, seal + up * 4.4, 1.1, 0x26f1ae, 0)
    prism(seal + up * 0.31, seal - up * 1.65, 0.89, 0x27d9ce, 0)
  }
  mutating func jadeEntrance(_ d: Domain) {
    let start = vertices.count
    pose(xyz(Jade.door), pi / 2)
    geodeArch(true)
    // Keep the portal vertical even though it is set into the mountainside.
    for j in start..<vertices.count { vertices[j].p.y += 52 - d.elevation(xz(vertices[j].p)) }
    pose()
  }

  static func geode(_ detailed: Bool) -> Mesh {
    var m = Mesh()
    m.scenery = true
    m.detailed = detailed
    m.caveShell()
    m.cavernGarden()
    return m
  }
  private mutating func caveShell() {
    var rng = Random(49451)
    let origin = xyz(Jade.center)
    material = 12
    // Stone floor, eroded depressions and vaulted rock ceiling.
    let count = 172
    var last = [V3]()
    let heights: [Float] = [-3, 7, 23, 36, 55, 69, 83, 92, 101, 106]
    let radii: [Float] = [118, 119, 123, 120, 114, 105, 88, 62, 33, 0]
    for j in heights.indices {
      var row = [V3]()
      for k in 0..<count {
        let t = Float(k) * tau / Float(count)
        let r = radii[j] + (j == heights.count - 1 ? 0 : 5 * sin(7 * t) + rng.range(-5, 5))
        let v =
          origin + xyz(dir(t) * r, heights[j] + (j == heights.count - 1 ? 0 : rng.range(-2, 2)))
        row.append(v)
      }
      if j > 0 {
        for i in 0..<count {
          let k = (i + 1) % count
          let shade = [0x263756, 0x142544, 0x24274b, 0x343656][(i / 4 + j) % 4]
          quad(last[i], row[i], row[k], last[k], shade)
        }
      }
      last = row
    }
    let step: Float = 1.65
    for a in -75..<75 {
      for b in -75..<75 {
        let v = V2(Float(a), Float(b)) * step
        if length_squared(v) > 126 * 126 { continue }
        let floor = origin + xyz(v, -0.063)
        let shade = rng.next() < 0.73 ? 0x354561 : 0x34405c
        let x = V3(step, 0, 0)
        let z = V3(0, 0, step)
        quad(floor, floor + x, floor + x + z, floor + z, shade)
      }
    }
    for j in 0..<137 {
      let a = Float(j) * 2.4
      let distance = rng.range(28, 92)
      let q = origin + xyz(dir(a) * distance, 100 - distance * 0.21)
      let end = q - up * rng.range(9, 26)
      rod(q + up * 8, end, rng.range(2, 7), 0.01, 0x262b4c, 6)
      if j % 3 == 1 { prism(end + up * 4, end - up * 4.1, 0.99, 0x1cacdf, a) }
    }
    material = 0
    for j in 0..<84 {
      let a = Float(j) * tau / 84
      let u = dir(a)
      if u.x > 0.948 { continue }
      let p = origin + xyz(u * rng.range(106, 113), -1.41)
      material = 12
      let top = p + up * rng.range(14, 52)
      rod(p - up * 3, top, 8.72, 6.71, 0x293450, 6)
      rod(top, top + up * 4, 6.71, 0.29, 0x266165, 6)
      material = 0
      cluster(p - xyz(u) * 4.74, rng.range(6, 34), [0x29ccfc, 0x7651f5, 0x0adcaa][j % 3], &rng)
      if j % 4 == 0 { cluster(top, 9, 0x28f3b4, &rng) }
    }
    pose(xyz(Jade.exit), -pi / 2)
    geodeArch(false)
    pose()
  }
  private mutating func cavernGarden() {
    let origin = xyz(Jade.center)
    var rng = Random(6215)
    for s: Float in [-1, 1] {
      let lake = Jade.center + V2(0, 41 * s)
      material = 13
      let c = vertex(xyz(lake, 0.31), Half4(V4(0, 0, 0, 0)), up)
      for k in 0..<96 {
        func edge(_ j: Int) -> Vertex {
          let a = Float(j) * tau / 96
          let p = lake + V2(40 * cos(a), 21 * sin(a))
          return vertex(xyz(p, 0.31 - Jade.height(p)), Half4(V4(0, 0, 1, 0)), up)
        }
        vertices.append(contentsOf: [c, edge(k), edge(k + 1)])
      }
      material = 0
      let pillar = xyz(lake, -0.67)
      cluster(pillar, 36, s > 0 ? 0x159cfa : 0x533efe, &rng)
      for j in 0..<17 {
        let x = Float(j) - 8
        let start = origin + V3(x - 6, 58 + 1.46 * sin(x), s * 67)
        let end = origin + V3(x - 5, 0.1, s * 54.3)
        material = 15
        var last = start
        let side = V3(1.2, 0, 0)
        for i in 1...10 {
          let t = Float(i) / 10
          let p = start + (end - start) * t + up * 8 * sin(t * pi)
          quad(last, last + side, p + side, p, 0x22adc3)
          last = p
        }
        material = 0
        gem(end, V3(1.75, rng.range(0.5, 1.86), 2.24), 0x69e8ff, 0.65, 6)
        material = 12
        rod(start - up * 0.18, start + V3(0, 7, s * 44), 3.5, 8.5, 0x26324e, 5)
        if j % 3 == 0 { rod(start - up * 0.6, start + V3(0, -22, s * 27), 2.45, 6, 0x223450, 5) }
        material = 0
      }
      for k in 0..<37 {
        let a = tau * Float(k) / 37
        let q = lake + V2(39 * cos(a), 20.6 * sin(a))
        let p = xyz(q, -0.25)
        gem(p, V3(1.2, 0.76, 0.94), 0x275673, 0, 6)
        if k % 3 == 1 { cluster(p, rng.range(2, 7), 0x19e3b2, &rng) }
      }
    }
    // The central monolith rises over a stepped basalt island.
    let root = origin - V3(55, 0, 0)
    for j in 0..<4 {
      let r = 11 - Float(j) * 1.5
      post(root + up * (Float(j) - 0.54), 1.36, r, r - 0.62, 0x203253, 10)
      ring(root + up * (Float(j) + 0.71), r - 0.49, 0.14, 0x32e7da, 1.08, 60)
    }
    prism(root + up * 3, root + up * 58, 10.62, 0x02de9a, 0.46)
    for j in 0..<12 {
      let v = xyz(dir(Float(j) * tau / 12))
      let r = rng.range(15, 32)
      prism(root + v * 5, root + v * 15 + up * r, 3.24, j % 2 == 0 ? 0x10dca3 : 0x389ade, 0.25)
    }
    for (j, q) in Jade.garden.enumerated() {
      let base = origin + xyz(q)
      cluster(base - up * 0.44, rng.range(7, 19), j % 2 == 0 ? 0x0de4af : 0x257bee, &rng)
    }
    for k in 0..<44 {
      let x = Float(k) * 2.93 - 42
      let p = origin + V3(x, 0.058, 1.36 * sin(x * 0.083))
      let u = V3(1.39, 0, 0)
      let v = V3(0, 0, 2.16)
      quad(p - u - v, p + u - v, p + u + v, p - u + v, k % 2 == 0 ? 0x477786 : 0x386973)
      if k % 4 == 0 {
        for s: Float in [-1, 1] { lantern(p + v * 1.54 * s, 1.12) }
      }
    }
    pose()
  }
  mutating func caveMotes(_ g: Arena) {
    pose()
    for j in 0..<193 {
      let f = Float(j)
      let h = (f * 8.3 + g.t * 1.07).truncatingRemainder(dividingBy: 27)
      let mid = xyz(Jade.center + dir(f * 2.4) * (14 + 73 * abs(sin(3.48 * f))), h)
      let p = mid + V3(sin(f + g.t), 0, cos(f + g.t)) * 1.6
      let s = 0.059 + 0.035 * sin(f + g.t * 2)
      gem(p, V3(s, s * 1.61, s), j % 3 == 1 ? 0xffdd85 : 0x37ffd2, 1.29, 4)
    }
    for side: Float in [-1, 1] {
      for j in 0..<24 {
        let f = Float(j)
        let t = (f * 0.77 + g.t * 0.47).truncatingRemainder(dividingBy: 1)
        let p = xyz(Jade.center + V2(-13 + f * 0.7, side * (54 - 4 * t)), 0.45 + 1.9 * sin(pi * t))
        gem(p, V3(0.28, 0.46, 0.26) * (1 - t), 0x65deec, 0.87, 5)
      }
    }
  }
}
