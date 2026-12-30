import Foundation
import simd

extension Mesh {
  mutating func miningPick(_ p: Pick, _ pose: PickPose) {
    let c = p.color
    let dark = 0x182539
    let gold = 0xffbb50
    let g = pose.grip
    let axis = pose.axis
    let head = pose.head
    let edge = pose.edge
    let side = normalize(cross(axis, edge))
    let ornate = p.i >= 3
    let bright: Float = ornate ? 1.05 : 0.28
    let socket = ornate ? gold : 0x89a1b0
    rod(g - axis * 0.53, head + axis * 0.13, 0.071, 0.081, ornate ? dark : 0x844334, 8)
    for j in 0..<8 {
      let bottom = g + axis * (-0.46 + 0.102 * Float(j))
      rod(bottom, bottom + axis * 0.088, 0.079, 0.085, j % 2 == 0 ? 0x653d31 : 0x321d27, 6)
    }
    for h: Float in [-0.52, 0.36, 0.95, 1.08, 1.36] {
      let b = g + axis * h
      rod(b, b + axis * 0.07, 0.106, 0.106, socket, 8)
    }
    for d: Float in [-1, 1] {
      let b = g + side * d * 0.083
      rod(b + axis * 0.42, b + axis * 0.94, 0.019, 0.028, c, 5, bright)
      let k = head + edge * d * 0.30
      let end = head + edge * d * 0.55 - axis * 0.064
      let spike = head + edge * d * (ornate ? 0.86 : 0.72) - axis * (ornate ? 0.31 : 0.21)
      rod(head, k, 0.162, 0.15, dark, 6)
      rod(k, end, 0.15, 0.106, socket, 6)
      rod(end, spike, 0.119, 0.004, c, 5, bright)
      rod(k + axis * 0.123, end + axis * 0.099, 0.04, 0.024, 0xfff6d8, 5, 0.4)
      rod(end + axis * 0.099, spike, 0.026, 0, 0xfff6d8, 5, 0.85)
      if p.i > 0 { rod(k - axis * 0.1, k - axis * 0.35 + edge * d * 0.1, 0.093, 0, c, 5, bright) }
      if p.i >= 4 {
        rod(head + edge * d * 0.14, end + axis * 0.29, 0.125, 0, c, 5, 1.12)
      }
      if p == .tiger {
        for j in 0..<3 {
          let a = k + edge * d * Float(j) * 0.086
          rod(a, a + axis * (0.38 - Float(j) * 0.063) + edge * d * 0.11, 0.07, 0, 0xff7421, 5, 1.44)
        }
      }
      let stud = head + side * d * 0.187
      gem(stud, V3(repeating: 0.14), socket, 0, 5)
      gem(stud + side * d * 0.076, V3(repeating: 0.108), c, 1.34, 5)
    }
  }
  mutating func swingPick(_ g: Arena) {
    miningPick(g.profile.pick, g.pickPose)
    guard let a = g.extraction, a.stroke > 0.35 && a.stroke < 0.68 else { return }
    let hi = min(a.stroke, Extraction.impact)
    let start = max(0.34, a.stroke - 0.16)
    for j in 0..<9 {
      let u = Float(j) / 9
      let v = Float(j + 1) / 9
      let q = PickPose(start + (hi - start) * u, g.pickSide)
      let r = PickPose(start + (hi - start) * v, g.pickSide)
      let b = q.head + q.edge * 0.42
      let e = r.head + r.edge * 0.42
      let w: Float = 0.135 * (1 - 0.75 * v)
      quad(b, b - q.axis * w, e - r.axis * w, e, g.profile.pick.color, 1.37)
      rod(q.tip, r.tip, 0.017, 0.012, 0xfffce2, 4, 1.26)
    }
  }

  mutating func oreCluster(_ g: Arena, _ v: Vein) {
    let p = xyz(v.pos, 0.05)
    let s = v.scale
    let o = v.mineral
    let life = g.rockLife(v)
    let hit = g.digging.lastHit == v.id ? g.digging.impact / 0.25 : 0
    let stage = 1 - Float(life) / Float(v.capacity)
    let hue = o.color
    let stone = 0x34324a
    gem(p, V3(1.16, 0.52, 1.05) * s, stone, 0, 7)
    for j in 0..<11 {
      let u = dir(Float(j) * 2.4)
      let chip = p + xyz(u * (s + 0.12), 0.15)
      gem(chip, V3(0.31, 0.34, 0.25) * s, j % 4 == 1 ? o.rock : 0x555678, 0, 5)
    }
    if hit > 0 {
      let t = 1 - hit
      for j in 0..<15 {
        let a = Float(j) * 2.4
        let h = t * (5.6 + sin(a) * 1.45) - 6.9 * t * t
        let rock = p + xyz(dir(a) * (0.76 + s * t * 1.67), max(0.12, 1.12 + h))
        gem(rock, V3(0.084, 0.139, 0.106) * hit * s, j % 3 == 0 ? 0xffd676 : hue, 0.66, 4)
      }
    }
    if life <= 0 { return }
    let bump = V3(sin(hit * 15) * hit * 0.063, -sin(pi * hit) * 0.084, 0)
    let center = p + bump
    let extent = 1 - 0.23 * stage
    let old = material
    material = 12
    gem(center + up * 0.62 * s, V3(1, 1.04, 0.89) * s * extent, 0x37395a, 0, 7)
    for j in 0..<8 {
      let u = xyz(dir(tau * Float(j) / 8 + Float(v.id)))
      let foot = center + u * 0.5 * s
      let height: Float = (1.27 + 0.43 * sin(Float(j) * 2.41)) * s * extent
      let neck = foot + u * 0.38 * s + up * height
      material = 14
      rod(foot, neck, 0.35 * s, 0.245 * s, o.rock, 6, 0.12)
      rod(neck, neck + up * 0.44 * s + u * 0.17 * s, 0.245 * s, 0, hue, 6, 0.94)
    }
    let top = center + up * 2.27 * s * extent
    let point = top + up * 0.7 * s
    material = 14
    rod(center, top, 0.64 * s, 0.49 * s, o.rock, 7, 0.25)
    rod(top, point, 0.5 * s, 0, hue, 7, 0.8)
    material = 0
    for j in 0..<7 {
      let f = Float(j) * tau / 7
      let u = xyz(dir(f))
      rod(top + u * 0.48 * s, point, 0.024, 0.005, 0xdeffff, 5, 1.12)
      if Float(j) / 8 < stage {
        var a = center + up * 1.17 * s + u * 0.67 * s
        for k in 1...5 {
          let h = Float(k) * 0.20
          let b =
            center + up * (1.17 + h * extent) * s + xyz(dir(f + sin(Float(k) * 1.7) * 0.3))
            * (0.62 - 0.082 * h) * s
          rod(a, b, 0.037, 0.024, 0xd0ffff, 4, 1.25 + hit)
          a = b
        }
      }
    }
    ring(p + up * 0.098, 1.32 * s, 0.045 + hit * 0.075, hue, 1 + hit, 32)
    material = old
  }
}

extension Mesh {
  mutating func forgeHouse(_ d: Domain) {
    guard d != .coral else { return }
    let hidden = d == .solar
    let site = hidden ? Smithy.hidden : Smithy.forge
    pose(xyz(site), -pi / 2)
    let black = 0x172136
    let gold = 0xffb638
    let hot = hidden ? 0xff9a21 : 0xff5224
    let paint = hidden ? black : 0x84272d
    box(V3(0, 0.09, -0.84), V3(6, 0.32, 4.8), 0x463440)
    box(V3(0, 0.14, 1.51), V3(4.61, 0.21, 1.39), 0x745047)
    for f: Float in [-1, 1] {
      for back: Float in [-2.72, 1.21] {
        let b = V3(2.69 * f, 0, back)
        post(b, 4.61, 0.23, 0.204, paint, 8)
        for h: Float in [0.41, 0.76, 3.82, 4.36] { post(b + up * h, 0.15, 0.29, 0.29, gold, 8) }
      }
      let pole = V3(3.58 * f, 0, 0.77)
      post(pole, 5.34, 0.065, 0.086, black, 6)
      let banner = pole + up * 3.5
      box(banner, V3(1.13, 2.97, 0.091), paint)
      for v: Float in [-1, 1] { box(banner + up * 1.37 * v, V3(1.15, 0.09, 0.13), gold) }
      pawSign(banner + V3(0, -0.14, 0.072), 0.46)
      lantern(V3(f * 2.44, 0.16, 1.89), 1.16)
    }
    box(V3(0, 2.1, -2.75), V3(5.27, 4.34, 0.36), 0x352039)
    for j in -6...6 {
      box(V3(Float(j) * 0.38, 2.23, -2.48), V3(0.16, 4.08, 0.18), 0x542d26)
    }
    eaves(V3(0, 4.52, -0.67), 3.54, hidden ? 0x243354 : 0x207577)
    box(V3(0, 5.83, -0.64), V3(2.51, 0.53, 2.48), paint)
    post(V3(0, 6.12, -0.65), 0.64, 0.45, 0.054, gold, 8)
    let sign = V3(0, 3.94, 1.34)
    box(sign, V3(3.9, 0.81, 0.31), black)
    for y: Float in [-0.4, 0.4] { box(sign + up * y, V3(4.02, 0.066, 0.39), gold) }
    pawSign(sign + V3(0, -0.12, 0.2), 0.51)
    for f: Float in [-1, 1] {
      for j in 0..<3 {
        box(
          sign + V3(f * (0.76 + Float(j) * 0.38), 0, 0.17), V3(0.12, 0.45, 0.079), gold, 0.6,
          f * 0.39)
      }
    }
    let kiln = V3(-1.58, 0.27, -1.24)
    post(kiln, 3.98, 0.87, 0.62, 0x432f3e, 8)
    post(kiln + up * 4, 2.23, 0.54, 0.53, 0x302339, 7)
    for j in 0...5 { post(kiln + up * (0.33 + Float(j) * 0.6), 0.091, 0.94, 0.94, black, 8) }
    box(kiln + V3(0, 1.25, 0.78), V3(1.31, 1.43, 0.28), hot, 1.75)
    for j in -3...3 {
      box(kiln + V3(Float(j) * 0.21, 1.25, 0.94), V3(0.046, 1.47, 0.033), black)
    }
    let bench = V3(-1.34, 0.18, 0.76)
    post(bench, 0.62, 0.54, 0.48, 0x7f4231, 8)
    box(bench + up * 0.78, V3(0.68, 0.49, 0.65), black)
    box(bench + up * 1.11, V3(1.44, 0.25, 0.72), 0x90aabd)
    rod(bench + V3(0.61, 1.15, 0), bench + V3(1.29, 1.23, 0), 0.25, 0, 0xb4d2da)
    box(bench + up * 1.29, V3(0.94, 0.09, 0.18), hot, 1.54)
    // A masked smith beside a display pick.
    let master = V3(0.42, 0.31, 0)
    post(master, 1.47, 0.57, 0.38, paint, 8)
    post(master + up * 0.72, 0.16, 0.49, 0.49, gold)
    gem(master + up * 1.72, V3(0.46, 0.51, 0.45), 0xf9bc68)
    post(master + up * 2.09, 0.41, 0.77, 0.12, black, 10)
    post(master + up * 2.08, 0.061, 0.81, 0.81, gold, 10)
    for f: Float in [-1, 1] {
      let hand = master + V3(f * 0.47, 1, 0.4)
      rod(master + V3(f * 0.4, 1.4, 0), hand, 0.21, 0.15, black)
      gem(hand, V3(repeating: 0.18), 0x914631)
      box(master + V3(0.17 * f, 1.79, 0.41), V3(0.21, 0.064, 0.075), black, 0, f * 0.27)
    }
    pose(xyz(site + V2(0, 1.78), 1.08), -pi / 2, 0.85)
    miningPick(hidden ? .tiger : .storm, PickPose(0.19, -1))
    pose()
  }
  mutating func pawSign(_ p: V3, _ r: Float) {
    gem(p, V3(0.48, 0.39, 0.12) * r, 0xffaa26, 0.86, 6)
    for j in 0..<4 {
      let x = Float(j) - 1.5
      gem(
        p + V3(x * 0.37, 0.67 - x * x * 0.11, 0) * r, V3(0.155, 0.205, 0.089) * r, 0xffdf80, 0.94, 5
      )
    }
  }
  mutating func forgeSparks(_ g: Arena) {
    guard g.surface else { return }
    if g.tigerSeal
      || (g.profile.mining121?.progress == 10 && length(g.pos - Domain.needle.position) < 73
        && !g.profile.mine.marks.contains(g.land.i))
    {
      let p = xyz(Domain.needle.position)
      ring(p + up * 0.36, 3.6, 0.091, 0xffb433, 1.1, 30)
      pose(p + up * (2.66 + 0.21 * sin(g.t * 2)), g.cam + pi)
      pawSign(.zero, 1.35)
      pose()
    }
    guard g.land != .coral else { return }
    let site = g.atHome ? Smithy.forge : Smithy.hidden
    if length_squared(g.pos - site) > 35 * 35 { return }
    pose(xyz(site), -pi / 2)
    for j in 0..<24 {
      let x = Float(j)
      let t = (g.t * 0.87 + x * 0.62).truncatingRemainder(dividingBy: 1)
      let p = V3(-1.36 + 0.39 * cos(x + t * 4), 1.45 + 2.43 * t, 0.69 + 0.55 * sin(x))
      gem(p, V3(0.034, 0.094, 0.032) * (1 - t), 0xffae35, 1.62, 4)
    }
    pose()
  }
}
