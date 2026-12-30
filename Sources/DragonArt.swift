import Foundation
import simd

private let basalt = 0x241c30
private let garnet = 0x851735
private let ember = 0xff5117
private let gilt = 0xffb23c
private let enamel = 0xffedbf
private let scaleRed = 0xcd2932

extension Mesh {
  // The wrist drives both the leading edge and the fan of jointed wing fingers.
  mutating func drakeWings(_ g: Arena, fold: Float = 0) {
    let wing = g.dragon.wings
    let pitch = 0.76 * fold
    let phase = wing.phase
    let air = wing.air
    let dive = wing.dive
    // Lead with the wrist on the downstroke. The fingers follow, then flatten
    // out into a long gliding span as the dragon tips into a dive.
    let flap = (1 - dive) * air * (1 + 0.29 * wing.climb)
    let sweep = (0.45 + sin(phase) * 0.13) * (1 - air) + sin(phase) * flap - 0.44 * dive
    let tip = (0.16 + sin(phase - 0.83) * 0.12) * (1 - air) + sin(phase - 0.83) * flap + 0.18 * dive
    let span = 1 + 0.19 * dive - 0.065 * flap * max(0, -sin(phase - 0.72))
    for s: Float in [-1, 1] {
      let root = V3(s * 0.81, 2.63, 1.1)
      // Tilt the whole wing fan about its shoulder when standing upright.
      func folded(_ v: V3) -> V3 {
        var d = v - root
        d.x *= span
        d.z -= (0.16 * dive + 0.048 * wing.climb) * abs(d.x)
        d.y += 0.09 * dive * abs(d.x)
        if fold == 0 { return root + d }
        let lift = fold * (0.21 * abs(d.x) + 0.37)
        return root
          + V3(d.x, cos(pitch) * d.y + sin(pitch) * d.z + lift, cos(pitch) * d.z - sin(pitch) * d.y)
      }
      let wrist = folded(V3(s * 3.95, 4.52 + sweep * 1.68, 1.76))
      let edge = folded(V3(s * 6.94, 4.7 + sweep * 1.68 + tip * 1.32, 0.6))
      let fingers =
        [
          V3(s * 9.68, 3.6 + sweep * 1.68 + tip * 3.6, -1.4),
          V3(s * 8.6, 2.6 + sweep * 1.5 + tip * 3.4, -3.7),
          V3(s * 6.8, 2.18 + sweep + tip * 3.1, -5.05),
          V3(s * 4.44, 1.77 + sweep + tip * 2.37, -5.68),
          V3(s * 2.8, 1.73 + sweep + tip * 1.81, -5.48),
          V3(s * 0.61, 1.92, -1.86),
        ].map(folded) + [root]
      rod(root, wrist, 0.39, 0.23, basalt)
      rod(root + up * 0.25, wrist + up * 0.14, 0.092, 0.04, gilt, 5, 0.54)
      rod(wrist, edge, 0.29, 0.16, basalt)
      rod(edge, fingers[0], 0.17, 0, basalt)
      tri(wrist, edge, fingers[0], garnet)
      let barb = wrist + V3(s * 0.53, 0.96, 0.75)
      rod(wrist, barb, 0.29, 0, gilt, 6, 0.3)
      gem(wrist, V3(0.46, 0.44, 0.53), garnet)
      gem(wrist + up * 0.35, V3(0.2, 0.17, 0.35), gilt, 1.1)
      if detailed {
        for j in 1...6 {
          let u = Float(j) / 7
          let p = wrist * (1 - u) + edge * u
          let tip = p + V3(s * 0.31, 0.61 - 0.42 * u, -0.28)
          rod(p, tip, 0.18 - 0.08 * u, 0, basalt, 7)
          rod((p + tip) * 0.5, tip + up * 0.079, 0.084, 0, gilt, 6, 0.54)
        }
      }
      if dive > 0.08 {
        for i in 0..<2 {
          let k = Float(i)
          let start = fingers[i]
          let end = start + V3(s * (0.82 + k), 0.13, -dive * (6.5 - k * 1.8))
          rod(start, end, 0.06 * dive, 0, i == 0 ? enamel : ember, 5, 1.48)
        }
      }
      for i in 0..<6 {
        let a = fingers[i]
        let b = fingers[i + 1]
        let m = (a + b) * 0.39 + wrist * 0.22 - up * 0.22
        let p = (a + wrist) * 0.5
        let q = (b + wrist) * 0.5
        let center = (p + q) * 0.5 + up * 0.19
        if detailed {
          let previous = material
          material = 7
          membrane(wrist, a, b, phase + Float(i) * 0.6, dive)
          material = previous
        } else {
          tri(wrist, p, center, 0xb41c36, 0.24)
          tri(wrist, center, q, 0x8b1536, 0.23)
          quad(p, a, m, center, 0xe13431, 0.28)
          quad(q, center, m, b, 0xb91937, 0.28)
          // Ember-colored trailing edge and branched veins.
          rod(a, m, 0.028, 0.057, ember, 4, 1.06)
          rod(m, b, 0.057, 0.026, gilt, 4, 0.88)
        }
        rod(wrist, a, 0.145, 0.028, basalt, detailed ? 10 : 5)
        rod(wrist + up * 0.13, p + up * 0.08, 0.056, 0.026, gilt, 4, 1.18)
        if !detailed { rod(p + up * 0.08, center + up * 0.02, 0.038, 0, ember, 4, 1.05) }
        if i < 5 { rod(a, a + (a - wrist) * 0.088, 0.09, 0, enamel, 5) }
      }
    }
  }
  mutating func alphaBody(_ g: Arena) {
    let t = g.t
    let air = min(1, g.bodyLift / 2)
    let run = min(1, length(g.playerVelocity) * 0.15) * (1 - air)
    let windup = g.dragon.slam?.windup ?? 0
    let strike = g.dragon.slam?.strike ?? 0
    let bob = 0.13 * sin(t * 3.6) - strike * 0.54
    let attack = sin(pi * clamp(g.cast / g.strikeDuration, 0, 1))
    pose(xyz(g.pos, g.bodyLift), g.facing, g.dragon.size)
    let hip = V3(0, 1.84 + bob, -1.55)
    let shoulder = V3(0, 2.38 + bob, 1.2)
    rod(hip, shoulder, 1.04, 1.35, basalt, 10)
    gem(hip, V3(1.44, 1.14, 1.52), garnet)
    gem(shoulder, V3(1.7, 1.52, 1.59), garnet)
    rod(hip - up * 0.55, shoulder - up * 0.68, 0.59, 0.82, 0xeb7942, 9)
    var last = hip
    for j in 1...11 {
      let k = Float(j) / 11
      let p = V3(
        2.35 * k * sin(t * 1.93 - k * 3),
        1.8 + bob - k * 0.97 + k * k * (0.8 + sin(t * 2.72 - k * 4)), -1.55 - 6.6 * k)
      let r = 0.89 - k * 0.81
      if detailed { tailPlates(last, p, r + 0.08, j) }
      rod(last, p, r + 0.13, r, j % 2 == 0 ? garnet : basalt, 7)
      rod(last + up * r, p + up * r, 0.17 * (1 - k) + 0.03, 0.05, ember, 5, 1.13)
      rod(p + up * r, p + V3(0, r * 1.8 + 0.24, -0.54), r * 0.38, 0, gilt, 5, 0.18)
      last = p
    }
    gem(last, V3(0.32, 0.47, 0.85), ember, 1.15)
    for s: Float in [-1, 1] {
      for end: Float in [-1, 1] {
        let stride = sin(g.step * 0.52) * run * end * s
        let grab = g.dragon.grab.map { 1 - min(1, $0.fraction * 4) } ?? 0
        let hit = end > 0 ? max(grab, (g.swing == 1 ? s > 0 : s < 0) ? attack : 0) : 0
        let base = (end > 0 ? shoulder : hip) + V3(s * 1.07, 0, 0)
        let joint = base + V3(s * (0.5 + hit), -0.77, -end * 0.6 + stride * 0.43)
        var paw = V3(
          s * (1.42 + hit * 0.63), 0.35 + max(0, stride) * 0.68 + air * 1.14 + hit * 1.4,
          end * 1.77 + stride * 0.8 - air * 0.93 + hit * 2.5)
        if end > 0 {
          paw += V3(s * windup * 0.55, windup * 1.56, windup * 2.4 + strike * 1.7)
        }
        rod(base, joint, 0.65, 0.39, garnet)
        gem(base, V3(0.71, 0.86, 0.85), scaleRed)
        rod(joint, paw, 0.46, 0.27, basalt)
        let cuff = joint * 0.34 + paw * 0.66
        rod(cuff, cuff + (joint - paw) * 0.12, 0.399, 0.448, gilt, 8, 0.31)
        gem(paw, V3(0.55, 0.38, 0.71), basalt)
        for n: Float in [-1, 0, 1] {
          let toe = paw + V3(n * 0.26, 0, 0.36)
          rod(toe, toe + V3(n * 0.16, -0.23, 0.72 + hit * 0.87), 0.18, 0, enamel, 5, 0.31 + hit)
        }
      }
    }
    let skull = V3(0, g.dragonHeadY - g.dragonLift, 4.26)
    var neck = shoulder
    for j in 1...5 {
      let k = Float(j) * 0.2
      let p = shoulder * (1 - k) + skull * k + up * sin(k * pi) * 0.24
      rod(neck, p, 1.07 - 0.41 * k, 1.02 - 0.41 * k, j % 2 == 1 ? garnet : basalt, 9)
      rod(neck - up * 0.48, p - up * 0.46, 0.63 - k * 0.31, 0.61 - k * 0.31, gilt, 7, 0.24)
      neck = p
    }
    for j in 0...8 {
      let k = Float(j) / 8
      let p = V3(0, 2.56 + 2.08 * k + bob, -1.83 + 5.82 * k)
      gem(p, V3(0.72, 0.47, 0.78), j % 2 == 0 ? garnet : scaleRed)
      let spine = p + V3(0, 0.87 + k * 0.45, -0.68)
      rod(p, spine, 0.37, 0, basalt, 5)
      rod(p + V3(0, 0.13, -0.25), spine, 0.146, 0, gilt, 5, 0.93)
    }
    drakeWings(g)
    dragonShield(g)
    dragonSkull(g, skull)
    pose()
  }
  mutating func dragonShield(_ g: Arena) {
    let t = g.t
    if g.shieldHP > 0 {
      for i in 0..<6 {
        let a = t * 1.26 + Float(i) * pi / 3
        let center = xyz(dir(a) * 3.6, 2.9 + sin(t * 3 + a) * 0.38)
        gem(center, V3(0.19, 0.49, 0.19), Arena.solarTint, 1.18)
        ring(up * center.y, 3.63, 0.07, Arena.solarTint, 1.1, 9, 0.103, a)
      }
    }
  }
  mutating func dragonSkull(_ g: Arena, _ skull: V3) {
    let fire = easeStroke(min(g.dragon.beam, 2.82 - g.dragon.beam) / 0.24)
    let breath: Float = max(
      0.13 + 0.038 * sin(3.6 * g.t), fire, g.dragon.barrage > 0 ? 0.75 + 0.2 * cos(g.t * 28) : 0)
    gem(skull, V3(1.21, 1.05, 1.26), scaleRed)
    gem(skull + V3(0, 0.21, 0.97), V3(0.88, 0.5, 1), garnet)
    let nose = skull + V3(0, 0.19, 1.57)
    gem(nose, V3(0.74, 0.38, 0.41), basalt)
    let jaw = skull + V3(0, -0.34 - breath * 0.58, 1.67)
    rod(skull - up * 0.4, jaw, 0.63, 0.28, basalt)
    rod(skull + V3(0, -0.32, 0.61), jaw + up * 0.18, 0.52, 0.23, ember, 7, 1.4 * breath)
    for s: Float in [-1, 1] {
      let brow = skull + V3(s * 0.81, 0.4, 0.56)
      rod(brow, brow + V3(s * 0.47, 0.5, -0.92), 0.27, 0, basalt)
      gem(brow + V3(0, -0.16, 0.14), V3(0.19, 0.13, 0.44), 0xffef72, 1.8)
      gem(nose + V3(0.28 * s, 0.26, 0.06), V3(0.12, 0.1, 0.17), ember, 1.48)
      let horn = skull + V3(s * 0.61, 0.59, -0.21)
      let bend = horn + V3(s * 0.73, 0.65, -0.97)
      if detailed { drakeFinery(g, skull, s, horn, bend) }
      rod(horn, bend, 0.38, 0.22, basalt)
      rod(bend, bend + V3(s * 0.4, 0.78, -0.76), 0.24, 0, gilt, 6, 0.38)
      rod(bend, bend + V3(-s * 0.06, 0.88, 0.05), 0.14, 0, enamel)
      for j in 0...2 {
        let tooth = skull + V3(s * 0.49, -0.02, 1.47 - Float(j) * 0.32)
        rod(tooth, tooth - up * (j == 0 ? 0.54 : 0.33), 0.135, 0, enamel)
        let cheek = skull + V3(s * 0.89, Float(j) * 0.29 - 0.47, 0)
        rod(
          cheek, cheek + V3(s * 0.68, Float(j) * 0.35 - 0.25, -1.02), 0.34, 0,
          j == 2 ? gilt : basalt)
      }
    }
  }
  // A bipedal stance with jointed shoulders, digitigrade legs and a counterbalancing tail.
  mutating func hybridBody(_ g: Arena) {
    let body = xyz(g.pos, g.bodyLift)
    let size = g.dragon.size
    let air = min(1, g.bodyLift / 2.4)
    let moving = min(1, length(g.playerVelocity) / 8)
    let bob = g.dragonHeadY - g.dragonLift - 5.48 - (g.dragon.slam?.strike ?? 0) * 0.93
    let stride = sin(g.step * 0.49) * moving * (1 - air)
    let spine = V3(0, 2.35 + bob * 0.4, -air * 0.21)
    let chest = V3(0, 4.02 + bob, 0.06)
    let skull = V3(0, 5.48 + bob, 0.4)
    let wingScale = 0.54 + 0.19 * air
    pose(body, g.facing, size)
    let wingRoot = point(chest + V3(0, -2.63 * wingScale, -0.54 - wingScale * 1.1))
    pose(wingRoot, g.facing, size * wingScale)
    drakeWings(g, fold: 1 - 0.58 * air - 0.34 * g.dragon.wings.dive)
    pose(body, g.facing, size)
    // Obsidian underlayer and overlapping red armor, with a molten center on both faces.
    rod(spine, chest, 0.67, 1.07, basalt, 9)
    gem(spine, V3(1.02, 0.65, 0.78), garnet)
    gem(chest, V3(1.51, 0.91, 0.94), basalt, 0, 10)
    rod(chest, skull, 0.65, 0.45, garnet)
    for sign: Float in [-1, 1] {
      for j in 0...3 {
        let u = Float(j)
        let plate = spine + V3(0, 0.21 + u * 0.35, sign * (0.53 + u * 0.077))
        gem(plate, V3(0.71 + 0.11 * u, 0.33, 0.29), j % 2 == 0 ? garnet : scaleRed)
        for s: Float in [-1, 1] {
          rod(
            plate + V3(s * 0.07, -0.13, sign * 0.25),
            plate + V3(s * (0.52 + 0.12 * u), 0.08, sign * 0.13), 0.052, 0.022, gilt, 4, 0.53)
        }
      }
      let core = chest + V3(0, 0.04, sign * 0.9)
      for s: Float in [-1, 1] {
        let ridge = core + V3(s * 1.13, 0.4, -sign * 0.31)
        rod(core - up * 0.28, ridge, 0.21, 0.39, scaleRed)
        rod(
          core - up * 0.36 + V3(0, 0, sign * 0.21), ridge + V3(0, -0.11, sign * 0.33), 0.075, 0.04,
          gilt, 4, 0.59)
      }
      gem(core, V3(0.47, 0.67, 0.26), basalt, 0, 5)
      gem(core + V3(0, 0, sign * 0.18), V3(0.3, 0.47, 0.19), ember, 1.08, 5)
      gem(core + V3(0, 0, sign * 0.3), V3(0.13, 0.29, 0.11), enamel, 1.22 + 0.17 * sin(g.t * 5), 4)
    }
    for s: Float in [-1, 1] {
      let leg = s * stride
      let hip = spine + V3(s * 0.52, 0, 0)
      let knee = V3(s * 0.76, 1.39 + max(0, leg) * 0.44 + air * 0.19, 0.45 + leg * 0.54)
      let heel = V3(
        s * 0.83, 0.53 + max(0, leg) * 0.57 + air * 0.43, -0.29 + leg * 0.93 - air * 0.95)
      let foot = heel + V3(0, -0.27, 0.42)
      rod(hip, knee, 0.56, 0.39, garnet)
      rod(knee, heel, 0.47, 0.24, basalt)
      gem(knee, V3(0.55, 0.59, 0.57), scaleRed)
      gem(knee + V3(0, 0.02, 0.45), V3(0.22, 0.29, 0.16), gilt, 0.36, 5)
      let ankle = heel * 0.74 + knee * 0.26
      rod(ankle, ankle + (knee - heel) * 0.12, 0.335, 0.378, gilt, 7, 0.35)
      rod(heel, foot, 0.31, 0.39, basalt)
      gem(foot, V3(0.47, 0.33, 0.77), garnet)
      for j: Float in [-1, 0, 1] {
        let toe = foot + V3(j * 0.22, 0, 0.33)
        rod(toe, toe + V3(j * 0.12, -0.2, 0.55), 0.134, 0, enamel, 5)
      }
      hybridArm(g, s, chest, leg, air)
    }
    var tail = spine
    for i in 1...10 {
      let k = Float(i) / 10
      let sway = 1.72 * k * sin(g.t * 2.64 - k * 3.2)
      let h = 2.35 - 1.88 * sin(k * 2.1) + air * k + bob
      let next = V3(sway, h, -k * (3.9 + air * 1.23))
      let r = 0.4 - 0.36 * k
      rod(tail, next, r + 0.059, r, i % 2 == 1 ? garnet : basalt)
      rod(next + up * r, next + V3(0, r + 0.33, -0.25), 0.13, 0, gilt, 5, 0.62)
      tail = next
    }
    gem(tail, V3(0.16, 0.26, 0.56), ember, 1.15)
    dragonShield(g)
    let head = point(skull)
    pose(head, g.facing, size * 0.71)
    dragonSkull(g, .zero)
    pose()
  }
  mutating func hybridArm(_ g: Arena, _ s: Float, _ chest: V3, _ leg: Float, _ air: Float) {
    let progress = 1 - clamp(g.cast / g.strikeDuration, 0, 1)
    let slashing = (g.swing == 1 ? s > 0 : s < 0)
    let arc = slashing ? sin(pi * progress) : 0
    let grip = g.dragon.grab.map { min(1, $0.age * 6) * max(0, 1 - $0.fraction * 4) } ?? 0
    let lunge: Float = g.dragon.rush > 0 ? 1 : 0
    let shoulder = chest + V3(s * 1.28, 0.22, -0.05)
    var elbow =
      shoulder + V3(s * (0.43 + arc * 0.34), -1.06 + 0.56 * arc, -0.19 - leg * 0.28 + grip)
    let sweep = s * arc * (1.1 - 4 * progress)
    var wrist =
      chest + V3(s * (1.72 + air * 0.46) + sweep, -1.91 + arc * 1.8, 0.53 - leg * 0.7 - air * 0.75)
    wrist += V3(0, 0.6 * lunge, 1.94 * arc - lunge * 0.94)
    wrist = wrist * (1 - grip) + (chest + V3(s * 0.87, -0.51, 2.58)) * grip
    if let slam = g.dragon.slam {
      let raise = slam.windup
      elbow += V3(s * 0.53, 1.97, 0.53) * raise
      wrist += V3(-s * 0.55, 4.08, 1.34) * raise
      wrist += V3(-s * 0.3, -0.83, 1.05) * slam.strike
      gem(wrist, V3(repeating: 0.78 * max(raise, slam.strike)), ember, 1.15)
    }
    rod(shoulder, elbow, 0.46, 0.32, basalt)
    gem(shoulder, V3(0.78, 0.68, 0.81), garnet)
    gem(shoulder + V3(s * 0.13, 0.22, 0), V3(0.76, 0.52, 0.83), scaleRed)
    for j in 0..<3 {
      let k = Float(j) - 1
      let root = shoulder + V3(s * 0.27, 0.32, k * 0.42)
      rod(
        root, root + V3(s * (0.6 - k * 0.13), 0.79 - abs(k) * 0.22, -0.28), 0.21, 0, gilt, 5, 0.27)
    }
    rod(elbow, wrist, 0.54, 0.35, garnet)
    let cuff = wrist * 0.78 + elbow * 0.22
    rod(cuff, cuff + (elbow - wrist) * 0.16, 0.46, 0.49, gilt, 8, 0.48)
    gem(wrist, V3(0.47, 0.48, 0.49), basalt)
    for j: Float in [-1, 0, 1] {
      let knuckle = wrist + V3(s * 0.23, -0.12 + j * 0.24, 0.2)
      let tip = knuckle + V3(s * 0.13, -0.52 + 0.42 * arc, 0.53 + 0.8 * arc)
      rod(knuckle, tip, 0.14, 0.08, gilt, 5, 0.48)
      rod(tip, tip + V3(-s * 0.18, -0.37, 0.23 + 0.45 * arc), 0.09, 0, enamel, 5, 0.42 + arc)
    }
  }
}
extension Mesh {
  mutating func dragonArt(_ g: Arena) {
    pose()
    let d = g.dragon
    let t = g.t
    if d.flare > 0 {
      let k = 1 - d.flare / 0.9
      let center = xyz(g.pos, g.dragonLift)
      for j in 0..<24 {
        let v = dir(k * 4 + Float(j) * pi / 12)
        let p = center + xyz(v) * (1 + 7 * k) + up * 0.12
        rod(
          p, p + up * (j % 2 == 0 ? 6 : 3) * sin(k * pi) - xyz(v) * 1.9, 0.33 * (1 - k), 0,
          j % 2 == 0 ? ember : gilt, 5, 1.4)
      }
    }
    if let rain = d.shower { fireShower(rain) }
    if let slam = d.slam { dragonSlam(slam, g) }
    if let grab = d.grab {
      let a = xyz(grab.point, grab.lift + 1)
      let u = grab.fraction
      for i in 0...3 {
        let spoke = xyz(dir(t * 9 + Float(i) * pi * 0.5))
        let b = a + spoke * 1.19
        let tip = a + up * 1.4 + spoke * 0.39
        rod(b, tip, 0.22, 0, enamel, 5, 1.26)
        rod(a - up, b, 0.09, 0.25, ember, 6, 1.07)
        rod(b, b + up * min(3, 12 * u) * (2 * u - 1), 0.17, 0, gilt, 4, 1.12)
      }
      if u == 0 { rod(g.muzzle, a, 0.18, 0.09, gilt, 6, 1.14) }
      ring(xyz(grab.land, 0.14), 6 - 2 * u, 0.14, ember, 1.27)
    }
    for shot in d.shots {
      let center = shot.path()
      gem(center, V3(repeating: 0.58), ember, 1.25)
      gem(center + up * 0.15, V3(repeating: 0.49), 0xffed99, 1.58)
      for i in 0..<8 {
        let k = Float(i) / 8
        let a = shot.path(-k * 0.22)
        let b = shot.path(-(k + 0.125) * 0.22)
        rod(a, b, 0.45 * (1 - k), 0.45 * (0.875 - k), i < 2 ? gilt : ember, 5, 1.2)
      }
    }
    for cut in d.cuts {
      pose(cut.origin, cut.bearing)
      let k = 1 - cut.life / 0.32
      for n in -1...1 {
        var outer = V3.zero
        var inner = V3.zero
        for j in 0...24 {
          let u = Float(j) / 24
          let angle = (u * 2.66 - 1.33 + (k - 0.5) * 0.61) * cut.side
          let axis = V3(sin(angle), 0, cos(angle))
          let a = axis * cut.width * (0.59 + 0.44 * k) + up * (sin(angle) * 1.41 + Float(n) * 0.48)
          let b = a - axis * (0.04 + sin(u * pi) * (1 - k) * 1.17)
          if j > 0 {
            quad(outer, inner, b, a, n == 0 ? enamel : ember, 1.39)
            rod(a, outer, 0.046, 0.046, gilt, 3, 1.32)
          }
          outer = a
          inner = b
        }
      }
      pose()
    }
    if d.beam > 0 {
      let start = g.muzzle
      let end = g.beamEnd
      let right = xyz(dir(g.dragonAim + pi / 2))
      let axis = normalize(end - start)
      let normal = cross(right, axis)
      let power = max(0, min(1, (2.82 - d.beam) / 0.47, d.beam * 5))
      let size = power * (1.07 + 0.14 * sin(32 * t))
      gem(start, V3(repeating: size), gilt, 1.5)
      for i in 0...11 {
        let a = Float(i) * pi / 6 + t * 4.8
        let v = (normal * cos(a) + right * sin(a)) * size
        rod(start + v * 2.55 - axis * 1.45, start + v * 0.76, 0, 0.121, gilt, 4, 1.38)
      }
      if d.fire {
        rod(start, end, 0.72 * size, 1.65 * power, 0xffd676, 14, 1.28)
        for n in 0...5 {
          var last = start
          for i in 0...48 {
            let k = Float(i) / 48
            let phase = Float(n) * pi / 3 + k * 17 - t * 10
            let radius = power * (0.97 + k * 1.17 + 0.18 * cos(t * 22 - k * 37))
            let p = start + (end - start) * k + (right * sin(phase) + normal * cos(phase)) * radius
            let r = power * (0.21 + k * 0.19)
            rod(last, p, r, r, n % 2 == 0 ? 0xec3810 : 0xff9218, 5, 0.98)
            last = p
          }
        }
        for j in 0...2 {
          let k = (t * 1.85 + Float(j) / 3).truncatingRemainder(dividingBy: 1)
          let p = start + (end - start) * k
          for i in 0...23 {
            let a = Float(i) * pi / 12
            let f = normal * sin(a) + right * cos(a)
            let r = (1.4 + 2 * k) * size
            rod(p + f * r, p + f * (r - 0.28) - axis * 0.64, 0.093, 0, 0xffb21a, 4, 1.25)
          }
        }
        gem(end, V3(repeating: 2.43 * size), ember, 1.38)
      }
    }
  }
}

extension Mesh {
  // The trails lean toward the center of the field. Each volley rotates to
  // distribute the visible impacts across the same disk as the damage pulse.
  mutating func fireShower(_ rain: FireShower) {
    let center = xyz(rain.center, 0.16)
    let radius = rain.radius
    let age = rain.age
    let fade = clamp(min(age * 6, (rain.end - age) * 3.5), 0, 1)
    ring(center, radius, 0.13 * fade, ember, 1.22, 84)
    for n in 0..<12 {
      let a = Float(n) * tau / 12 + age * 0.31
      ring(center, radius - 0.25, 0.09 * fade, gilt, 1.2, 6, 0.052, a)
      let spoke = xyz(dir(a))
      let tangent = xyz(dir(a + pi / 2))
      let p = center + spoke * (radius - 0.25)
      tri(p - tangent * 0.41, p + tangent * 0.41, p - spoke * fade * 1.06, gilt, 1.28)
    }
    for wave in 0...rain.form.showerWaves {
      let final = wave == rain.form.showerWaves
      let delta = age - rain.impact(wave)
      let decay: Float = final ? 0.45 : 0.32
      guard delta > -rain.fall && delta < decay else { continue }
      let count = final ? 1 : (rain.form == .alpha ? 9 : 7)
      for i in 0..<count {
        let a = Float(i) * tau / Float(count) + Float(wave) * 2.4
        let axis = xyz(dir(a))
        let r = i == 0 ? 0 : radius * (i % 2 == 0 ? 0.79 : 0.48)
        let floor = center + axis * r
        let scale: Float = final ? 2.65 : (i == 0 ? 1.1 : 0.85)
        let drift = final ? V3(0, 1, 0) : normalize(up + axis * 0.27 + V3(0.16, 0, 0.06))
        if delta < 0 {
          let u = 1 + delta / rain.fall
          let head = floor + drift * (26 * (1 - u * u) + 0.32)
          let width = scale * min(1, u * 5)
          let tail = (final ? Float(13) : 8) * min(1, u * 3)
          ring(floor, scale * (1.65 - u * 0.61), 0.085, gilt, 1.13, 18)
          rod(head, head + drift * tail, width * 0.82, 0, scaleRed, 7, 0.84)
          rod(head, head + drift * tail * 0.58, width, 0, ember, 7, 1.25)
          gem(head, V3(1, 1.27, 1) * width, gilt, 1.28)
          gem(head - drift * width * 0.44, V3(repeating: width * 0.88), enamel, 1.45)
          for j in 0..<(final ? 9 : 3) {
            let phase = Float(j) * 2.4 + a + age * 6
            let offset = xyz(dir(phase)) * width
            let base = head + offset * 0.85
            rod(base, head + drift * tail * 0.53 + offset * 1.44, 0.2 * width, 0, gilt, 4, 1.25)
            gem(
              head + drift * tail * 0.74 + offset * 1.58, V3(0.13, 0.43, 0.13) * width, ember, 1.24)
          }
        } else {
          let p = delta / decay
          let burst = final ? radius : 3.9
          ring(floor, 0.5 + (burst - 0.5) * sqrt(p), (1 - p) * 0.45, gilt, 1.33, final ? 70 : 24)
          for j in 0..<(final ? 16 : 5) {
            let ray = xyz(dir(a + Float(j) * 2.4))
            let root = floor + ray * scale * (0.38 + p)
            let tip = root + (ray * 1.19 + up * (j % 2 == 0 ? 4.2 : 2.8)) * scale * (1 - p)
            rod(root, tip, 0.59 * (1 - p) * scale, 0, j % 2 == 0 ? ember : gilt, 5, 1.2)
          }
        }
      }
    }
  }
  mutating func dragonSlam(_ slam: DragonSlam, _ g: Arena) {
    let center = xyz(slam.land, 0.18)
    let r = slam.radius
    if !slam.impacted {
      let progress = slam.progress
      let shrink = 1 - progress
      ring(center, r, 0.12, gilt, 1.18)
      ring(center, r * shrink + 0.3, 0.22, ember, 1.28)
      let hand = xyz(g.pos, g.dragonLift + 0.68)
      for i in 0..<12 {
        let axis = xyz(dir(Float(i) * pi / 6 + progress * 1.6))
        let p = center + axis * (r - 0.36)
        rod(p, p - axis * 1.78, 0.24, 0, gilt, 4, 1.21)
        let streak = hand + axis * (slam.form == .alpha ? 2.64 : 1.82)
        let length = 0.6 + progress * 6
        rod(streak, streak + up * length + axis * 1.6, 0.26, 0, ember, 5, 1.26)
        rod(streak, streak + up * length * 0.58 + axis, 0.28, 0, gilt, 4, 1.35)
      }
      return
    }
    // A fast ring at the shock front, followed by a crown of broken ground.
    let u = clamp(slam.after / 0.65, 0, 1)
    let pulse = min(1, sqrt(u * 1.75))
    let front = 1 + (r - 1) * pulse
    let fade = 1 - u
    ring(center, front, fade * 0.5, enamel, 1.37, 72)
    ring(center, front - 0.46, fade * 0.42, ember, 1.26, 72)
    for n in 0..<18 {
      let theta = Float(n) * tau / 18 + slam.heading
      let axis = xyz(dir(theta))
      let side = xyz(dir(theta + pi / 2))
      var last = center + axis * 1.84
      for k in 1...4 {
        let offset = sin(Float(n * 12 + k * 7)) * 0.83
        let next = center + axis * (front * Float(k) / 4) + side * offset
        rod(last, next, 0.21 * fade, 0.14 * fade, k % 2 == 0 ? gilt : ember, 4, 1.36)
        last = next
      }
      let point = center + axis * front
      let peak = (n % 2 == 0 ? Float(5.2) : 3.5) * fade
      rod(point, point + up * peak - axis * 1.32, fade * 0.87, 0, ember, 5, 1.22)
      rod(point, point + up * peak * 0.7 + axis * 0.46, fade * 0.65, 0, gilt, 5, 1.37)
      let rock = center + axis * r * (0.3 + u * 0.67) + up * (4 * u * fade * (3.1 + sin(theta * 4)))
      gem(rock, V3(0.47, 0.72, 0.45) * fade, basalt, 0.2, 5)
      gem(rock - up * 0.36 * fade, V3(0.38, 0.48, 0.32) * fade, ember, 1.08, 5)
    }
  }
}

extension Mesh {
  // The membrane is anchored to the moving wrist and both finger bones.
  // Camber builds in the center and vanishes at each rib.
  mutating func membrane(_ wrist: V3, _ a: V3, _ b: V3, _ phase: Float, _ dive: Float) {
    let curl = (0.47 + 0.14 * sin(phase)) * (1 - 0.57 * dive)
    let spine = a - wrist
    let span = b - a
    func sample(_ u: Float, _ v: Float) -> V3 {
      let curve = sin(pi * u)
      let radial = spine + span * u
      let reach = v - curve * v * v * 0.20
      let ripple = 0.062 * sin(phase * 1.7 - 7 * v + 2 * u)
      let sag = curve * (curl * sin(pi * v) + (ripple - 0.16) * v * v)
      return wrist + radial * reach + up * sag
    }
    func skin(_ u: Float, _ v: Float) -> Vertex {
      let du = sample(u + 0.01, v) - sample(u - 0.01, v)
      let dv = sample(u, v + 0.01) - sample(u, v - 0.01)
      let normal = cross(du, dv)
      let n = normal * (1 / max(0.000001, length(normal)))
      let edge = sin(u * pi)
      let shade = sin(v * 2.1) * edge
      let rgb = V3(0.22, 0.019, 0.19) + V3(0.69, 0.116, 0.048) * shade + V3(0.16, 0.03, 0.012) * v
      var result = vertex(sample(u, v), Half4(V4(rgb, 0.23)), n)
      result.texture(u * 12, v * 12)
      return result
    }
    let arc = 12
    let ribs = 13
    for i in 0..<arc {
      let u = Float(i) / Float(arc)
      let w = Float(i + 1) / Float(arc)
      var left = skin(u, 0)
      var right = skin(w, 0)
      for j in 1...ribs {
        let v = Float(j) / Float(ribs)
        let l = skin(u, v)
        let r = skin(w, v)
        vertices.append(left)
        vertices.append(l)
        vertices.append(r)
        if j > 1 {
          vertices.append(left)
          vertices.append(r)
          vertices.append(right)
        }
        left = l
        right = r
      }
      material = 0
      rod(sample(u, 1), sample(w, 1), 0.037, 0.037, gilt, 4, 1.02)
      for k: Float in [0.68, 0.74] {
        let r = k + sin(pi * u) * 0.074
        let t = k + sin(pi * w) * 0.074
        rod(sample(u, r), sample(w, t), 0.017, 0.017, k < 0.70 ? ember : gilt, 3, 0.85)
      }
      material = 7
    }
    material = 0
    for k: Float in [0.28, 0.72] {
      var last = sample(0, k)
      for i in 1...6 {
        let p = Float(i) / 6
        let next = sample(p * 0.48, k + p * 0.21)
        rod(last, next, 0.044 * (1.1 - p), 0.044 * (1 - p), ember, 4, 1.02)
        last = next
      }
    }
  }
  mutating func drakeFinery(_ g: Arena, _ skull: V3, _ side: Float, _ horn: V3, _ bend: V3) {
    for j in 1...4 {
      let p = Float(j) * 0.18
      let anchor = horn + (bend - horn) * p
      let radius = 0.398 - 0.155 * p
      rod(
        anchor, anchor + (bend - horn) * 0.05, radius, radius - 0.022, j == 4 ? gilt : scaleRed, 12,
        0.26)
    }
    let eye = skull + V3(side * 0.946, 0.222, 0.735)
    gem(eye, V3(0.067, 0.117, 0.098), basalt, 0.1, 5)
    gem(eye + V3(side * 0.041, 0.061, 0.048), V3(repeating: 0.039), enamel, 1.5)
    // Two trailing golden whiskers flex with the dragon's head.
    var last = skull + V3(side * 0.5, 0.04, 1.61)
    for i in 1...15 {
      let u = Float(i) / 15
      let sway = sin(g.t * 3.7 + side - u * 4.1)
      let p =
        skull
        + V3(
          side * (0.5 + 1.66 * u + 0.24 * sin(u * pi)),
          0.04 + 0.27 * u - 0.36 * sin(u * pi * 1.6) + sway * u * 0.24,
          1.61 + 0.39 * sin(u * pi) - 1.64 * u * u)
      rod(last, p, 0.061 - 0.046 * u, 0.058 - 0.046 * u, gilt, 5, 0.65)
      last = p
    }
    gem(last, V3(0.09, 0.14, 0.09), ember, 1.21)
  }
  mutating func tailPlates(_ start: V3, _ end: V3, _ radius: Float, _ index: Int) {
    let axis = normalize(end - start)
    let width = normalize(cross(up, axis))
    let top = cross(axis, width)
    for i in -2...2 {
      let angle = Float(i) * 0.58
      let normal = width * sin(angle) + top * cos(angle)
      let across = (width * cos(angle) - top * sin(angle)) * radius * 0.32
      let root = start + normal * radius
      let peak = (start + end) * 0.5 + normal * radius * 1.21
      let tip = end + normal * radius * 1.08 + axis * radius * 0.25
      for sign: Float in [-1, 1] {
        let edge = root + sign * across + axis * radius * 0.38
        tri(root, edge, peak, scaleRed, 0.12)
        tri(peak, edge, tip, index % 2 == 0 ? garnet : 0xb12033, 0.13)
        rod(edge, tip, 0.022 * radius, 0.01 * radius, gilt, 3, 0.94)
      }
    }
  }
}
