import Foundation
import simd

extension Mesh {
  mutating func village() {
    for i in 0..<6 {
      let along = xyz(World.axis(i))
      let side = xyz(World.lateral(i))
      minePass(i)
      for s: Float in [-1, 1] { lantern(along * 12.6 + side * s * 3.25, 1) }
    }
    hall(false)
    hall(true)
  }
  mutating func landscape() {
    horizons()
    atelier(V2(-10.4, -2.7), 0x6cebbc)
    var r = Random(1081)
    highlands(.kitsu)
    for i in 0..<6 {
      let region = World.regions[i]
      let v = xyz(World.axis(i))
      let u = xyz(World.lateral(i))
      for j in 5..<51 {
        let a = v * Float(j) * 2 - up * 0.034
        let b = a + v * 2
        let color =
          j < 11 ? 0xc99d6c : [0xc79a5d, 0x894c39, 0xe9f1ea, 0xb09c5a, 0xf3c17a, 0x875986][i]
        quad(a - u * 2.2, b - u * 2.2, b + u * 2.2, a + u * 2.2, color)
        for sign: Float in [-1, 1] {
          let left = u * sign * 2.1
          quad(a + left, b + left, b + left + u * sign * 0.26, a + left + u * sign * 0.26, 0x96634e)
          if j % 8 == 0 { lantern(a + u * 3.2 * sign, 1) }
        }
        let p = a + v + u * r.range(-1.4, 1.4) + up * 0.032
        quad(p + v * 0.43, p + u * 0.8, p - v * 0.32, p - u * 0.7, 0xffdf94, 0.12)
      }
      let c = xyz(World.boss(i))
      for j in 0..<12 {
        let a = xyz(dir(Float(j) * tau / 12))
        let p = c + a * 12.3
        if dot(a, v) > -0.91 {
          let h = r.range(2.3, 6.1)
          post(p - up * 0.15, h, 0.86, 0.54, 0x453955, 5)
          post(p + up * (h - 0.66), 0.24, 0.71, 0.71, region.accent, 5, 1)
          gem(p + up * (h + 0.4), V3(0.49, 0.82, 0.49), region.accent, 0.84, 5)
        }
      }
      ring(c + up * 0.058, 11.78, 0.21, region.accent, 0.65, 90)
      ring(c + up * 0.058, 11.23, 0.08, region.accent, 0.5, 90)
      // Each shrine has its own skyline.
      let b = c + v * 16
      if i == 0 || i == 3 {
        for level in 0..<4 {
          let n = Float(level)
          post(b + up * n * 3.2, 3.13, 4.9 - n * 0.54, 4.7 - n * 0.54, 0xad3a29, 4)
          post(b + up * (n * 3.2 + 2.21), 0.23, 7.3 - n * 0.52, 7.15 - n * 0.52, 0xffbf50, 4)
          post(b + up * (n * 3.2 + 2.42), 1.77, 7.5 - n * 0.52, 1.4, 0x33344f, 4)
        }
        post(b + up * 13, 4, 1.1, 0, 0xffce66)
      } else if i == 1 {
        post(b - up * 0.8, 14, 12, 4.4, 0x4f3347, 9)
        post(b + up * 12.4, 1.2, 5.1, 4.39, 0xff6029, 9, 1.2)
        for j in 0..<7 {
          gem(b + up * (14 + Float(j) * 1.8) + u * Float(j) * 0.4, V3(3, 2.3, 3), 0x71525d)
        }
      } else {
        for j in -3...3 {
          let p = b + u * Float(j) * 2.52
          let h = Float(18 - abs(j) * 4)
          rod(p - up, p + up * h + u * Float(j), 2.74, 0, region.tint, 5, 0.22)
        }
      }
    }
    for b in World.props where b.style >= 0 && b.style < 8 {
      let base = xyz(b.pos, -0.16)
      let s = b.scale
      switch b.style {
      case 0, 3:
        if b.style == 3 { tint = V3(0.41, 1.67, 1.9) }
        tree(base, s, Int(r.next() * 3), &r)
        tint = V3(repeating: 1)
      case 2:
        post(base, 3 * s, 0.37 * s, 0.24 * s, 0x503b49)
        for j in 0..<3 {
          let y = Float(j) * 1.5 + 1
          post(base + up * y * s, 3.7 * s, (2.52 - y * 0.31) * s, 0, 0x285966)
          post(base + up * (y + 0.39) * s, 3.45 * s, (2.31 - y * 0.31) * s, 0, 0xfaffff)
        }
      case 1, 5:
        let col = World.regions[b.style].accent
        for j in -1...1 {
          let tip = base + V3(Float(j) * 1.48, r.range(2.5, 6), 0) * s
          rod(base, tip, 0.93 * s, 0.25 * s, b.style == 1 ? 0x392f42 : 0x442067, 5)
          rod(tip - up * 1.28 * s, tip + up * 0.53 * s, 0.47 * s, 0, col, 5, 0.77)
        }
      case 4:
        post(base, 4 * s, 1.04 * s, 0.92 * s, 0xb96938, 5)
        post(base + up * 3.64 * s, 0.73 * s, 1.36 * s, 1.26 * s, 0xe99d48, 5)
        post(base + up * 1.25 * s, 0.22 * s, 1.05 * s, 1.05 * s, 0xffce63, 5)
      default: gem(base, V3(1.85, 1.8, 1.58) * s, 0x645b66)
      }
    }
    for _ in 0..<8300 {
      let d = dir(r.range(0, tau))
      let p = d * sqrt(r.range(154, 16400))
      let zone = World.index(p)
      if length(p) > World.rim(p) || abs(dot(p, World.lateral(zone))) < 2.52
        || abs(length(p) - 71) < 2.18
      {
        continue
      }
      let a = xyz(p, -0.114)
      let v = xyz(dir(r.range(0, tau)))
      let c = World.regions[zone].accent
      tri(a - v * 0.09, a + v * 0.09, a + up * r.range(0.24, 0.69) + v * 0.21, c)
      tri(a - v * 0.13, a + v * 0.09, a + up * r.range(0.18, 0.53) - v * 0.17, c)
    }
  }
}
