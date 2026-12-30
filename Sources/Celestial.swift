import Foundation
import simd

extension Mesh {
  mutating func mantle(_ race: Race, _ t: Float) {
    let c = race.color
    switch race {
    case .human: return
    case .golem, .wolfkin, .vampire, .sylph, .ronin, .drake, .oracle, .phoenix, .kitsune:
      let n = 2 + (race.i - 6) % 3
      for d: Float in [-1, 1] {
        for j in 0..<n {
          let f = Float(j) / Float(n)
          let a = V3(d * 0.26, 1 - f * 0.3, -0.22)
          let v = V3(d * (0.7 - f * 0.33), 0.65 - f + 0.17 * sin(t * 4 + f * 4), -0.5)
          if race == .kitsune || race == .wolfkin {
            let root = a - up * 0.43
            rod(root, root + v - up * 0.16, 0.1, 0.215, c, 6, 0.49)
            rod(root + v - up * 0.16, root + v * 1.27, 0.22, 0, 0xffedee)
          } else if race == .golem || race == .ronin {
            box(
              a + V3(d * 0.21, 0.11 - f * 0.22, 0), V3(0.43, 0.16, 0.5), j % 2 == 0 ? c : 0x3a3044,
              0.26)
          } else {
            rod(a, a + v, 0.143, 0, c, 5, 0.94)
          }
        }
      }
      if race == .oracle || race == .sylph { ring(up * 2.27, 0.51, 0.041, c, 1.07) }
      if race == .ronin { post(up * 1.81, 0.37, 0.79, 0.09, 0x382438, 10) }
    case .zombie:
      box(V3(0, 1.46, -0.441), V3(0.71, 0.15, 0.09), 0x45775c, 0, -0.25)
      for i in -1...1 {
        box(V3(Float(i) * 0.132, 1.46 - Float(i) * 0.033, -0.508), V3(0.034, 0.172, 0.04), c, 0.41)
      }
      for i in 0..<6 {
        let f = t + Float(i) * 0.46
        gem(
          V3(0.37 * sin(f * 6), 1 + f.truncatingRemainder(dividingBy: 1), -0.51),
          V3(repeating: 0.035), c, 0.78)
      }
    case .mutant, .demon:
      for d: Float in [-1, 1] {
        let root = V3(0.35 * d, 1.52, -0.18)
        let bend = root + V3(0.34 * d, 0.32, -0.07)
        rod(root, bend, 0.155, 0.11, race == .demon ? 0x3e142c : 0x134265)
        rod(bend, bend + V3(-0.04 * d, 0.42, -0.13), 0.116, 0, c, 5, 0.88)
        if race == .mutant {
          for j in 0..<3 {
            let a = V3(d * (0.18 + Float(j) * 0.13), 1.03, -0.27)
            rod(a, a + V3(0.31 * d, 0.28, -0.33), 0.084, 0, c, 4, 0.71)
          }
        } else {
          let start = V3(d * 0.34, 0.97, -0.19)
          let tip = V3(d * 1.04, 1.42 + 0.07 * sin(t * 4), -0.44)
          tri(start, tip, V3(d * 0.68, 0.72, -0.4), 0x7e1b38)
          rod(start, tip, 0.047, 0.016, c, 4, 0.65)
        }
      }
    case .leviathan:
      for s: Float in [-1, 1] {
        let a = V3(0.48 * s, 1.66, -0.05)
        let b = a + V3(0.31 * s, 0.42, -0.29)
        rod(a, b, 0.22, 0.13, 0x254569)
        rod(b, b + V3(-0.08 * s, 0.51, 0.12), 0.134, 0, c, 6, 0.94)
        for j in 0...3 {
          let origin = V3(0.39 * s, 1.42 - Float(j) * 0.25, -0.29)
          let end = origin + V3(0.62 * s, 0.23 + 0.09 * sin(t * 4), -0.52)
          tri(origin, end, origin - up * 0.42, 0x3276a5)
          rod(origin, end, 0.065, 0, c, 5, 1)
        }
      }
    case .angel, .divine, .seraph, .primordial:
      if race == .primordial {
        for j in 0..<7 {
          let phase = Float(j) * tau / 7 + t * 1.2
          let a = xyz(dir(phase) * 0.69, 2.41 + 0.12 * sin(2 * t + phase))
          gem(a, V3(0.11, 0.22, 0.115), c, 0.76)
        }
      }
      if race == .seraph {
        ring(up * 2.66, 0.62, 0.037, 0xffd360, 1.06)
        for s: Float in [-1, 1] {
          for j in 0..<6 {
            let k = Float(j) / 6
            rod(
              V3(0.32 * s, 1.37, -0.29),
              V3(s * (1.5 - k * 0.46), 2.23 - k * 0.63 + 0.09 * sin(t * 5), -0.44), 0.148, 0,
              0xffcb65, 5, 0.84)
          }
        }
      }
      ring(up * (2.43 + 0.04 * sin(t * 3)), 0.42, 0.072, c, 1.18, 28)
      let n = race == .divine || race == .primordial ? 7 : 4
      for d: Float in [-1, 1] {
        for j in 0..<n {
          let k = Float(j) / Float(n)
          let start = V3(d * 0.26, 1.04 - 0.24 * k, -0.27)
          let end = start + V3(d * (1 - k * 0.45), 0.59 - k * 0.95 + 0.126 * sin(5 * t), -0.3)
          rod(start, end, 0.11, 0, c, 4, 0.74)
        }
        if n == 7 {
          gem(V3(d * 0.76, 1.94 + 0.13 * sin(t * 4), -0.13), V3(0.12, 0.22, 0.09), c, 1.08)
        }
      }
    }
  }
  mutating func throne(_ g: Arena) {
    let t = g.t
    if g.apex { citadel(g) }
    post(-up * 1.28, 1.28, 19, 19, g.apex ? 0x152341 : 0x28223d, 80)
    for r: Float in [3, 7.4, 10, 12.6, 17, 18] {
      ring(up * 0.026, r, 0.112, 0x9b6898, 0.49, 96)
    }
    for j in 0..<24 {
      let a = Float(j) * tau / 24
      let v = xyz(dir(a))
      let w = cross(up, v)
      let inner = v * 3 + up * 0.014
      let outer = v * 17.75 + up * 0.014
      quad(inner, outer, outer + w * 0.055, inner + w * 0.055, 0x886080)
      let p = outer + up * 0.012
      quad(p - v * 1.16, p + w * 0.42, p + v * 0.56, p - w * 0.42, 0xffbd60, 0.77)
      if j % 2 == 0 {
        let p = v * 18.69
        post(p, 4.9, 0.87, 0.44, 0x483253, 6)
        post(p + up * 4.54, 0.14, 0.64, 0.64, 0xffb94e, 6, 1.06)
        gem(p + up * (6 + 0.27 * sin(t * 2 + a)), V3(0.61, 1.06, 0.61), 0xc363ff, 0.98, 6)
      }
      let far = v * (34 + Float(j % 4) * 4)
      post(far - up * 15, 16 + abs(sin(a * 3)) * 10, 4, 0.26, 0x372147, 6)
    }
    ring(up * 0.048, 17.1, 0.16, 0xffcb5b, 0.91)
    for j in 0..<140 {
      let f = Float(j)
      let p = xyz(dir(2.4 * f + t * 0.013) * 28, 8 + sin(f * 53) * 10)
      gem(p, V3(repeating: 0.041 + 0.034 * sin(3 * t + f)), 0xffe7ae, 1.4, 4)
    }
    if let raid = g.trial {
      for h in raid.hazards {
        let p = xyz(h.center, 0.098)
        let r = h.radius
        let flash: Float = 0.72 + 0.22 * sin(18 * t)
        let col = 0xff3027
        if h.ring {
          for i in 0...6 { ring(p, r - 2.55 + Float(i) * 0.85, 0.18, col, flash) }
        } else {
          ring(p, r, 0.19, col, flash)
          ring(p + up * 0.01, r * clamp(1 - h.delay / 1.24, 0.05, 1), 0.14, 0xff8548, 0.98)
          for i in 0..<8 {
            let v = xyz(dir(Float(i) * tau / 8 + t))
            let w = cross(up, v)
            tri(
              p + v * (r - 1.24), p + v * (r - 0.34) - w * 0.25, p + v * (r - 0.34) + w * 0.25, col,
              0.8)
          }
        }
      }
    }
  }
  mutating func asterion(_ e: Foe, _ t: Float) {
    let phase = e.life / e.maxLife
    let light = phase > 0.67 ? 0xffbd3d : phase > 0.33 ? 0xcc61ff : 0xff354c
    let dark = 0x26152f
    let metal = 0x533159
    pose(xyz(e.pos, 0.25 + 0.16 * sin(t * 2.5)), e.face, 2.25)
    flash = e.flash * 1.66
    let c = up * 1.18
    for i in 0..<40 {
      let a = Float(i) * tau / 40 + t * 0.29
      let b = a + tau / 40
      let v = V3(cos(a), sin(a), 0)
      let w = V3(cos(b), sin(b), 0)
      let p = c + V3(0, 0.15, -0.42)
      if i % 5 != 0 { quad(p + v * 1.21, p + v * 1.14, p + w * 1.14, p + w * 1.21, light, 1.12) }
      if i % 5 == 0 { gem(p + v * 1.18, V3(repeating: 0.097), 0xffec9b, 1.14) }
    }
    post(up * 0.05, 1.27, 0.19, 0.66, dark, 7)
    gem(up * 1.17, V3(0.71, 0.63, 0.55), metal)
    gem(c + V3(0, -0.12, 0.48), V3(0.24, 0.39, 0.18), light, 1.22, 4)
    gem(c + V3(0, 0.68, 0), V3(0.54, 0.58, 0.45), dark)
    for d: Float in [-1, 1] {
      let shoulder = c + V3(d * 0.51, 0.21, 0)
      for i in 0..<7 {
        let f = Float(i) / 6
        let v = shoulder + V3(d * (1.51 - f * 0.41), 1.16 - f * 1.87 + 0.16 * sin(t * 3), -0.15)
        rod(shoulder, v, 0.161, 0, metal, 4)
        rod(shoulder + V3(d * 0.24, 0, 0.11), v + up * 0.04, 0.039, 0.011, light, 4, 1.04)
      }
      gem(shoulder, V3(0.37, 0.32, 0.39), 0xb17743)
      let fist = c + V3(d * 0.84, -0.39 + 0.18 * sin(t * 4), 0.31)
      rod(shoulder, fist, 0.22, 0.136, dark)
      gem(fist, V3(repeating: 0.248), metal, 0, 5)
      post(fist - up * 0.065, 0.086, 0.256, 0.256, light, 6, 1.05)
      let horn = c + V3(0.32 * d, 0.86, 0.02)
      rod(horn, horn + V3(0.29 * d, 0.73, -0.06), 0.214, 0, 0xe0a753, 5)
      box(c + V3(0.19 * d, 0.68, 0.35), V3(0.29, 0.077, 0.12), light, 1.23, 0.39 * d)
      rod(c + V3(0.32 * d, 0.64, 0.25), c + V3(0.18 * d, 0.27, 0.36), 0.086, 0, 0xffbd4b, 4)
    }
    gem(c + V3(0, 1.08, 0.18), V3(0.137, 0.29, 0.12), light, 1.04, 4)
    pose()
  }
  mutating func skillArt(_ g: Arena) {
    for s in g.casts {
      let c = xyz(s.point)
      let q = s.p.shade
      let d = s.duration - s.life
      let t = g.t
      let col = g.profile.evolved(s.p) ? 0x90faff : q
      if s.slot == 2 || s.slot == 4 || s.slot == 0 {
        let r: Float = s.slot == 4 ? 4 : 1.49
        for j in 0..<7 {
          let a = t * 3 + Float(j) * tau / 7
          let v = xyz(dir(a))
          let ctr = c + v * r + up * (1.14 + 0.26 * cos(a * 3))
          let w = cross(up, v)
          gem(ctr, V3(0.153, 0.45, 0.18), col, 1, 4)
          for i in 0..<6 {
            let b = a - Float(i) * 0.114
            let p = c + xyz(dir(b)) * r + up * 1.15
            rod(p, p - w * 0.17, 0.035, 0.026, col, 4, 0.91)
          }
          if s.slot == 0 { rod(ctr, ctr + v * 2.8 + up * 1.6, 0.33, 0, 0xffce62, 5, 0.94) }
        }
        ring(c + up * 0.07, r, 0.14, col, 0.91)
      } else if s.slot == 1 {
        let from = xyz(s.origin, 1.32)
        let to = c + up
        let v = normalize(to - from)
        let tip = from + (to - from) * min(d * 4, 1)
        let w = xyz(unit(xz(cross(v, up))))
        rod(tip - v * 2.15, tip + v * 0.61, 0.24, 0, col, 5, 1.14)
        for j: Float in [-1, 1] {
          rod(tip - v * 0.87 + w * j * 1.38, tip + v * 0.24, 0.15, 0, col, 5, 0.99)
        }
      } else {
        for i in 0..<13 {
          let f = Float(i)
          let a = f * 2.4 + t * 0.16
          let point = c + xyz(dir(a)) * (2 + abs(sin(f)) * 6)
          let h = (f * 0.25 + d * 0.921).truncatingRemainder(dividingBy: 1)
          let end = point + up * (s.p == .stone || s.p == .nature ? h * 4.4 : 11 - 11 * h)
          switch s.p {
          case .wind, .tide:
            let blade = xyz(dir(a + pi / 2)) * (s.p == .tide ? 2.7 : 1.85)
            let front = point + up * (s.p == .tide ? 1.8 * h : 0.8 + 3 * h)
            for sign: Float in [-1, 1] {
              rod(front, front + blade * sign - up * 0.56, 0.28, 0, col, 5, 1.07)
            }
          case .stone, .nature:
            let tip = end + xyz(dir(a)) * 0.96
            rod(point, tip, 0.68, 0.036, col, 5, 0.72)
            if s.p == .nature { gem(tip - up * 0.48, V3(0.81, 0.63, 0.79), 0x67e43b) }
          case .thunder:
            let joint = point + up * 3 + xyz(dir(6 * h)) * 1.6
            if h > 0.42 {
              rod(point, joint, 0.084, 0.16, col, 5, 1.28)
              rod(joint, point + up * 11, 0.14, 0.025, col, 4, 1.24)
            }
          case .void:
            let core = point + up * (1.4 + sin(f + t * 4) * 0.55)
            gem(core, V3(repeating: 0.55), 0x180827)
            ring(core, 0.79, 0.136, col, 1.08, 16)
            rod(core, c + up, 0.062, 0.023, col, 5, 0.91)
          case .fire, .sun, .blood, .wyrm, .magma:
            rod(end + up * 2.83, end, 0, 0.36, col, 6, 0.81)
            gem(end, V3(repeating: 0.44), 0xffb42b, 1.26, 6)
            ring(point + up * 0.124, 0.87, 0.063, col, 1.02, 18)
          case .frost, .aether, .dune, .prism, .gravity, .raven, .aurora, .chrono:
            rod(end + up * 2.83, end, 0, 0.16, col, 6, 0.92)
            gem(end, V3(0.27, 0.49, 0.27), col, 0.9, 5)
            ring(point + up * 0.124, 0.86, 0.093, col, 1.02, 18)
          }
        }
      }
    }
  }
}
