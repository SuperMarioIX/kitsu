import Foundation
import simd

extension Mesh {
  mutating func armorMesh(_ hero: Profile, _ t: Float) {
    let s = hero.suit
    let light = s.tint
    let base = s.metal
    if s != .linen {
      let trim = 0xffc251
      post(up * 0.43, 0.59, 0.395, 0.457, base, 9)
      for j in 0...2 {
        let f = Float(j)
        post(up * (0.42 + 0.168 * f), 0.139, 0.468 - 0.02 * f, 0.43 - 0.015 * f, base, 9)
        post(up * (0.42 + 0.168 * f), 0.035, 0.477 - 0.02 * f, 0.475 - 0.02 * f, light, 9, 0.57)
      }
      for d: Float in [-1, 1] {
        for k in 0..<3 {
          let f = Float(k)
          let p = V3(d * (0.47 - f * 0.036), 0.826 + f * 0.097, 0)
          box(p, V3(0.375, 0.124, 0.53), base, 0, -d * 0.21)
          box(p - up * 0.053, V3(0.396, 0.037, 0.56), trim, 0.4, -d * 0.21)
        }
        if s.i >= 2 {
          let p = V3(d * 0.525, 1.09, -0.08)
          rod(p, p + V3(0.216 * d, 0.283, -0.102), 0.1, 0, light, 5, 0.75)
        }
        if s.i >= 3 {
          let peak = V3(d * 0.57, 1.87, -0.25)
          rod(V3(d * 0.31, 1.61, -0.32), peak, 0.118, 0.083, base, 5)
          rod(peak, peak + V3(d * 0.16, 0.4, -0.07), 0.096, 0, light, 5, 0.86)
          let start = V3(0.33 * d, 1.021, -0.424)
          let tail = V3(d * 0.48, 0.31, -0.75 + sin(t * 4) * 0.11)
          let end = V3(d * 0.13, 0.41, -0.64)
          if detailed {
            // A rippling split cloak, pinned at the shoulders with a threaded border.
            func cloth(_ x: Float, _ y: Float) -> V3 {
              let a = V3(0, 1, -0.44) + (start - V3(0, 1, -0.44)) * x
              let b = end + (tail - end) * x
              let wave = sin(x * 10 + t * 3.2 - y * 4) * 0.049 * y
              return a + (b - a) * y + V3(d * 0.036 * sin(y * pi), 0.05 * y * y * sin(x * pi), wave)
            }
            for j in 0..<6 {
              let u = Float(j) / 6
              let v = Float(j + 1) / 6
              for k in 0..<5 {
                let a = Float(k) / 5
                let b = Float(k + 1) / 5
                quad(cloth(u, a), cloth(v, a), cloth(v, b), cloth(u, b), base)
              }
              rod(cloth(u, 1), cloth(v, 1), 0.019, 0.019, trim, 5, 0.57)
              rod(cloth(1, u), cloth(1, v), 0.022, 0.022, light, 5, 0.68)
              rod(cloth(0.75, u), cloth(0.75, v), 0.009, 0.009, trim, 4, 0.58)
            }
          } else {
            quad(start, tail, end, V3(0, 1, -0.44), base)
            rod(start, tail, 0.027, 0.022, light, 4, 0.65)
          }
        }
      }
      if s == .abyss {
        for j in 0..<8 {
          let a = Float(j) * pi / 4 + t
          let p = xyz(dir(a) * 0.49, 2.41 + 0.05 * sin(2 * t))
          rod(p, p + up * (j % 2 == 0 ? 0.34 : 0.17), 0.069, 0, light, 5, 1.05)
        }
      }
    }
    if let seal = hero.seal {
      let p = V3(0, 0.815, -0.585)
      box(p, V3(0.303, 0.303, 0.075), 0x181a3a, 0, pi / 4)
      box(p - V3(0, 0, 0.05), V3(0.205, 0.205, 0.074), seal.tint, 0.97, pi / 4)
      gem(p - V3(0, 0, 0.11), V3(repeating: 0.067), 0xffebbc, 1.23)
    }
  }
  mutating func citadel(_ g: Arena) {
    guard let raid = g.trial else { return }
    let t = g.t
    for j in 0..<12 {
      let d = xyz(dir(Float(j) * tau / 12))
      let p = d * 25 + up * (6 + 1.31 * sin(t + Float(j)))
      post(p - up * 9, 9, 0.1, 1.99, 0x181d3d, 5)
      post(p, 0.21, 2, 2, 0x6be7ff, 5, 1.16)
      gem(p + up * 2.26, V3(0.83, 2.09, 0.83), 0xbd6bff, 1.16, 6)
    }
    if !raid.stars.isEmpty {
      let warning = 17.0 * raid.starTime / (9 - Float(raid.phase))
      ring(up * 0.16, max(0.22, warning), 0.163, 0xff3157, 1.12)
    }
    for v in raid.stars {
      let p = xyz(v, 1.34 + 0.18 * sin(t * 4))
      ring(xyz(v, 0.15), 2.5, 0.185, 0xffce55, 1.23)
      post(xyz(v, 0.25), 8, 0.064, 0.044, 0xffd054, 5, 1.09)
      for j in 0..<8 {
        let a = Float(j) * tau / 8 + t * 2
        let d = V3(cos(a), sin(a), 0)
        rod(p, p + d * (j % 2 == 0 ? 1.2 : 0.69), 0.241, 0, 0xffce48, 5, 1.2)
      }
    }
    if let boss = g.monsters.first, boss.life > 0 {
      if !raid.stars.isEmpty {
        for n in 0..<9 {
          let d = xyz(dir(Float(n) * tau / 9 + t))
          let p = xyz(boss.pos, 2.39) + d * 3.06
          gem(p, V3(0.49, 1.85, 0.49), 0x55d3ff, 0.84, 4)
        }
      }
      if raid.broken > 0 { ring(xyz(boss.pos, 0.21), 2.4, 0.17, 0x66ffc8, 1.18) }
    }
  }
  mutating func kingOfNight(_ e: Foe, _ t: Float) {
    let phase = min(3, Int((1 - e.life / e.maxLife) * 4))
    let dark = 0x181635
    let gilt = 0xffc85a
    let c = [0x61dcff, 0xb987ff, 0xff69ad, 0xff503f][phase]
    pose(xyz(e.pos), e.face, e.size)
    flash = e.flash * 3.6
    let root = up * (1.16 + 0.061 * sin(2 * t))
    let head = root + up * 0.826
    post(root - up * 1.04, 1.3, 0.83, 0.41, dark, 9)
    post(root - up * 0.96, 0.081, 0.86, 0.85, c, 9, 1.03)
    gem(root, V3(0.72, 0.73, 0.47), 0x483569)
    gem(head, V3(0.48, 0.53, 0.44), dark)
    for d: Float in [-1, 1] {
      for k in 0..<5 {
        let f = Float(k)
        let x = root + V3(d * (0.57 + f * 0.04), 0.42 - f * 0.14, -0.34)
        let tip = x + V3(d * (1.86 - 0.17 * f), 1.47 - 0.57 * f + 0.18 * sin(t * 2 + f), -0.37)
        let center = (tip + x) / 2
        quad(x, center + up * 0.205, tip, center - up * 0.19, 0x36224e)
        rod(center + up * 0.205, tip, 0.049, 0, c, 5, 1.04)
        gem(center + V3(0, 0, 0.07), V3(0.062, 0.158, 0.079), gilt, 0.86)
      }
      let shoulder = root + V3(d * 0.63, 0.26, 0)
      let hand = root + V3(d * 0.982, -0.22 + sin(t * 2 + d) * 0.21, 0.44)
      rod(shoulder, hand, 0.25, 0.17, dark)
      gem(shoulder, V3(0.45, 0.341, 0.474), 0x302347)
      rod(shoulder, shoulder + V3(0.29 * d, 0.59, 0), 0.179, 0, gilt, 5, 0.71)
      gem(hand, V3(repeating: 0.218), gilt)
      let blade = hand + up * 0.4
      rod(hand - up * 0.32, blade, 0.056, 0.061, dark)
      rod(blade, blade + V3(0.55 * d, 1.06, 0), 0.152, 0, c, 5, 1.01)
      box(head + V3(0.186 * d, 0, 0.39), V3(0.249, 0.058, 0.064), c, 1.27, d * 0.34)
      rod(head + V3(0.32 * d, 0.19, 0), head + V3(0.73 * d, 0.97, -0.18), 0.178, 0, gilt)
      rod(root + V3(0, 0, 0.49), shoulder + V3(0, 0, 0.39), 0.064, 0.039, gilt)
    }
    for k in -2...2 {
      let p = head + V3(Float(k) * 0.133, 0.31, 0.248)
      rod(p, p + up * (0.67 - Float(abs(k)) * 0.16), 0.099, 0, gilt, 5, 0.77)
    }
    gem(root + V3(0, 0.04, 0.47), V3(0.221, 0.343, 0.203), c, 1.18)
    ring(head + up * 0.63, 1.035, 0.052, c, 1, 40)
    pose()
  }
}

extension Mesh {
  mutating func solarAegis(_ g: Arena, _ t: Float) {
    guard g.profile.ascArmor else { return }
    let sun = Arena.solarTint
    for s: Float in [-1, 1] {
      let shoulder = V3(0.53 * s, 1.03, -0.215)
      for j in 0..<3 {
        let h = Float(j) * 0.12
        let p = shoulder - up * h
        let tip = p + V3(s * (0.37 - h), 0.24, -0.19)
        rod(p, tip, 0.091, 0.018, sun, 5, 0.8)
        gem(tip, V3(0.043, 0.072, 0.043), 0xffecb4, 1.0, 4)
      }
    }
    guard g.shieldHP > 0 else { return }
    let power = g.shieldHP / Arena.shieldStrength
    let spin = t * 0.85
    let r = 1.43 + 0.14 * power
    ring(up * 0.08, r, 0.042, sun, 1.05, 36)
    for i in 0..<6 {
      let angle = Float(i) * tau / 6 + spin
      let n = xyz(dir(angle))
      let tangent = cross(up, n)
      let origin = n * r + up * (1 + 0.12 * sin(3 * t + Float(i)))
      let accent = i % 2 == 0 ? sun : 0xfff2aa
      let top = origin + up * 0.45
      let bottom = origin - up * 0.60
      for side: Float in [-1, 1] {
        let corner = origin + tangent * side * 0.36 + up * 0.21
        let waist = corner - up * 0.44
        rod(top, corner, 0.024, 0.042, accent, 4, 0.75)
        rod(corner, waist, 0.042, 0.026, sun, 4, 0.76)
        rod(waist, bottom, 0.026, 0.01, accent, 4, 1.0)
      }
      gem(origin, V3(0.096, 0.218, 0.096) * power, 0xffb030, 1.13, 5)
    }
  }
}
