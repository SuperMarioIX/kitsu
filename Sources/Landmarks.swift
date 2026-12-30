import simd

extension Mesh {
  // Place gateways perpendicular to a road. The clear span keeps the trail visible.
  mutating func pass(_ d: Domain, _ base: V2, _ heading: Float) {
    if d == .kitsu {
      gate(xyz(base), heading, 0.89)
      pose()
      return
    }
    let sea = d == .coral
    let stone = sea ? 0x365a89 : 0x532a42
    let accent = sea ? 0x67fce0 : 0xffac39
    pose(xyz(base), heading)
    for s: Float in [-1, 1] {
      let root = V3(s * 4.5, -0.31, 0)
      post(root, 9.5, 1.02, 0.7, stone, 6)
      for j: Float in [0.72, 1.12, 7.92, 8.62] {
        post(root + up * j, 0.17, 1.14, 1.14, accent, 6, 0.73)
      }
      if sea {
        for k in 0..<3 {
          let a = root + up * (6.73 + Float(k) * 0.72)
          let b = a + V3(s * (2.32 - Float(k) * 0.65), 2.5, 0)
          rod(a, b, 0.45, 0.07, 0xef6691, 5)
          gem(b, V3(0.61, 0.84, 0.59), 0xfddfef, 0.67)
        }
        rod(root + up * 7.3, up * 10.7, 0.71, 0.37, stone, 6)
      } else {
        post(root + up * 9.52, 4.42, 1.23, 0, stone, 4)
        let a = root + V3(s * 1.74, 7.78, 0)
        rod(root + up * 7.78, a, 0.096, 0.1, accent, 5)
        quad(a, a + V3(s * 1.37, 0, 0), a + V3(s * 1.37, -4.24, 0), a - up * 3.7, 0xb52032)
        tri(a - up * 2.4, a + V3(s * 1.33, -2.4, 0), a + V3(s * 0.7, -3.45, 0), accent, 0.55)
      }
    }
    if !sea { box(up * 8.23, V3(10.5, 0.68, 1.57), stone) }
    for j in 0..<12 {
      let a = Float(j) * tau / 12
      let b = a + tau / 12
      let p = up * 9.61
      let va = V3(sin(a), cos(a), 0)
      let vb = V3(sin(b), cos(b), 0)
      rod(p + va * 1.68, p + vb * 1.68, 0.13, 0.13, accent, 5, 0.91)
      if !sea { rod(p + va * 1.78, p + va * 2.73, 0.21, 0, accent, 5, 0.66) }
    }
    gem(up * 9.61, V3(repeating: 0.79), sea ? 0xfbe6ff : 0xff812c, 1)
    pose()
  }
  mutating func marketSquare(_ d: Domain) {
    let sea = d == .coral
    let accent = sea ? 0x13a6bd : 0xb12c38
    for (j, p) in d.locals.enumerated() {
      let q = xyz(p)
      let c = [accent, 0x2d5fa5, 0xa64179][j]
      post(q, 0.086, 1.45, 1.43, c, 12)
      ring(q + up * 0.091, 1.33, 0.05, d.color, 0.8)
      pose(q, yaw(-p))
      for s: Float in [-1, 1] {
        let u = V3(s * 1.89, 0, -1.26)
        post(u, 3.58, 0.094, 0.08, 0x51263d, 6)
        gem(u + up * 2.45, V3(0.26, 0.39, 0.26), 0xffad3c, 1)
        box(u + up * 0.45, V3(0.86, 0.91, 0.87), 0x854233)
        for height: Float in [0.15, 0.71] { box(u + up * height, V3(0.89, 0.08, 0.9), 0xfec467) }
        for k in -1...1 {
          gem(u + V3(0.23 * Float(k), 1.04, 0), V3(0.165, 0.21, 0.21), j == 1 ? 0x6deade : 0xff8256)
        }
      }
      for k in 0..<8 {
        let left = Float(k) * 0.58 - 2.32
        let a = V3(left, 3.18, 0.36)
        let u = V3(0.58, 0, 0)
        let v = V3(0, 0.86, -2.7)
        let col = k % 2 == 0 ? c : 0xffedb8
        quad(a, a + u, a + u + v, a + v, col)
        tri(a, a + u, a + u * 0.5 - up * 0.39, col)
      }
      pose()
    }
    for s: Float in [-1, 1] {
      var prev = V3(0, 6.8, -8)
      for n in 1...16 {
        let t = Float(n) / 16
        let a = V3(s * t * 11, 6.8 - 2.4 * sin(pi * t), -8 + t * 6)
        rod(prev, a, 0.036, 0.035, 0x382541, 4)
        if n % 3 == 0 {
          gem(a - up * 0.34, V3(0.29, 0.4, 0.27), n % 2 == 0 ? d.color : 0xffbb53, 0.78)
        } else {
          tri(prev, a, (prev + a) * 0.5 - up * 0.71, n % 2 == 0 ? accent : 0xffcb6b)
        }
        prev = a
      }
    }
  }
  mutating func wilderness(_ d: Domain) {
    var rng = Random(527)
    let sea = d == .coral
    for route in d.routes {
      let n = route.count
      let a = route[n - 2]
      let b = route[n - 1]
      if length(b - a) > 25 { pass(d, a + (b - a) * 0.49, yaw(b - a)) }
    }
    if d == .kitsu { return }
    // The suspended coral shelves and the stepped spires have different silhouettes.
    for k in 0..<28 {
      let a = tau * Float(k) / 28
      let u = dir(a)
      let p = xyz(u * rng.range(75, d.oldRim(u) - 18), -1.4)
      if (d.stations + d.camps).contains(where: { length(xz(p) - $0) < 24 }) { continue }
      if sea {
        let root = p + up * rng.range(19, 43)
        let size = rng.range(4, 8)
        post(root, size * 1.65, 0.1, size, 0x34456c, 6)
        let top = root + up * size * 1.65
        post(top, 0.86, size, size * 1.04, 0x51e1ba, 6, 0.28)
        for j in 0..<4 {
          let v = xyz(dir(Float(j) * 1.57))
          let h = top + v * size * 0.87
          rod(h, h - up * size * 1.2, 0.26, 0.035, 0x4cebd1, 4, 0.67)
          gem(
            top + v * size * 0.46 + up * 1.86, V3(1.42, 3.66, 1.58),
            j % 2 == 0 ? 0xe665a9 : 0x9aeed5, 0.39)
        }
      } else {
        let size = rng.range(6, 15)
        for j in 0..<4 {
          let r = size * (1 - Float(j) * 0.19)
          let base = p + up * Float(j) * size * 0.63
          post(base, size * 0.69, r, r * 0.77, 0x913e3b, 5)
          post(base + up * size * 0.61, 0.53, r * 0.89, r * 0.92, 0xe68c4b, 5)
        }
        post(p + up * size * 2.62, 6.5, 1.5, 0, 0xffb23e, 5, 0.73)
      }
    }
    for k in 0..<1420 {
      let v = dir(rng.range(0, tau))
      let p = v * (sqrt(rng.next()) * (d.oldRim(v) - 4))
      if length(p) < 21 || d.stations.contains(where: { length($0 - p) < 14 }) { continue }
      let c = sea ? [0x46bb93, 0x6288df, 0x52edce][k % 3] : [0xd99443, 0xff7e45, 0xffcd67][k % 3]
      let root = xyz(p, -0.19)
      for j in 0..<5 {
        let f = xyz(dir(Float(j) * 1.25))
        let tip = root + f * rng.range(0.43, 1.09) + up * rng.range(0.37, 1.27)
        tri(root, root + cross(up, f) * 0.38, tip, c, 0.16)
      }
      if k % 4 == 0 {
        gem(root + up * 0.63, V3(0.21, 0.32, 0.22), sea ? 0xff82a4 : 0xffdf86, 0.64, 4)
      }
    }
  }
}
