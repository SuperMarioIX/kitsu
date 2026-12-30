import Foundation
import simd

extension Mesh {
  mutating func artisan(_ q: Quest, _ g: Arena) {
    let h = 0.027 * sin(g.t * 2 + Float(q.i))
    let c = q.color
    let cloth = 0x29304c
    let gilt = 0xffc552
    pose(xyz(q.pos, 0.02), yaw(g.pos - q.pos), q.i == 1 ? 1.18 : 1)
    for d: Float in [-1, 1] {
      box(V3(d * 0.159, 0.13, 0), V3(0.246, 0.195, 0.34), 0x482534)
      rod(V3(d * 0.3, 1.06 + h, 0), V3(d * 0.51, 0.73, 0.16), 0.149, 0.181, c)
      gem(V3(d * 0.52, 0.71, 0.2), V3(repeating: 0.139), 0x36334e)
    }
    post(up * 0.18, 0.94, 0.43, 0.306, cloth)
    post(up * 0.22, 0.087, 0.44, 0.42, c)
    post(up * 0.64, 0.125, 0.393, 0.373, gilt)
    post(up * 0.79, 0.38 + h, 0.36, 0.42, c)
    let head = up * (1.52 + h)
    gem(head, V3(0.583, 0.56, 0.52), cloth)
    gem(head + V3(0, -0.033, 0.243), V3(0.46, 0.422, 0.32), 0x110e2a)
    for d: Float in [-1, 1] {
      gem(head + V3(d * 0.168, 0, 0.505), V3(0.059, 0.132, 0.042), 0xffe391, 1.28)
      if q.i % 2 == 0 {
        rod(head + V3(d * 0.28, 0.28, 0), head + V3(d * 0.54, 0.75, -0.2), 0.18, 0, c, 5)
      }
    }
    if q.i % 2 == 1 {
      post(head + up * 0.22, 0.107, 0.82, 0.82, gilt, 10)
      post(head + up * 0.318, 0.432, 0.85, 0.08, c, 10)
      gem(head + up * 0.81, V3(repeating: 0.106), gilt)
      for sign: Float in [-1, 1] {
        rod(
          head + V3(0.67 * sign, 0.24, 0), head + V3(0.68 * sign, -0.19, 0), 0.023, 0.044, gilt, 4)
      }
    } else {
      box(head + V3(0, 0.33, 0.34), V3(0.18, 0.18, 0.094), c, 0.71, pi / 4)
    }
    if q.i == 1 {
      let a = 0.82 + 0.92 * sin(g.t * 4)
      let grip = V3(0.52, 0.71, 0.2)
      let hammer = grip + V3(0, cos(a) * 0.96, sin(a) * 0.96)
      rod(grip, hammer, 0.066, 0.06, gilt)
      box(hammer, V3(0.66, 0.33, 0.39), 0x645575)
      for d: Float in [-1, 1] { box(hammer + V3(d * 0.28, 0, 0), V3(0.08, 0.35, 0.41), gilt) }
      let base = V3(0.52, 0, 1.14)
      post(base, 0.26, 0.33, 0.23, cloth, 5)
      box(base + up * 0.31, V3(0.97, 0.19, 0.35), 0x58627e)
      box(base + up * 0.43, V3(0.63, 0.072, 0.21), 0xff5711, 1.18)
      if a > 1.56 {
        for j in 0..<8 {
          let p = base + up * 0.45
          let d = xyz(dir(Float(j) * 2.44), 0.58 + sin(Float(j)) * 0.26)
          rod(p + d * 0.18, p + d * (a - 1.46) * 2.13, 0.022, 0, 0xffd561, 4, 1.19)
        }
      }
    }
    if q.i >= 2 {
      post(V3(-0.62, 0, 0.17), 1.94, 0.058, 0.036, 0x8e5440)
      gem(V3(-0.62, 2.05 + h, 0.17), V3(0.17, 0.32, 0.17), c, 1.09)
    }
    pose()
    ring(xyz(q.pos, 0.094), 1.06, 0.05, q.color, 0.52, 30)
  }
  mutating func horizons() {
    var rng = Random(178)
    for i in 0..<6 {
      let col = World.regions[i].tint
      let v = xyz(World.axis(i))
      let u = xyz(World.lateral(i))
      let a = Float(i) * pi / 3
      let stone = 0x353248
      // Stone arches facing the road, flags and travel shrines.
      let gate = xyz(Quest.shrine(i))
      for sign: Float in [-1, 1] {
        let p = gate + u * 1.6 * sign
        post(p, 3.4, 0.34, 0.21, stone, 6)
        post(p + up * 2.84, 0.21, 0.31, 0.31, col, 6, 0.85)
        let j = gate + u * 1.2 * sign + up * 4.41
        rod(p + up * 3.28, j, 0.3, 0.279, stone, 5)
        rod(j, gate + up * 4.95, 0.28, 0.14, stone, 5)
        let flag = v * 42 + u * 3.6 * sign
        post(flag, 5.1, 0.089, 0.062, 0x553343)
        gem(flag + up * 5.31, V3(0.16, 0.35, 0.16), 0xe8ab4a)
        let k = flag + up * 4.93
        let l = k + u * sign * 1.34
        quad(k, l, l - up * 2.46, k - up * 2.46, col)
        tri(k - up * 2.45, l - up * 2.45, (k + l) / 2 - up * 3.18, col)
        let center = (k + l) / 2 - up * 1.37 - v * 0.04
        quad(
          center + up * 0.65, center + u * 0.43, center - up * 0.65, center - u * 0.43, 0xffeeac,
          0.5)
      }
      let shop = xyz(Quest.all[i + 2].pos) + v * 3 - u * 2
      pose(shop, pi + a - 0.28)
      for x: Float in [-1, 1] {
        post(V3(x * 1.9, 0, 0), 2.89, 0.11, 0.1, 0x5b3437)
        gem(V3(x * 1.9, 2.29, 0.12), V3(0.32, 0.42, 0.32), 0xffac3c, 0.87)
      }
      for j in 0..<8 {
        let x = Float(j) * 0.65 - 2.6
        let cl = j % 2 == 0 ? col : 0xffebc2
        quad(
          V3(x, 2.7, 0.52), V3(x + 0.65, 2.7, 0.52), V3(x + 0.65, 3.84, -1.5), V3(x, 3.84, -1.5), cl
        )
        tri(V3(x, 2.7, 0.52), V3(x + 0.65, 2.7, 0.52), V3(x + 0.325, 2.29, 0.52), cl)
      }
      box(V3(0, 1.73, -1.62), V3(4, 3.48, 0.22), 0x624045)
      box(V3(0, 0.51, -0.47), V3(3.87, 1.1, 0.85), 0x633744)
      for j in 0..<5 {
        gem(
          V3(Float(j) * 0.62 - 1.25, 1.28, -0.45), V3(0.31, rng.range(0.24, 0.55), 0.28),
          j % 2 == 0 ? col : 0xffb458)
      }
      pose()
      // A shallow winding stream runs through each region. The road crosses it on a plank bridge.
      for j in -17..<17 {
        func pt(_ m: Int) -> V3 {
          let x = Float(m)
          return v * (57 + sin(x * 0.55) * 1.63) + u * x * 1.45
        }
        let left = pt(j)
        let right = pt(j + 1)
        let half = v * 2.33
        let water = [0x389dba, 0xff6322, 0x7eeaf5, 0x30968b, 0x32a4b0, 0x9447dc][i]
        quad(left - half, right - half, right + half, left + half, water, -1)
        for sign: Float in [-1, 1] {
          let edge = half * sign
          quad(left + edge, right + edge, right + edge * 1.06, left + edge * 1.06, 0xffebbd, 0.18)
          if abs(j) > 2 && j % 2 == 0 { gem(left + edge, V3(0.48, 0.35, 0.65), 0x706678) }
        }
      }
      for j in 0..<21 {
        let c = v * (52.8 + Float(j) * 0.42) + up * 0.086
        let d = u * 2.47
        quad(c - d, c + d, c + d + v * 0.392, c - d + v * 0.392, j % 2 == 0 ? 0x985f3f : 0xb17a4f)
        if j % 4 == 0 {
          for sign: Float in [-1, 1] {
            post(c + d * sign, 0.82, 0.138, 0.12, 0x5f3440)
            post(c + d * sign + up * 0.82, 0.125, 0.13, 0.13, 0xffcd6a)
            if j < 20 {
              rod(
                c + d * sign + up * 0.58, c + d * sign + up * 0.58 + v * 1.68, 0.067, 0.067,
                0xab5537, 5)
            }
          }
        }
      }
      for j in 0..<12 {
        let s: Float = j % 2 == 0 ? 1 : -1
        let p = v * rng.range(79, 117) + u * s * rng.range(28, 46)
        let h = rng.range(6, 15)
        switch i {
        case 0:
          post(p, h, 0.98, 0.81, 0xb94832, 6)
          post(p + up * h, 1.45, 2.8, 0.12, 0x673445, 6)
          post(p + up * (h - 1.43), 1.18, 1.21, 1.21, 0xffb833, 6, 0.96)
        case 1:
          rod(p, p + up * h + u * s * 2.7, 2.52, 0, 0x382839, 5)
          rod(p + u, p + up * h * 0.83 + u * s * 3.7, 0.92, 0, 0xfd4612, 5, 0.84)
        case 2:
          post(p, h, 1.46, 1.46, 0x8ac7da, 6)
          post(p + up * h, 5, 2.21, 0, 0x377cb0, 6)
          post(p + up * (h - 1.47), 0.64, 1.47, 1.47, 0xdefaff, 6, 1.16)
        case 3:
          post(p, h * 0.53, 0.66, 0.51, 0xfde9bf)
          gem(p + up * h * 0.52, V3(3.4, 1.75, 3.34), j % 2 == 0 ? 0xff5530 : 0xfe9f37)
          for k in 0..<8 {
            gem(
              p + up * (h * 0.52 + 0.69) + xyz(dir(Float(k) * tau / 8)) * 2.46,
              V3(0.38, 0.25, 0.37), 0xfff4b1, 0.78)
          }
        case 4:
          post(p, h, 6, 0.18, 0xc38b46, 4)
          post(p + up * (h - 1.6), 1.83, 1.2, 0, 0xffc851, 4, 0.83)
        default:
          let tip = p + up * h
          post(tip - up * 4, 4, 0.12, 3.24, 0x452868, 7)
          post(tip, 0.29, 3.25, 3.21, 0x9362be)
          gem(tip + up * 2, V3(0.89, 2.5, 0.89), 0xca76ff, 0.88)
        }
      }
    }
    // Silk lantern strings over the village roads.
    for i in 0..<6 {
      let v = xyz(World.axis(i))
      let u = xyz(World.lateral(i))
      var last = v * 13 - u * 5 + up * 6
      for j in 1...12 {
        let f = Float(j) / 6 - 1
        let next = v * 13 + u * f * 5 + up * (5 + f * f)
        rod(last, next, 0.022, 0.022, 0x381d39, 4)
        if j % 2 == 0 {
          gem(next - up * 0.34, V3(0.21, 0.34, 0.21), j % 4 == 0 ? 0xff8c2b : 0xff382a, 0.79)
        }
        last = next
      }
    }
  }
  mutating func encounters(_ g: Arena) {
    guard !g.challenge else { return }
    for q in Quest.all {
      if length(q.pos - g.pos) < 39 { artisan(q, g) }
      let state = g.profile.log.quests[q.i]
      if q.i == 0 && g.inTown {
        for i in state.objects where q.spots.indices.contains(i) { lantern(xyz(q.spots[i]), 1.12) }
      }
      if state.started && !g.complete(q) {
        for (i, p) in q.spots.enumerated()
        where length(p - g.pos) < 46 && !state.objects.contains(i) {
          let c = xyz(p, 0.12)
          if q.i == 5 {
            if i < g.nextArch { continue }
            let along = xyz(World.lateral(3))
            for sign: Float in [-1, 1] {
              rod(
                c + along * sign * 2.5, c + along * sign * 2.5 + up * 4, 0.15, 0.15, q.color, 6,
                i == g.nextArch ? 1 : 0.3)
            }
            rod(c - along * 2.5 + up * 4, c + along * 2.5 + up * 4, 0.12, 0.12, q.color)
          } else if q.i == 6 {
            let lit = i < state.points
            let tint = lit ? 0x72ffd6 : [0xffb238, 0x9bd6ff, 0xf4a1ff][i]
            post(c - up * 0.12, 0.85, 0.75, 0.54, 0x443443, 7)
            post(c + up * 0.66, 0.14, 0.62, 0.64, tint, 7, 0.89)
            pose(c + up * (1.67 + sin(g.t * 2) * 0.09), yaw(g.pos - p))
            for j in 0..<24 {
              let a = Float(j) * tau / 24
              if i == 1 && cos(a) > 0.37 { continue }
              let r: Float = i == 2 && j % 3 == 0 ? 0.64 : 0.37
              gem(V3(cos(a) * r, sin(a) * r, 0), V3(repeating: 0.093), tint, 1.13, 5)
              if i == 0 && j % 3 == 0 {
                rod(
                  V3(cos(a) * 0.49, sin(a) * 0.49, 0), V3(cos(a) * 0.64, sin(a) * 0.64, 0), 0.057,
                  0.035, tint, 4, 0.99)
              }
            }
            if i != 1 { gem(.zero, V3(repeating: 0.278), tint, 1.32) }
            pose()
          } else {
            post(c - up * 0.12, 0.59, 0.53, 0.36, 0x594252)
            gem(c + up * (1.3 + sin(g.t * 3) * 0.15), V3(0.42, 0.75, 0.42), q.color, 1.05, 6)
          }
          ring(c, 1.63, 0.14, q.color, 0.87)
        }
      }
    }
    for z in 0..<6 {
      let portal = Quest.shrine(z)
      if length(portal - g.pos) > 46 { continue }
      let v = xyz(World.lateral(z))
      let lit = g.profile.log.shrines.contains(z)
      let col = lit ? 0x39fada : 0xffbf5e
      let c = xyz(portal, 2.14)
      for i in 0..<44 {
        let t = Float(i) * tau / 44 + g.t
        let p = c + v * cos(t) * 1.27 + up * sin(t) * 1.94
        let next = c + v * cos(t + tau / 44) * 1.27 + up * sin(t + tau / 44) * 1.94
        if i % 7 != 0 { rod(p, next, 0.055, 0.055, col, 4, 0.88) }
      }
      ring(xyz(portal, 0.1), 1.6, 0.097, col, 0.83)
    }
    if g.opts.vibrant {
      let biome = World.index(g.pos)
      let shade =
        g.inTown ? 0xffee88 : [0xffad49, 0xff6726, 0xe6ffff, 0x91ffb2, 0xffe08c, 0xcf8afa][biome]
      for i in 0..<48 {
        let k = Float(i)
        let p = g.pos + dir(k * 12.9 + g.t * 0.07) * (3 + 13 * abs(sin(k)))
        let height = 1.8 + sin(k * 3.8 + g.t) * 1.4
        let drift = (k * 2.39 + g.t * 1.45).truncatingRemainder(dividingBy: 5)
        let y: Float =
          g.inTown ? height : biome == 2 || biome == 0 ? 5.2 - drift : biome == 1 ? drift : height
        gem(xyz(p, y), V3(repeating: 0.023 + sin(g.t * 2 + k) * 0.014), shade, 1.38, 4)
      }
    }
  }
}
