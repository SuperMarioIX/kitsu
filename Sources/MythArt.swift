import AppKit
import simd

extension Mesh {
  mutating func artifact(_ w: Weapon, _ p: V3, _ t: Float) {
    let c = w.hue
    let gold = 0xffd872
    let dark = 0x241d39
    switch w {
    case .anchor:
      let a = p + V3(-0.46, 1.05, 0.14)
      rod(p - up * 0.48, a, 0.055, 0.09, gold)
      for d: Float in [-1, 1] {
        let b = a + V3(0.53 * d, -0.18, 0)
        rod(a, b, 0.19, 0.13, dark)
        rod(b, b + V3(-0.16 * d, -0.43, 0), 0.18, 0, c, 5, 1)
      }
      gem(a, V3(repeating: 0.19), c, 1.18)
    case .petals, .coral:
      for d: Float in [-1, 1] {
        let origin = V3(d * abs(p.x), p.y, p.z)
        let v = V3(d * 0.43, 0.62, 0.65)
        rod(origin - v * 0.24, origin + v * 0.19, 0.045, 0.05, dark)
        gem(origin + v * 0.19, V3(0.19, 0.1, 0.13), gold)
        if w == .coral {
          for j in 0...2 {
            let a = origin + v * Float(j + 1) * 0.22
            let end = a + V3(d * 0.35, 0.26, 0)
            rod(a, end, 0.069, 0, c, 6, 0.9)
            gem(end, V3(repeating: 0.079), 0xffbba7, 1)
          }
        }
        rod(origin + v * 0.19, origin + v, 0.123, 0, c, 5, 1)
        rod(origin + v * 0.2, origin + v * 1.08, 0.051, 0, 0xffeeee, 4, 1.16)
      }
    case .inferno:
      let v = V3(-0.28, 0.94, 0.23)
      let a = p + v * 0.98
      rod(p - v * 0.7, a, 0.048, 0.067, 0x65142a)
      for i in 0...4 { gem(a - v * Float(i) * 0.2, V3(0.076, 0.05, 0.076), gold) }
      let b = a + v * 0.5
      rod(a, b, 0.09, 0.18, gold)
      rod(b, b + V3(-0.24, 0.51, 0.14), 0.19, 0, c, 5, 1.14)
      for k in 0..<5 {
        let angle = t * 6 + Float(k)
        gem(
          b + V3(sin(angle), sin(t * 2 + angle), cos(angle)) * 0.23, V3(0.044, 0.14, 0.044), c, 1.32
        )
      }
    case .chain:
      var prev = p
      for j in 1...13 {
        let f = Float(j) * 0.1
        let a = p + V3(-f, 0.34 * sin(3 * f + t * 3) + f * 0.48, 0.2 * sin(4 * f + t))
        rod(prev, a, 0.041, 0.041, j % 2 == 0 ? c : gold, 5, 0.8)
        prev = a
      }
      gem(prev, V3(repeating: 0.23), dark)
      for j in 0..<7 {
        rod(prev, prev + xyz(dir(Float(j) * tau / 7 + t * 2)) * 0.45, 0.13, 0, c, 5, 1.1)
      }
    case .zenith, .sunfall:
      let v = V3(-0.35, 0.91, 0.24)
      let side = V3(0.93, 0.35, 0)
      let a = p + v * 0.29
      rod(p - v * 0.33, a, 0.064, 0.061, dark)
      for d: Float in [-1, 1] {
        rod(a, a + side * d * 0.44 + v * 0.19, 0.136, 0, gold)
        let b = a + side * d * 0.17 + v * 1.16
        if w == .sunfall {
          for j in 0...3 {
            let root = a + v * Float(j + 1) * 0.25 + side * d * 0.17
            rod(root, root + side * d * 0.23 + v * 0.36, 0.096, 0, 0xff8131, 5, 0.94)
          }
        }
        rod(a + side * d * 0.12, b, 0.135, 0.138, w == .sunfall ? 0x842238 : 0x325584, 4)
        rod(b, a + v * 1.82, 0.137, 0, c, 4, 1.2)
      }
      rod(a, a + v * 1.76, 0.085, 0.02, c, 5, 1.33)
      gem(a, V3(repeating: 0.18), c, 1.1)
    default: break
    }
  }
  mutating func hiddenSeller(_ v: Realm, _ t: Float) {
    pose(xyz(v.stall), yaw(-v.stall))
    let c = v.signature.hue
    let dark = 0x201932
    ring(up * 0.09, 1.85, 0.057, c, 0.76)
    post(.zero, 1.55, 0.65, 0.31, dark, 9)
    post(up * 0.22, 0.106, 0.65, 0.62, c, 9, 0.78)
    gem(up * 1.72, V3(0.59, 0.63, 0.57), 0x3d2b57)
    gem(V3(0, 1.66, 0.31), V3(0.486, 0.44, 0.34), 0x0b1226)
    for d: Float in [-1, 1] {
      gem(V3(d * 0.16, 1.69, 0.638), V3(0.085, 0.05, 0.047), c, 1.4)
      rod(V3(d * 0.46, 1.93, 0), V3(d * 0.8, 2.42, 0), 0.18, 0, 0xffcf70)
      gem(V3(d * 0.49, 1.18, 0.17), V3(0.29, 0.34, 0.38), c, 0.36)
    }
    post(up * 2, 0.2, 0.94, 0.47, 0x422753, 8)
    post(up * 2.19, 0.08, 0.51, 0.43, c, 8, 0.67)
    post(up * 2.27, 0.55, 0.45, 0, dark, 8)
    post(V3(-1.24, 0, 0), 0.53, 0.71, 0.5, 0x483253)
    ring(V3(-1.24, 0.54, 0), 0.49, 0.066, c, 1.12)
    pose(xyz(v.stall, 1.46 + 0.12 * sin(t * 3)) + xyz(dir(yaw(-v.stall) + pi / 2)) * 1.25, t, 0.82)
    artifact(v.signature, .zero, t)
    pose()
  }
  mutating func monument(_ p: V3, _ s: Float, _ i: Int) {
    let c = Realm(i: i).hue
    switch i {
    case 3:
      for j in 0..<5 {
        let r = (1.95 - Float(j) * 0.27) * s
        post(
          p + up * Float(j) * 0.45 * s, 0.48 * s, r, r, j == 3 ? c : 0xbc683c, 4, j == 3 ? 0.87 : 0)
      }
      post(p + up * 2 * s, 4.7 * s, 0.75 * s, 0.45 * s, 0x693649, 4)
      post(p + up * 6.7 * s, 1.3 * s, 0.45 * s, 0, c, 4, 1)
      for j in 0..<3 { ring(p + up * (Float(j) * 0.36 + 3.9) * s, 0.68 * s, 0.048 * s, c, 1) }
    case 4:
      for j in -1...1 {
        let a = p + V3(Float(j) * 1.25, 0, 0) * s
        let h: Float = (j == 0 ? 10 : 5) * s
        post(a, h, s * 0.74, s * 0.62, 0x211844, 6)
        post(a + up * h, s * 2.6, 0.91 * s, 0, 0x6249bb, 6)
        for n in 1...4 {
          post(a + up * (h * Float(n) * 0.24), 0.16 * s, 0.74 * s, 0.74 * s, c, 6, 1)
        }
      }
      ring(p + up * 7 * s, 2.7 * s, 0.09 * s, 0x70caff, 1.12)
    default:
      for j in -3...3 {
        let f = Float(j)
        let a = p + V3(f * 0.52, 0, sin(f)) * s
        let b = a + V3(f * 0.65, 7 - abs(f) * 1.54, 0) * s
        rod(a, b, 0.92 * s, 0.32 * s, j % 2 == 0 ? 0x6bb7db : 0x5386c9, 5, 0.22)
        rod(b, b + V3(f * 0.29, 1.9, 0) * s, 0.39 * s, 0, 0xcffffe, 5, 0.83)
      }
    }
  }
  mutating func elder(_ i: Int, _ c: V3, _ t: Float, _ tone: Int) {
    let dark = 0x211932
    let trim = i == 3 ? 0xffca5c : i == 4 ? 0xb27aff : 0xb6efff
    gem(c, V3(0.79, 0.98, 0.72), dark)
    gem(c + V3(0, 0, 0.6), V3(0.32, 0.55, 0.22), tone, 1.12)
    for d: Float in [-1, 1] {
      for j in 0..<7 {
        let f = Float(j) / 6
        let a = c + V3(d * (0.46 + f * 0.39), 0.33 - f * 0.92, -0.22)
        let b = c + V3(d * (2.55 - f * 1.14), 1.84 - f * 2.55 + 0.43 * sin(t * 3 + f), -0.8)
        rod(a, b, 0.245, 0.012, j % 2 == 0 ? trim : dark, 5, 0.54)
      }
      if i == 3 { box(c + V3(d * 0.77, -1.12, 0.4), V3(0.58, 1.94, 0.8), 0xb76739) }
    }
    if i == 4 {
      for j in 0..<9 {
        let a = c + xyz(dir(t * 1.7 + tau * Float(j) / 9)) * 1.42
        rod(a, a - up * 1.93, 0.21, 0, tone, 5, 0.81)
      }
    }
    let heads = i == 5 ? 1 : 0
    for j in -heads...heads {
      let h = c + V3(Float(j) * 1.09, 1.06 + 0.18 * sin(t * 2 + Float(j) * 2), 0.5)
      rod(c, h, 0.32, 0.37, dark)
      gem(h, V3(0.61, 0.58, 0.59), i == 3 ? 0x964720 : dark)
      for d: Float in [-1, 1] {
        rod(h + V3(d * 0.28, 0.21, 0), h + V3(d * 0.61, 1.12, -0.45), 0.24, 0, trim, 5, 0.76)
        gem(h + V3(d * 0.22, 0.05, 0.512), V3(0.14, 0.071, 0.089), tone, 1.4)
      }
      if i == 5 { gem(h + V3(0, -0.22, 0.52), V3(0.4, 0.17, 0.51), 0x4568b2) }
      if i == 3 { ring(h + up * 0.83, 0.82, 0.085, trim, 1.34) }
    }
    pose()
  }
}

extension Mesh {
  mutating func weaponTrail(_ trail: WeaponTrail) {
    let f = trail.age / 0.78
    let c = trail.weapon.hue
    let a = xyz(trail.center, 0.15)
    let n = trail.strong ? 16 : 9
    let width: Float = trail.strong ? 7.5 : 4
    let height = sin(pi * f)
    for j in 0..<n {
      let phase = tau * Float(j) / Float(n)
      let radial = xyz(dir(phase))
      let edge = a + radial * (width * (0.42 + 0.58 * f))
      switch trail.weapon {
      case .anchor:
        let p = edge + up * (height * 1.72)
        let q = p + xyz(dir(phase + pi / 2)) * 0.83
        rod(p, q - up * height, 0.16 * height, 0, c, 4, 1.2)
      case .petals, .coral:
        let p = a + xyz(dir(phase + f * 4)) * width + up * (1.47 + sin(phase * 3 + f * 6))
        rod(p, p + up * 1.24 + radial, 0.26 * height, 0, c, 5, 1.3)
      case .inferno:
        let origin = xyz(trail.from, 0.13)
        let p = trail.strong ? edge : origin + (a - origin) * Float(j) / Float(n - 1)
        rod(
          p, p + up * (height * (3 + sin(phase * 5) * 1.6)) + radial * 0.33, 0.55 * height, 0, c, 6,
          1.32)
      case .hourglass, .falcon:
        let p = a + radial * (width * 0.93)
        rod(p, p + up * height, 0.075, 0.075, c, 5, 1)
        if j == 0 {
          ring(a, width, 0.12 * height, c, 1)
          rod(a, a + xyz(dir(-f * tau)) * width * 0.89, 0.08, 0.1, c, 5, 1)
          rod(a, a + xyz(dir(f * pi)) * width * 0.5, 0.09, 0.1, 0xffffff, 5, 1)
        }
      case .chain:
        let p = edge + up * 7 * height
        let mid = edge + up * height * 3.3 + xyz(dir(phase + f * 38))
        rod(edge, mid, 0.16 * height, 0.083, c, 5, 1.1)
        rod(mid, p, 0.082, 0.081, c, 5, 1.3)
      case .zenith, .sunfall:
        let tip = edge + up * height * (3 + cos(phase * 4)) + radial
        rod(edge, tip, 0.6 * height, 0, c, 5, 0.81)
        rod(edge, tip - up * 0.15, 0.3 * height, 0, 0xeaffff, 5, 1.2)
      default: break
      }
    }
  }
}
