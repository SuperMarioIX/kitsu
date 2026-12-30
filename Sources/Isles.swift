import Foundation
import simd

extension Mesh {
  mutating func atelier(_ site: V2, _ tone: Int) {
    pose(xyz(site), pi - 0.35)
    let wood = 0x42253c
    box(V3(0, 0.54, 0), V3(4.6, 1.08, 1.2), wood)
    box(V3(0, 1.12, 0), V3(4.9, 0.17, 1.35), 0xca7146)
    for j in -3...3 {
      let x = Float(j) * 0.6
      let c = tinctures[(j + 3) % 3]
      gem(V3(x, 1.46, 0.18), V3(0.21, 0.29, 0.21), c, 1.1, 6)
      post(V3(x, 1.62, 0.18), 0.25, 0.089, 0.074, 0xffd258)
    }
    for d: Float in [-1, 1] {
      post(V3(2 * d, 0, -0.7), 3.2, 0.14, 0.12, wood)
      gem(V3(2.1 * d, 2.42, 0.61), V3(0.21, 0.35, 0.21), tone, 1.28)
    }
    for j in -4...4 {
      let p = V3(Float(j) * 0.61, 3.19, 0.91)
      let s = V3(0.61, 0, 0)
      let roof = V3(0, 0.94, -2.57)
      let c = j % 2 == 0 ? tone : 0xffefcd
      quad(p, p + s, p + s + roof, p + roof, c)
      tri(p, p + s, p + s * 0.5 - up * 0.38, c)
    }
    gem(V3(0, 2.12, -0.94), V3(0.66, 0.61, 0.6), 0x262547)
    for d: Float in [-1, 1] {
      gem(V3(0.19 * d, 2.17, -0.387), V3(0.072, 0.122, 0.064), 0xffd654, 1.35)
    }
    post(V3(0, 2.45, -0.92), 0.22, 1, 0.94, 0x41284a)
    post(V3(0, 2.64, -0.92), 1.11, 0.68, 0.09, tone)
    pose()
  }
  mutating func landform(_ p: V3, _ scale: Float, _ i: Int, _ rng: inout Random) {
    switch i {
    case 3...5: monument(p, scale, i)
    case 0:
      for k in -1...1 {
        let d = Float(k)
        let o = p + V3(d * 1.15, 0, 0) * scale
        let peak = o + V3(1.17 * d, (k == 0 ? 7.6 : 4.3), 0.33) * scale
        rod(o, peak, scale * 1.09, 0, 0x348cbf, 5)
        rod(o + V3(0, 0, 0.27) * scale, peak, scale * 0.93, 0, 0x65faff, 5, 0.74)
      }
      ring(p + up * (4.12 * scale), 2 * scale, 0.125 * scale, 0xffd562, 0.68, 20)
    case 1:
      let root = p + up * (3.8 * scale)
      rod(p, root, 0.71 * scale, 0.38 * scale, 0x653253, 7)
      for k in 0..<7 {
        let offset = xyz(dir(Float(k) * tau / 7)) * rng.range(1.29, 3)
        let end = root + (offset + up * rng.range(0.6, 2.6)) * scale
        rod(root - up * 0.75, end, 0.34 * scale, 0.17 * scale, 0x64224a, 6)
        gem(end, V3(2.43, 1.47, 2.12) * scale, [0xf27aad, 0xffb0bf, 0xbc467f, 0xffd3df][k % 4])
        gem(end - up * 1.87 * scale, V3(0.13, 0.26, 0.13) * scale, 0xffcf61, 1.34)
      }
    default:
      for j in -1...1 {
        let o = p + V3(1.66 * Float(j), 0, 0) * scale
        let h = rng.range(3.1, 8.4) * scale
        post(o, h, 1.35 * scale, scale, 0x312438, 6)
        post(o + up * (h * 0.88), 0.26 * scale, scale * 1.07, 1.06 * scale, 0xff5c14, 6, 1.29)
        post(o + up * h, 2.3 * scale, scale, 0, 0x4f3341, 6)
      }
    }
  }
  static func realmMesh(_ land: Realm, detailed: Bool = false) -> Mesh {
    var m = Mesh()
    m.detailed = detailed
    m.scenery = true
    var rng = Random(UInt64(780 + land.i))
    let i = land.i
    let c = land.hue
    let base = [0x456790, 0x609878, 0x5f414c, 0xd18d57, 0x493461, 0x65adc8][i]
    let stone = [0x99cacc, 0x80b567, 0x72444b, 0xffbe70, 0x473571, 0xa8e7ee][i]
    for n in 0..<20 {
      for j in 0..<88 {
        let a = xyz(dir(tau * Float(j) / 88))
        let b = xyz(dir(tau * Float(j + 1) / 88))
        let r = Float(n) * 2.12
        let tint = rng.next() < 0.6 ? base : stone
        m.quad(a * r, b * r, b * (r + 2.12), a * (r + 2.12), tint)
      }
    }
    for j in 0..<64 {
      let a = Float(j) * tau / 64
      let p = xyz(dir(a)) * 41
      m.rod(p + up * rng.range(0.15, 1.6), p - up * rng.range(5, 16), 2.43, 0.01, 0x362a49, 6)
      if j % 2 == 0 {
        let v = xyz(dir(a)) * rng.range(53, 78) + up * rng.range(-4, 6)
        let r = rng.range(3, 8)
        m.post(v - up * 17, 17, 0.18, r, 0x312744, 7)
        m.post(v, 0.39, r, r * 0.93, c, 7, 0.55)
        m.landform(v, r * 0.19, i, &rng)
      }
    }
    for p in land.rocks { m.landform(xyz(p), rng.range(0.72, 1.05), i, &rng) }
    for j in 0..<18 {
      let v = dir(tau * Float(j) / 18) * 37.7
      if length(v - land.cache) > 6 && length(v - land.stall) > 5 {
        m.landform(xyz(v), rng.range(0.7, 1.42), i, &rng)
      }
    }
    for _ in 0..<470 {
      let p = xyz(dir(rng.next() * tau)) * rng.range(3, 39)
      m.gem(p, V3(0.15, rng.range(0.055, 0.3), 0.15), rng.next() < 0.54 ? stone : c, 0.39, 4)
    }
    let path = xyz(land.shrine)
    for j in 0..<44 {
      let angle = Float(j) * tau / 44
      let v = xyz(dir(angle))
      if j % 4 == 0 { m.post(path + v * 10, 0.54, 0.44, 0.36, c, 6, 0.63) }
      let p = path + v * 6.4
      m.gem(p, V3(0.12, 0.26, 0.12), c, 1)
    }
    for d: Float in [-1, 1] {
      let p = path + V3(d * 6, 0, -8)
      m.post(p, 8, 1.14, 0.79, 0x29213a, 8)
      m.post(p + up * 6.77, 0.35, 0.98, 0.97, c, 7, 1.03)
      m.gem(p + up * 9, V3(0.67, 2.1, 0.67), c, 0.97)
    }
    m.ring(path + up * 0.071, 10, 0.24, c, 0.98)
    m.ring(path + up * 0.09, 6.4, 0.12, 0xffde8a, 0.82)
    for p in land.locks {
      m.post(xyz(p), 0.22, 1.85, 1.6, 0x362741, 7)
      m.ring(xyz(p, 0.25), 1.46, 0.096, 0xf7d77c, 0.83)
    }
    let cache = xyz(land.cache)
    if i >= 3 {
      for d: Float in [-1, 1] { m.monument(cache + V3(3.8 * d, 0, 0), 0.8, i) }
    } else if i == 1 {
      m.landform(cache + V3(-3, 0, 0), 1.4, 1, &rng)
      m.gem(cache + V3(-3, 9, 0), V3(5.6, 2.9, 5.6), 0xfff5ff, 0.52)
    } else if i == 0 {
      m.landform(cache + V3(3, 0, 0), 1.6, 0, &rng)
    } else {
      for d: Float in [-1, 1] {
        let start = cache + V3(d * 3, 0, 0)
        let end = start + V3(1.4 * d, 4, 0)
        m.rod(start, end, 1.32, 0.88, 0x2d203b)
        m.rod(end, cache + V3(1.4 * d, 9, 0), 0.9, 0, 0x442344)
      }
    }
    m.atelier(Realm.shop, c)
    return m
  }
  mutating func gateFX(_ p: V3, _ radius: Float, _ tone: Int, _ clock: Float) {
    for j in 0..<40 {
      let angle = Float(j) * tau / 40 + clock * 0.66
      let a = p + V3(sin(angle), cos(angle), 0) * radius
      let b = p + V3(sin(angle + tau / 40), cos(angle + tau / 40), 0) * radius
      rod(a, b, 0.118, 0.12, tone, 5, 1.11)
      if j % 5 == 0 { gem(p + (a - p) * 1.19, V3(0.166, 0.31, 0.166), 0xffd679, 0.92) }
    }
  }
  mutating func voyageArt(_ g: Arena) {
    if let k = g.profile.relic {
      let v = g.pos + dir(g.t * 2.4) * 1.19
      let p = xyz(v, 1.54 + sin(g.t * 4) * 0.28)
      gem(p, V3(0.093, 0.169, 0.093), Realm(i: k).hue, 1.45)
    }
    if g.ward > 0 || g.fury > 0 {
      ring(xyz(g.pos, 0.17), 1, 0.059, g.ward > 0 ? 0x71eeff : 0xff713f, 1.09)
    }
    if g.challenge { return }
    if let trip = g.expedition {
      let land = trip.land
      for j in 0..<2 {
        let p = xyz(land.locks[j])
        let on = trip.switches.contains(j)
        gem(
          p + up * (1.55 + sin(g.t * 2) * 0.29), V3(0.58, 1.01, 0.58), on ? 0x41ffac : land.hue,
          0.97, 5)
        if !on { post(p, 10, 0.062, 0.04, land.hue, 5, 1.04) }
      }
      if !trip.fighting && !trip.won {
        gateFX(xyz(land.shrine, 2.6), 2.28, trip.switches.count == 2 ? land.hue : 0x71627f, g.t)
      }
      hiddenSeller(land, g.t)
      if land.i < 3 && !g.profile.owned.contains(land.prize) {
        let p = xyz(land.cache, 0.62)
        box(p, V3(2, 1.12, 1.39), 0x5c2543)
        for d: Float in [-1, 1] { box(p + V3(d * 0.62, 0, 0), V3(0.14, 1.25, 1.48), 0xffd150, 1) }
        gem(p + up * (1.58 + sin(g.t * 2) * 0.24), V3(0.272, 0.55, 0.272), land.hue, 1.2)
      }
      for hazard in trip.hazards {
        let p = xyz(hazard.center, 0.16)
        ring(p, hazard.radius, 0.149, 0xff2429, 1.14)
        ring(p, hazard.radius * max(0.01, 1 - hazard.delay), 0.087, 0xff9a51, 1.22)
        if hazard.ring {
          ring(p, hazard.radius + 1.8, 0.093, 0xff4841, 1)
          ring(p, max(0.1, hazard.radius - 1.8), 0.093, 0xff4841, 1)
        }
      }
      if g.opts.vibrant {
        for k in 0..<89 {
          let n = Float(k)
          let v = dir(n * 19.76 + g.t * 0.063) * (17 + 13 * sin(n * 8.4))
          let y = (n * 4.67 + g.t * 1.32).truncatingRemainder(dividingBy: 8)
          gem(xyz(g.pos + v, land.i == 1 ? 8 - y : y), V3(0.059, 0.031, 0.039), land.hue, 1.1, 4)
        }
      }
    } else {
      for land in Realm.all where g.atHome && length(land.door - g.pos) < 49 {
        pose(xyz(land.door), yaw(g.pos - land.door))
        gateFX(up * 2.36, 2.31, land.hue, g.t)
        for d: Float in [-1, 1] {
          let p = V3(d * 3, 0, 0)
          post(p, 4.42, 0.54, 0.27, 0x362642, 6)
          gem(p + up * 4.8, V3(0.45, 0.95, 0.45), land.hue, 1)
        }
        pose()
      }
    }
  }
}
extension Mesh {
  mutating func guardian(_ e: Foe, _ t: Float) {
    let i = e.kind.rawValue - (e.kind.rawValue > Breed.nadir.rawValue ? 14 : 13)
    let color = Realm(i: i).hue
    let dark = 0x272139
    let trim = 0xffc65d
    let h: Float = i == 2 ? 0 : 0.91 + sin(t * 2.7) * 0.18
    pose(xyz(e.pos), e.face, e.size)
    if e.flash > 0 { flash = 0.43 }
    let c = up * (1 + h)
    if i >= 3 {
      elder(i, c, t, color)
      return
    }
    if i == 2 {
      for d: Float in [-1, 1] {
        let foot = V3(0.43 * d, 0.18, 0.16 * cos(e.pace * 6) * d)
        rod(foot, c, 0.35, 0.29, dark)
        box(foot, V3(0.67, 0.43, 0.72), 0x722c31)
        let shoulder = c + V3(0.88 * d, 0.52, 0)
        let fist = shoulder + V3(0.4 * d, -0.61 + 0.41 * d * sin(t * 4), 0.44)
        gem(shoulder, V3(repeating: 0.56), 0x5e2830)
        rod(shoulder, fist, 0.29, 0.39, color, 7, 0.96)
        gem(fist, V3(repeating: 0.56), dark)
        rod(shoulder, shoulder + V3(0.48 * d, 0.87, 0), 0.28, 0, color, 6, 0.77)
      }
      gem(c + up * 0.32, V3(0.91, 0.94, 0.54), 0x45223c)
      gem(c + V3(0, 0.23, 0.49), V3(0.36, 0.43, 0.15), color, 1.24)
    } else {
      gem(c, V3(0.6, 0.77, 0.55), i == 0 ? 0x1266af : 0x763185)
      for d: Float in [-1, 1] {
        let flap = sin(t * (i == 0 ? 3 : 5)) * 0.4
        for j in 0..<5 {
          let f = Float(j)
          let base = c + V3(0.29 * d, 0.48 - f * 0.21, 0)
          let y: Float = i == 0 ? 0.59 - f * 0.26 : 1.32 - f * 0.56
          let tip =
            base + V3((i == 0 ? 2.61 - f * 0.25 : 1.98 - 0.08 * f) * d, y + flap, -0.53 + flap)
          let mid = (base + tip) / 2
          let side = V3(d * 0.13, 0.36, 0.02)
          quad(base, mid + side, tip, mid - side, j % 2 == 0 ? color : e.kind.hue, 0.62)
          rod(base, tip, 0.055, 0.025, trim, 5, 0.5)
          if i == 1 && j % 2 == 0 {
            gem(mid + V3(0, 0, 0.085), V3(0.21, 0.22, 0.1), dark)
            gem(mid + V3(0, 0, 0.16), V3(0.12, 0.14, 0.09), trim, 1.25)
          }
        }
        for k in 0..<7 {
          let f = Float(k)
          gem(
            c + V3(d * (0.34 + sin(t * 4 + f) * 0.12), -0.6 - f * 0.16, -0.12 * f),
            V3(repeating: 0.14 - f * 0.011), color, 0.91)
        }
      }
      ring(c + up * 1.29, 0.68, 0.041, trim, 1.15, 24)
    }
    let head = c + V3(0, i == 2 ? 0.98 : 0.56, 0.23)
    gem(head, V3(0.53, 0.54, 0.54), dark)
    for d: Float in [-1, 1] {
      let temple = head + V3(d * 0.29, 0.18, 0)
      let end = temple + V3(d * 0.41, 0.42, 0)
      if i == 1 {
        let tip = end + V3(0.36 * d, 0.27, 0.15)
        rod(temple, tip, 0.046, 0.026, 0xffeae5)
        gem(tip, V3(0.16, 0.2, 0.16), 0xffd586, 1.32)
        gem(head + V3(d * 0.22, -0.08, 0.47), V3(0.117, 0.24, 0.11), color, 1.21)
        for j in 0..<3 {
          let a = Float(j) * 0.47
          let b = head + V3(d * (0.42 + 0.14 * sin(a)), 0.27 * cos(a) - a * 0.49, 0.12)
          gem(b, V3(0.15, 0.27, 0.25), 0xffdecf)
        }
        continue
      }
      if i == 0 {
        let crest = c + V3(0.52 * d, -0.31, 0.51)
        rod(temple, crest, 0.07, 0.13, 0x367ecc, 6, 0.67)
        rod(crest, c + V3(0.12 * d, -0.93, 0.31), 0.099, 0.01, 0x84eaff, 6, 1.12)
      }
      rod(temple, end, 0.21, 0.14, trim)
      rod(end, end + V3(-d * 0.07, 0.48, 0), 0.14, 0, color, 6, 1.05)
      box(head + V3(d * 0.203, 0, 0.488), V3(0.25, 0.092, 0.109), color, 1.45, d * 0.31)
    }
    gem(head + V3(0, 0.32, 0.404), V3(0.119, 0.211, 0.119), trim, 0.9)
    pose()
  }
  mutating func treasureArm(_ w: Weapon, _ p: V3, _ arm: Float) {
    let end = p + V3(-0.38, 0.94, arm * 2.6)
    let c = w.hue
    if w == .fan {
      for j in 0..<9 {
        let a = Float(j) * 0.24 - 1.25
        let tip = p + V3(sin(a), cos(a), 0) * 1.19
        let v = p + V3(sin(a + 0.24), cos(a + 0.24), 0) * 1.19
        tri(p, tip, v, j % 2 == 0 ? c : 0xffe3e7, 0.73)
        rod(p, tip, 0.024, 0.011, 0x671e48)
        rod(tip, v, 0.038, 0.038, 0xffc849)
      }
    } else {
      rod(p - (end - p) * 0.61, end, 0.064, 0.053, 0xffb957)
      if w == .trident {
        for j in -1...1 {
          let tip = end + V3(Float(j) * 0.33, 0.16, 0)
          rod(end, tip, 0.06, 0.05, 0xffbc67)
          rod(tip, tip + V3(-0.14, j == 0 ? 0.66 : 0.41, 0), 0.11, 0, c, 6, 1.14)
        }
      } else {
        let tip = end + V3(-0.37, 0.74, 0)
        let a = p + V3(-0.58, 0.24, 0)
        let b = end + V3(0.16, 0.03, 0)
        quad(p, a, tip, b, 0x39213e)
        rod(a, tip, 0.089, 0.02, c, 5, 1.32)
        rod(p, tip, 0.045, 0.032, 0xff5d2a, 5, 1.01)
      }
    }
  }
}
