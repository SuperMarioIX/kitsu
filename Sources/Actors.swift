import Foundation
import simd

extension Mesh {
  mutating func fox(_ g: Arena) {
    let t = g.t
    let first = vertices.count
    let crouch = g.motion.crouch
    let tuck = g.motion.tuck
    let impact = g.motion.compression
    let rush = g.burstPose
    let run =
      min(1, length(g.playerVelocity) / 7) * (1 - crouch) * (1 - tuck) * (1 - rush)
      * (1 - g.dragon.wings.air)
    let stride = sin(g.step * 0.79) * run
    let lift = 0.02 + stride * stride * 0.084 + 0.019 * sin(t * 3)
    let swingPose=g.pickPose
    let load:Float = g.holdingPick ? swingPose.wind : 0
    let drive:Float = g.holdingPick ? swingPose.strike : 0
    let hip = lift - drive*0.126 + load*0.046 - 0.31 * crouch - 0.146 * impact - 0.105 * rush
    if detailed { material = 6 }
    let coat = 0x1a3047
    let trim = 0xffb533
    let white = 0xfff2d8
    let red = 0xe32c24
    let color = g.useWeapon ? g.profile.weapon.hue : (g.power?.shade ?? 0x70ffde)
    pose(xyz(g.pos, lift), g.facing)
    if g.safe > 0 && g.dash <= 0 && g.damage > 0 { flash = 0.16 * (1 + sin(t * 35)) }
    for d: Float in [-1, 1] {
      let stepHeight = max(0, cos(g.step * 0.79) * d) * run
      let bend = (d > 0 ? 0.32 : 0.19) * tuck + 0.22 * impact
      let footY = 0.135 + stepHeight * 0.21 + (d > 0 ? 0.205 : 0.084) * tuck
      let footZ =
        stride * d * 0.36 + d * (tuck * 0.31 + rush * 0.43) + (d > 0 ? 0.64 : 0.32) * crouch
      let ankle = V3(d * (0.16 + 0.082 * crouch + drive*0.095), footY, footZ + d*0.19*(load+drive))
      var knee = V3(d * 0.17, 0.38 + stepHeight * 0.143, 0.108 + footZ * 0.52 + run * 0.11)
      knee += V3(
        d * 0.09 * crouch, bend * 0.6 - 0.32 * impact + (d > 0 ? -0.13 : 0.044) * crouch,
        bend * 0.61)
      rod(V3(d * 0.13, 0.62 + hip - lift, 0), knee, 0.164, 0.145, coat)
      rod(knee, ankle, 0.137, 0.11, coat)
      box(ankle + V3(0, 0, 0.044), V3(0.237, 0.19, 0.34), 0x442434)
      box(ankle + V3(0, -0.067, 0.044), V3(0.251, 0.07, 0.354), 0x231c34)
      post(ankle + up * 0.08, 0.07, 0.138, 0.146, trim)
    }
    let upper = vertices.count
    let twist =
      0.42*load-0.12*drive*g.pickSide + 0.11 * stride + (g.useWeapon ? g.wristTurn : g.thrust * (g.swing == 1 ? 0.26 : -0.26))
    pose(xyz(g.pos, hip), g.facing + twist)
    if g.safe > 0 && sin(t * 35) > 0 { flash = 0.3 }
    post(up * 0.39, 0.66, 0.409, 0.27, coat, 9)
    post(up * 0.418, 0.057, 0.418, 0.399, trim, 9)
    post(up * 0.75, 0.13, 0.35, 0.34, 0x723338)
    post(up * 0.84, 0.047, 0.348, 0.346, trim)
    // White-tipped tail and a short split mantle.
    foxTail(t, run + rush, tuck, crouch)
    for d: Float in [-1, 1] {
      let hand = g.handPos(d, stride)
      let shoulder = V3(d * 0.262, 0.97, 0)
      let elbow = (shoulder + hand) * 0.5 + V3(0.13 * d, -0.14, -0.09)
      rod(shoulder, elbow, 0.184, 0.155, 0x216270)
      rod(elbow, hand, 0.152, 0.121, 0x2b6578)
      gem(hand, V3(repeating: 0.149), 0x462434)
      gem(V3(d * 0.33, 0.995, 0), V3(0.211, 0.165, 0.23), trim)
    }
    let arm = g.thrust * 0.29
    let staff = V3(-0.73, 1.57 + arm, 0.36 + arm)
    if g.useWeapon, let rune = g.profile.rune, !g.holdingPick {
      for j in 0..<5 {
        let angle = t * 4 + Float(j) * tau / 5
        gem(
          staff + V3(cos(angle) * 0.22, sin(angle) * 0.19, 0), V3(repeating: 0.052),
          runeColors[rune], 1.3)
      }
    }
    if g.holdingPick {
      swingPick(g)
    } else if !g.useWeapon {
      let center = staff + V3(-0.09, g.thrust * 0.19 - 0.17, g.thrust * 0.6)
      gem(center, V3(repeating: 0.19 + g.thrust * 0.13), color, 1.32)
      for j in 0..<7 {
        let v = Float(j) * tau / 7 + t * 2.8
        let edge = center + V3(sin(v), cos(v), sin(v + t * 4)) * 0.36
        gem(edge, V3(0.043, 0.099, 0.043), j % 2 == 0 ? color : white, 1.14)
      }
      ring(center, 0.33, 0.026, color, 1.25, 16)
    } else if !g.closeCombat {
      archery(g)
    } else {
      let start = vertices.count
      let grip = g.handPos(-1, stride)
      weapon(g, grip, color)
      sweepWeapon(g, start, grip)
      if g.cast > 0 {
        edgeTrail(g, -1)
        if g.profile.weapon.style == .pair { edgeTrail(g, 1) }
      }
    }
    if g.useWeapon && !g.holdingPick && g.profile.tigerBonus>1 {
      let pommel=g.handPos(-1,stride)
      for j in 0..<6 {
        let f=t*3.6+Float(j)*2.4
        gem(pommel+V3(0.23*cos(f),0.22*sin(f+f),0.22*sin(f)),V3(0.032,0.059,0.031),j%2==0 ? 0xff9f23:0xffed84,1.51,4)
      }
    }
    // Scarf with animated folds.
    post(up * 1.016, 0.185, 0.4, 0.367, red, 10)
    var a = V3(0.14, 1.11, -0.235)
    for i in 1...8 {
      let s = Float(i) / 8
      let b = V3(
        0.14 + 0.9 * s, 1.126 - 0.32 * s + 0.138 * sin(t * 6 - s * 6) * s + run * s * 0.27,
        -0.235 - s * (0.61 + run * 0.58))
      let height: Float = i == 8 ? 0.074 : 0.17
      quad(a, a - up * 0.17, b - up * height, b, i == 7 ? trim : red)
      a = b
    }
    pose(xyz(g.pos, hip), g.facing + 0.04 * sin(g.t * 1.87) * (1 - run))
    let head = V3(0, 1.49, 0)
    gem(head, V3(0.542, 0.512, 0.478), white, 0, 9)
    for d: Float in [-1, 1] {
      let ear = V3(d * 0.279, 1.765, -0.04)
      let flick = pow(max(0, sin(2.1 * t + d)), 22)
      let tip = V3(d * (0.489 + 0.126 * flick), 2.269 - 0.11 * flick, -0.118 - run * 0.19)
      rod(ear, tip, 0.208, 0.018, white, detailed ? 12 : 5)
      if detailed {
        let tuft = V3(d * 0.34, 1.32, -0.19)
        for i in 0..<3 {
          let base = tuft + up * (Float(i) * 0.062)
          rod(
            base, base + V3(d * (0.21 + Float(i) * 0.032), -0.165 + Float(i) * 0.065, -0.09), 0.091,
            0, white, 7)
        }
        let pupil = V3(d * 0.224, 1.497, 0.417)
        gem(pupil, V3(0.017, 0.017, 0.012), white, 0.89, 6)
        rod(ear + V3(0, 0, -0.18), tip + V3(0, 0, -0.012), 0.076, 0, 0xd43f34, 6)
      }
      rod(mix(ear, tip, t: V3(repeating: 0.66)), tip, 0.082, 0.015, red, 5)
      tri(ear + V3(-0.116, 0, 0.143), ear + V3(0.116, 0, 0.143), tip + V3(0, -0.12, 0.083), red)
      box(V3(0.213 * d, 1.485, 0.383), V3(0.173, 0.082, 0.053), 0x381f30, 0, d * 0.37)
      box(V3(0.301 * d, 1.385, 0.301), V3(0.137, 0.05, 0.13), red, 0, d * 0.31)
      rod(V3(d * 0.29, 1.33, 0), V3(d * 0.601, 1.26, -0.01), 0.17, 0, white, 5)
      box(V3(0.254 * d, 1.57, -0.34), V3(0.18, 0.084, 0.061), red, 0, d * 0.61)
    }
    gem(V3(0, 1.35, 0.398), V3(0.212, 0.15, 0.171), white)
    gem(V3(0, 1.38, 0.532), V3(0.076, 0.057, 0.05), 0x2c1e33)
    box(V3(0, 1.68, 0.386), V3(0.132, 0.132, 0.05), red, 0, pi / 4)
    box(V3(0, 1.49, -0.435), V3(0.155, 0.155, 0.048), red, 0, pi / 4)
    mantle(g.race, t)
    armorMesh(g.profile, t)
    solarAegis(g, t)
    pose()
    material = 0
    let weight = -0.145 * run - 0.26 * impact + 0.94 * crouch
    let tilt = weight + 0.16*load - 0.235*drive + 0.033 * g.motion.speedY * tuck
    if abs(tilt) > 0.001 {
      let axis = xyz(dir(g.facing + pi / 2))
      poseRange(upper, xyz(g.pos, 0.58 + hip), simd_quatf(angle: tilt, axis: axis))
    }
    if g.dash > 0 {
      let axis = normalize(cross(up, xyz(g.dashVector)))
      poseRange(first, xyz(g.pos, 0.52), simd_quatf(angle: rush * 0.58, axis: axis))
    }
  }
  mutating func monster(_ e: Foe, _ t: Float) {
    if e.kind.sovereign {
      sovereign(e, t)
      return
    }
    if e.kind == .nadir {
      kingOfNight(e, t)
      return
    }
    if e.kind.guardian {
      guardian(e, t)
      return
    }
    if e.kind == .aster {
      asterion(e, t)
      return
    }
    let fly = e.kind.flies
    let boss = e.kind.boss
    let jump = fly ? e.size * (0.78 + 0.17 * sin(t * 4 + e.pace)) : 0.069 * abs(sin(e.pace))
    let body = e.kind.hue
    let armor = 0x262038
    let eye = e.ice > 0 ? 0x61ffff : 0xff5432
    let gold = 0xffb733
    pose(xyz(e.pos, jump), e.face, e.size)
    if e.ice > 0 {
      tint = V3(0.64, 1.42, 1.95)
      flash = 0.12
    }
    if e.flash > 0 { flash = e.flash * 4.7 }
    let bob = 0.035 * sin(t * 3 + Float(e.id)) - (e.wind > 0 ? 0.13 : 0)
    let c = up * (0.95 + bob)
    if e.kind == .spider || e.kind == .queen || e.kind == .wolf {
      beast(e, t, c)
    } else {
      gem(c, V3(0.766, 0.822, 0.659), body, 0, 8)
      gem(c + V3(0, 0.062, 0.263), V3(0.593, 0.524, 0.462), armor, 0, 8)
      for d: Float in [-1, 1] {
        if fly {
          let tip = c + V3(1.68 * d, 0.44 + 0.5 * sin(t * 9), -0.33)
          let shoulder = c + V3(0.36 * d, 0, 0)
          let joint = c + V3(1.01 * d, 0.64, -0.18)
          rod(shoulder, joint, 0.112, 0.065, armor)
          rod(joint, tip, 0.078, 0, armor)
          tri(shoulder, joint, tip, 0x874dbc)
          tri(shoulder, tip, c + V3(1.18 * d, -0.29, 0), 0xba51ba)
        } else {
          let foot = V3(0.283 * d, 0.211, 0.175 * sin(e.pace) * d)
          gem(foot, V3(0.26, 0.27, 0.33), armor)
          let fist = c + V3(d * 0.761, e.wind > 0 ? 0.62 : -0.22 + d * sin(e.pace) * 0.15, 0.17)
          rod(c + V3(d * 0.448, 0, 0), fist, 0.204, 0.229, body)
          gem(fist, V3(repeating: e.kind == .oni ? 0.292 : 0.386), armor)
          post(fist - up * 0.09, 0.092, 0.32, 0.32, boss ? gold : body)
          if e.kind != .oni { gem(c + V3(0.635 * d, 0.305, 0), V3(0.398, 0.245, 0.51), 0x4f4251) }
        }
        let root = c + V3(d * 0.407, 0.439, 0)
        let bend = root + V3(d * 0.251, 0.224, 0.087)
        rod(root, bend, 0.204, 0.121, boss ? gold : 0xffc693, 6)
        rod(bend, bend + V3(0.071 * d, 0.4, -0.036), 0.125, 0, boss ? gold : 0xffebc1, 6)
        let brow = c + V3(0.239 * d, 0.074, 0.635)
        box(brow, V3(0.268, 0.114, 0.11), eye, 1.18, d * 0.37)
        box(brow + up * 0.145, V3(0.422, 0.124, 0.127), body, 0, d * 0.37)
        rod(c + V3(0.152 * d, -0.15, 0.61), c + V3(0.16 * d, -0.32, 0.612), 0.067, 0, 0xfff3d6, 4)
      }
      box(c + V3(0, 0.37, 0.57), V3(0.156, 0.156, 0.133), boss ? gold : eye, 0.61, pi / 4)
      if e.kind == .drake {
        for i in 0..<5 {
          let p = V3(sin(t * 3 + Float(i) * 0.46) * 0.27, 0.4, -Float(i) * 0.43)
          gem(p, V3(repeating: 0.41 - Float(i) * 0.061), body)
          post(p + up * 0.14, 0.4, 0.15, 0, 0xff941b, 4, 0.82)
        }
        gem(c + V3(0, -0.2, 0.63), V3(0.45, 0.29, 0.48), body)
      }
      if e.kind == .glacier || e.kind == .titan {
        let col = e.kind == .glacier ? 0x98f6ff : 0xffc236
        for d: Float in [-1, 1] {
          box(c + V3(0.73 * d, 0.38, 0), V3(0.64, 0.51, 0.82), body, 0, d * 0.23)
          for j in -1...1 {
            let root = c + V3(0.73 * d, 0.48, Float(j) * 0.25)
            rod(root, root + V3(d * 0.23, 0.67, Float(j) * 0.18), 0.19, 0, col, 4, 0.65)
          }
        }
      }
      if e.kind == .wisp || e.kind == .shade {
        post(c - up * 0.46, 0.06, 0.83, 0.83, 0x9834db, 8, 0.48)
        for j in 0..<5 {
          let v = xyz(dir(Float(j) * tau / 5 + t))
          gem(c + v * 0.93 + up * sin(Float(j) + t) * 0.32, V3(0.12, 0.24, 0.12), 0xf254ff, 1.2)
        }
      }
    }
    if e.kind == .king || e.kind == .queen {
      post(c + up * 0.67, 0.18, 0.44, 0.53, gold)
      for d in -2...2 {
        post(c + V3(Float(d) * 0.186, 0.81, 0), d == 0 ? 0.36 : 0.216, 0.135, 0, gold, 4)
      }
    }
    pose()
    if e.wind > 0 {
      let point = xyz(e.pos, 0.058)
      if e.kind.ranged {
        if e.kind == .queen || e.kind == .shade {
          ring(xyz(e.focus, 0.106), 3, 0.21, 0xff2236, 0.77)
        }
        for i in 0..<12 {
          let p = point + xyz(e.focus - e.pos) * Float(i) / 12
          rod(p, p + xyz(e.focus - e.pos) * 0.043, 0.037, 0.037, 0xff4434, 4, 0.87)
        }
      } else {
        ring(point, e.radius, 0.066, 0xfb3528, 0.62)
        ring(point, e.radius - 0.075, 0.21, 0xff5125, 0.91, 60, 1 - e.wind / e.strike)
      }
    }
  }
}
extension Mesh {
  mutating func dynamic(_ g: Arena) {
    vertices.removeAll(keepingCapacity: true)
    dragonVertices = 0
    if g.dragon.size > 0.06 {
      if detailed { material = 5 }
      if g.dragon.form == .hybrid { hybridBody(g) } else { alphaBody(g) }
      material = 0
      if g.dragonLift == 0 && (g.motion.crouch > 0 || g.burstPose > 0 || g.motion.compression > 0) {
        let k = g.motion.crouch * 0.34 + g.motion.compression * 0.12 + g.burstPose * 0.11
        let lean = g.hybrid ? k * 1.21 : k * 0.29
        let pivot = xyz(g.pos, g.bodyLift + (g.hybrid ? 2.5 : 1.8))
        poseRange(0, pivot, simd_quatf(angle: -lean, axis: xyz(dir(g.facing + pi / 2))))
        for i in vertices.indices {
          vertices[i].p.y -= min(max(0, vertices[i].p.y - g.bodyLift), 2.7) * k
        }
      }
    } else {
      fox(g)
      if g.bodyLift > 0 {
        for j in vertices.indices { vertices[j].p.y += g.bodyLift }
      }
      if g.dragonLift > 0 {
        pose(xyz(g.pos, g.dragonLift + 0.53), g.facing, 0.295)
        drakeWings(g)
        pose()
      }
    }
    if g.dragon.size > 0.06 || g.bodyLift > 0 || g.holdingPick { dragonVertices = vertices.count }
    if g.dragonLift > 0 && !g.dragon.diving {
      let pose = DragonPose(g)
      if g.dragon.wings.tilt != 0 || !g.alpha { poseRange(0, pose.pivot, pose.pitch) }
      if abs(g.dragon.wings.bank) > 0.0001 { poseRange(0, pose.pivot, pose.bank) }
    }
    #if KITSU_PC
      actorRanges.removeAll(keepingCapacity: true)
      actorRanges[-1] = 0..<vertices.count
    #endif
    if g.voyage.dip > 0 { swimPose(g) }
    movementArt(g)
    if g.dragon.active { dragonArt(g) }
    if g.challenge { throne(g) }
    for cast in g.casts {
      let phase = (cast.duration - cast.life) / 0.64
      if phase >= 0 && phase < 1 {
        let p = xyz(cast.origin, 0.18)
        let radius = 0.64 + 3.35 * phase
        ring(p, radius, 0.19 * (1 - phase), cast.p.shade, 1.09, 42)
        for j in 0..<8 {
          let edge = p + xyz(dir(Float(j) * pi / 4 + phase)) * radius
          rod(
            edge, edge + up * 1.45 * sin(pi * phase), 0.15 * (1 - phase), 0, cast.p.shade, 4, 1.09)
        }
      }
    }
    skillArt(g)
    details(g)
    voyageArt(g)
    for trail in g.trails { weaponTrail(trail) }
    if g.inCave {
      miningArt(g)
      caveMotes(g)
    } else if g.surface {
      frontier(g)
      forgeSparks(g)
      airbornePetals(g)
    }
    if g.atHome {
      encounters(g)
      if !g.challenge { miningArt(g) }
    }
    for e in g.monsters where e.life > 0 && length(e.pos - g.pos) < 47 {
      let start = vertices.count
      let detail = detailed
      if !e.kind.boss && length_squared(e.pos - g.pos) > 26 * 26 { detailed = false }
      monster(e, g.t)
      #if KITSU_PC
        actorRanges[e.id] = start..<vertices.count
      #endif
      detailed = detail
      let y = g.altitude(of: e)
      if y > 0 {
        for j in start..<vertices.count { vertices[j].p.y += y }
      }
    }
    for b in g.bolts {
      let shade = b.power?.shade ?? b.weapon?.hue ?? 0xff3822
      let d = normalize(b.velocity)
      let r: Float = b.hostile ? 0.284 : b.finisher ? 0.44 : 0.185
      if b.finisher {
        ring(b.pos, 0.64, 0.075, shade, 1.34)
        gem(b.pos, V3(repeating: 0.34), 0xfffabc, 1.45)
      }
      gem(b.pos, V3(repeating: r), shade, 1.5)
      rod(b.pos, b.pos - d * 1.38, r, 0, shade, 6, 0.8)
      if let p = b.power {
        let normal = normalize(cross(d, abs(d.y) < 0.95 ? up : V3(0, 0, 1)))
        let other = cross(normal, d)
        for sign: Float in [-1, 1] {
          var prev = b.pos
          for j in 1...9 {
            let k = Float(j) / 9
            let a = k * 5.7 + g.t * 14
            let point =
              b.pos - d * (k * 2.62) + (normal * sin(a) + other * cos(a)) * (sign * r * (2.2 - k))
            rod(
              prev, point, r * 0.42 * (1 - k), r * 0.25 * (1 - k), p == .wyrm ? 0xffb423 : shade, 4,
              1.29)
            prev = point
          }
        }
      }
      if let w = b.weapon {
        let side = xyz(unit(xz(cross(up, d))))
        switch w {
        case .bow, .crossbow, .hourglass, .falcon:
          let tail = b.pos - d * 1.58
          rod(tail, b.pos, 0.042, 0.038, 0xffdcaa, 5, 0.5)
          rod(b.pos, b.pos + d * 0.46, 0.16, 0, w.hue, 5, 1.32)
          for wing: Float in [-1, 1] {
            tri(tail, tail + d * 0.38, tail + side * wing * 0.14, w.hue, 1.16)
          }
        default: break
        }
      }
      if b.power == .prism || b.power == .dune || b.power == .blood || b.power == .gravity {
        for k in 0..<4 {
          let f = g.t * 11 + Float(k) * pi / 2
          let v = xyz(dir(f)) * 0.42 + up * 0.31 * sin(f * 2)
          if b.power == .prism {
            rod(b.pos + v, b.pos + v + d * 0.63, 0.13, 0, shade, 5, 1.02)
          } else {
            gem(b.pos + v, V3(repeating: 0.093), shade, 0.94, 5)
          }
        }
        if b.power == .gravity { gem(b.pos, V3(repeating: 0.28), 0x150837) }
      }
      if b.power == .raven || b.power == .wyrm {
        let side = xyz(unit(xz(cross(up, d))))
        for sign: Float in [-1, 1] {
          let wing = b.pos + side * sign * 0.48 + up * (sin(g.t * 28) * 0.36)
          rod(b.pos, wing, 0.185, 0.083, shade, 5, 1)
          rod(wing, wing - d * 0.43 + side * sign * 0.41, 0.14, 0, shade, 5, 1)
        }
      }
      if b.power == .wind {
        let wing = xyz(unit(xz(cross(up, d))))
        for i: Float in [-1, 1] {
          rod(b.pos, b.pos - d * 0.41 + wing * i * 0.68, 0.105, 0, shade, 5, 1.2)
        }
      }
      switch b.power {
      case .void:
        gem(b.pos, V3(repeating: 0.259), 0x340449)
        ring(b.pos, 0.44, 0.08, shade, 1.2, 16)
        ring(b.pos + up * 0.14, 0.32, 0.046, 0xc554ff, 1.1, 16)
      case .sun:
        let normal = normalize(cross(d, up))
        let axis = cross(normal, d)
        for j in 0..<8 {
          let a = Float(j) * pi / 4 + g.t * 8
          let v = normal * sin(a) + axis * cos(a)
          rod(b.pos + v * 0.23, b.pos + v * 0.51, 0.074, 0, 0xffaf15, 4, 1.14)
        }
      case .fire:
        for j in 0..<6 {
          let tail = Float(j) * 0.23
          let p = b.pos - d * tail + up * (tail * tail * 0.23)
          let flame = V3(0.22, 0.36, 0.21) * (1 - tail * 0.65)
          gem(p, flame, j == 0 ? 0xffce2f : 0xff4a0b, 0.81, 5)
        }
      case .frost:
        rod(b.pos - d * 0.18, b.pos + d * 0.72, 0.21, 0, 0x59cfff, 5, 1.12)
        for j in 1...4 {
          let p = b.pos - d * Float(j) * 0.37
          gem(p + up * (j % 2 == 0 ? 0.22 : -0.22), V3(0.091, 0.15, 0.091), 0x7ffaff, 1, 5)
        }
      case .thunder:
        var start = b.pos
        for j in 1...7 {
          let point = b.pos - d * (Float(j) * 0.45) + up * (j % 2 == 0 ? -0.16 : 0.18)
          rod(start, point, 0.06, 0.05, shade, 4, 1.23)
          start = point
        }
      default: break
      }
    }
    for l in g.links {
      var a = l.a
      for i in 1...6 {
        let b = l.a + (l.b - l.a) * (Float(i) / 6) + up * (i % 2 == 0 ? 0 : 0.34)
        rod(a, b, 0.091, 0.06, l.color, 4, 1.65)
        a = b
      }
    }
    for r in g.rings {
      let k = 1 - r.time / 0.421
      ring(
        xyz(r.pos, 0.101), r.radius * sqrt(k), min(r.radius * sqrt(k), r.time * 0.78), r.color, 1.14
      )
      ring(xyz(r.pos, 0.308), r.radius * k, r.time * 0.33, r.color, 1.25)
    }
    for b in g.bits {
      let r = b.size * min(b.time * 5, 1)
      if length_squared(b.velocity) > 14 {
        rod(b.pos, b.pos - b.velocity * 0.076, r, 0, b.color, 4, 1.18)
      } else {
        gem(b.pos, V3(repeating: r), b.color, 0.94, 4)
      }
    }
    for i in 0..<130 {
      let f = Float(i)
      let t = g.t
      let height = (f * 4.51 - t * 0.72).truncatingRemainder(dividingBy: 10)
      let p = xyz(
        g.pos + dir(f * 12.1) * abs(17 * sin(f * 2.22)) + V2(sin(t + f), cos(t + 2 * f)),
        height < 0 ? height + 10 : height)
      let v = xyz(dir(f + t * 2)) * 0.116
      let w = V3(-v.z, sin(t * 4 + f) * 0.09, v.x) * 0.6
      quad(
        p - v, p - w, p + v, p + w,
        g.inTown
          ? [0xfd4327, 0xffc132, 0xfc8a1d][i % 3] : World.regions[World.index(g.pos)].accent, 0.15)
    }
  }
}
extension Mesh {
  mutating func weapon(_ g: Arena, _ grip: V3, _ color: Int) {
    let p = g.profile.weapon.style == .pair ? V3(-0.54, 0.84, 0.23) : grip
    let steel = 0xfff1c7
    let bronze = 0xd88933
    switch g.profile.weapon {
    case .anchor, .petals, .inferno, .chain, .zenith, .coral, .sunfall:
      artifact(g.profile.weapon, p, g.t)
    case .trident, .fan, .cleaver: treasureArm(g.profile.weapon, p, 0)
    case .brand, .fists, .reaver: forgedArm(g, sin(g.step) * min(1, length(g.playerVelocity) / 5))
    case .staff:
      rod(p - up * 0.83, p + up * 1.46, 0.052, 0.081, 0x733c29)
      for d: Float in [-1, 1] {
        let tip = p + V3(d * 0.29, 1.68, 0)
        rod(p + up * 1.3, tip, 0.095, 0.054, bronze)
        rod(tip, tip + up * 0.35, 0.066, 0, steel)
      }
      gem(p + up * 1.79, V3(0.17, 0.24, 0.17), color, 1.31)
    case .bow, .crossbow, .hourglass, .falcon: break
    case .axe, .scythe:
      let end = p + V3(-0.42, 1.02, 0)
      rod(p - (end - p) * 0.61, end, 0.066, 0.082, bronze)
      gem(end, V3(0.16, 0.22, 0.16), color, 1.02)
      if g.profile.weapon == .axe {
        for d: Float in [-1, 1] {
          let b = end + V3(d * 0.49, 0.16 * d - 0.12, 0)
          let a = b + V3(-0.154, 0.33, 0)
          let c = b + V3(0.12, -0.34, 0)
          let m = b + V3(d * 0.21, 0, 0)
          quad(end, a, m, c, 0x505674)
          tri(a, m, b, steel, 0.32)
          tri(b, m, c, steel, 0.32)
          rod(a, m, 0.047, 0.037, color, 5, 0.86)
          rod(c, m, 0.047, 0.037, color, 5, 0.86)
        }
      } else {
        var last = end
        for j in 1...9 {
          let a = Float(j) * 0.17
          let k = end + V3(-sin(a) * 1.09, -1 + cos(a), 0)
          rod(last, k, 0.172 - 0.016 * Float(j), 0.154 - 0.016 * Float(j), 0x9e61ef, 6, 0.7)
          rod(last - up * 0.069, k - up * 0.069, 0.038, 0.027, 0xf688ff, 4, 1.24)
          last = k
        }
      }
    case .spear:
      let direction = normalize(V3(-0.44, 1, 0))
      let tip = p + direction * 1.26
      rod(p - direction * 0.88, tip, 0.06, 0.051, steel, 6)
      rod(tip, tip + direction * 0.82, 0.205, 0, 0x88eeff, 5, 0.92)
      for d: Float in [-1, 1] {
        rod(tip - direction * 0.24, tip + V3(d * 0.23, 0.21, 0), 0.1, 0, color, 4, 0.81)
      }
    case .sword:
      let v = normalize(V3(-0.56, 0.95, 0))
      rod(p - v * 0.39, p + v * 0.29, 0.067, 0.077, 0x302331)
      rod(p + v * 0.24, p + v * 0.36, 0.23, 0.23, bronze)
      if detailed {
        for j in 0..<8 {
          let q = p + v * (Float(j) * 0.072 - 0.34)
          rod(q, q + v * 0.024, 0.079, 0.079, bronze, 10, 0.31)
        }
        rod(p + v * 0.305, p + v * 0.324, 0.239, 0.239, steel, 16, 0.32)
      }
      rod(p + v * 0.36, p + v * 1.64, 0.13, 0.065, steel, 4)
      rod(p + v * 1.61, p + v * 1.94, 0.084, 0, color, 4, 0.94)
      rod(
        p + v * 0.36 - V3(0, 0, 0.09), p + v * 1.66 - V3(0, 0, 0.055), 0.045, 0.02, color, 5, 0.75)
    case .hammer:
      let end = p + V3(-0.48, 0.74, 0)
      rod(p - (end - p) * 0.55, end, 0.082, 0.088, bronze)
      box(end, V3(0.83, 0.52, 0.5), 0x3b354c, 0, 0.44)
      for i: Float in [-1, 1] {
        box(end + V3(i * 0.36, i * 0.17, 0), V3(0.13, 0.61, 0.54), bronze, 0, 0.44)
      }
      gem(end - V3(0, 0, 0.26), V3(repeating: 0.17), color, 1)
    case .twin:
      for d: Float in [-1, 1] {
        let center = V3(d * 0.54, 0.84, 0.23)
        for i in 0..<12 {
          let v = Float(i) * tau / 12 + g.t * 2
          let a = V3(cos(v), sin(v), 0)
          let b = V3(cos(v + pi / 6), sin(v + pi / 6), 0)
          quad(
            center + a * 0.46, center + b * 0.42, center + b * 0.29, center + a * 0.29,
            i % 2 == 0 ? color : steel, 0.85)
        }
      }
    }
  }
  mutating func beast(_ e: Foe, _ t: Float, _ c: V3) {
    let wolf = e.kind == .wolf
    let n = wolf ? 2 : 4
    let b = e.kind.hue
    let face = V3(0, 0.91, 0.46)
    gem(V3(0, 0.81, -0.29), V3(0.69, 0.71, 0.87), b)
    gem(face, V3(0.56, 0.54, 0.64), 0x2a1f42)
    for d: Float in [-1, 1] {
      for i in 0..<n {
        let z = Float(i) / Float(n - 1) * 1.26 - 0.69
        let paw = V3((wolf ? 0.345 : 1.28) * d, 0.1, z + 0.14 * sin(e.pace + Float(i) * pi) * d)
        let hip = V3(d * 0.39, 0.68, z)
        let joint = (hip + paw) * 0.5 + up * (wolf ? 0.03 : 0.74)
        rod(hip, joint, 0.19, 0.129, b, 5)
        rod(joint, paw, 0.134, 0.06, 0x322541)
      }
      if wolf {
        rod(face + V3(0.27 * d, 0.28, -0.06), face + V3(0.47 * d, 0.87, -0.24), 0.213, 0, b, 5)
        gem(face + V3(0, -0.13, 0.52), V3(0.35, 0.19, 0.34), 0xe3d9b3)
      } else {
        gem(face + V3(d * 0.4, 0.16, 0.29), V3(repeating: 0.106), 0xff7c18, 1)
        rod(
          face + V3(d * 0.27, -0.17, 0.46), face + V3(d * 0.19, -0.68, 0.69), 0.13, 0, 0xffefda, 5)
      }
      box(face + V3(d * 0.21, 0.081, 0.508), V3(0.225, 0.096, 0.08), 0xff3639, 1.17, d * 0.32)
    }
  }
  mutating func details(_ g: Arena) {
    for i in 0..<12
    where g.atHome && !g.profile.treasures.contains(i)
      && length(World.chest(i) - g.pos) < 49
    {
      let p = xyz(World.chest(i))
      box(p + up * 0.55, V3(1.64, 1.13, 1), 0x934128)
      for d: Float in [-1, 1] {
        box(p + V3(d * 0.61, 0.55, 0), V3(0.123, 1.23, 1.1), 0xffbd3a, 0.53)
      }
      box(p + up * 0.69, V3(1.67, 0.15, 1.12), 0xffba46, 0.74)
      gem(p + up * (1.89 + 0.12 * sin(tau * g.t * 0.38)), V3(0.246, 0.36, 0.246), 0xffce2e, 1.09)
    }
    if let target = g.trackedPoint {
      let p = xyz(target)
      if length(target - g.pos) > 9 { post(p + up * 2.4, 24, 0.096, 0.075, 0xffb831, 6, 1.36) }
      ring(p + up * 0.13, 3.5, 0.13, 0xffb831, 1)
    }
    guard let spell = g.special else { return }
    let p = spell.p
    let c = xyz(spell.center)
    let t = g.t
    let color = p.shade
    switch p {
    case .blood, .dune, .prism, .gravity, .raven, .wyrm, .aurora, .magma, .chrono:
      for j in 0..<26 {
        let a = t * 2.3 + Float(j) * tau / 26
        let v = xyz(dir(a))
        let height = 1.2 + sin(a * 4 + t) * 0.82
        let b = c + v * (4.5 + sin(t * 4) * 1.5) + up * height
        if p == .raven || p == .wyrm {
          let side = xyz(dir(a + pi / 2))
          for d: Float in [-1, 1] {
            rod(b, b + side * d * 0.8 + up * sin(a * 8) * 0.52, 0.17, 0, color, 4, 1.1)
          }
        } else if p == .gravity {
          rod(b, c + up * 1.7, 0.073, 0, color, 4, 1.18)
        } else {
          rod(b, b + up * (1.51 + sin(t * 6 + a * 6)), 0.26, 0, color, 5, 0.98)
        }
      }
      if p == .gravity {
        gem(c + up * 1.7, V3(repeating: 1.68), 0x211336)
        ring(c + up * 1.65, 2, 0.16, color, 1.4)
      }
    case .fire, .wind:
      for j in 0..<4 {
        let baseAngle = Float(j) * pi / 2 + t * 6.6
        for i in 0..<36 {
          let k = Float(i) / 36
          let next = k + 1 / 36
          func flame(_ a: Float, _ u: Float) -> V3 {
            let radius = (0.63 + a * 2.56 + sin(a * 13 + t * 4) * 0.19)
            return c + xyz(dir(baseAngle + 5.47 * a + u)) * radius + up * (a * 6.2)
          }
          let hot = p == .fire
          let col = hot ? [0xfe360c, 0xff8317, 0xff5516, 0xffbe13][j] : 0x51efb8
          quad(flame(k, 0), flame(next, 0), flame(next, 0.46), flame(k, 0.46), col, 0.92)
          quad(
            flame(k, 0.47), flame(next, 0.47), flame(next, 0.58), flame(k, 0.58),
            hot ? 0xffc625 : 0x99ffff, 1.12)
          if i % 3 == 0 {
            let tip = flame(k, 0.42)
            tri(tip, flame(next, 0.16), tip + up * (0.61 + 0.19 * sin(Float(i) + t * 12)), col, 1)
          }
        }
      }
      for i in 0..<44 {
        let k = Float(i)
        let a = (t * 0.74 + k * 0.053).truncatingRemainder(dividingBy: 1)
        let v = xyz(dir(k * 3 + t * 4)) * ((1 + a) * 2) + up * a * 7
        gem(c + v, V3(0.056, 0.206, 0.056), color, 1.15, 4)
      }
    case .frost, .nature, .stone:
      for i in 0..<24 {
        let v = xyz(dir(Float(i) * tau / 24))
        let base = c + v * (p == .stone ? 2.2 : 4.3)
        let end = base + up * (1.74 + 0.9 * sin(t * 7 + Float(i))) + v * 0.48
        rod(base, end, 0.33, 0, color, 5, 0.71)
        if p == .nature { gem(end, V3(0.46, 0.27, 0.46), 0x56d454) }
      }
    case .sun, .void:
      gem(c + up * 3.6, V3(repeating: 1.11), p == .sun ? 0xffdf2b : 0x220e4a, p == .sun ? 1.4 : 0)
      for i in 0..<6 {
        ring(
          c + up * (2.6 + 0.38 * Float(i)), 1.43 + sin(t * 4 + Float(i)) * 0.43, 0.094, color, 1.24,
          30, 0.78, t * 4 + Float(i))
      }
    case .thunder, .aether:
      for i in 0..<6 {
        let a = xyz(dir(t * 2 + Float(i) * pi / 3))
        let tip = c + a * 4 + up * 4
        rod(c + a * 2 + up * 9, tip, 0.12, 0.075, color, 4, 1.3)
        rod(tip, c + a * 3, 0.076, 0.043, color, 4, 1.26)
      }
    case .tide:
      let side = cross(up, normalize(xyz(spell.velocity)))
      for i in -10...10 {
        let base = c + side * Float(i) * 0.51
        let crest = base + up * (2 + 0.4 * sin(t * 7 + Float(i)))
        rod(base, crest, 0.41, 0.35, color, 5, 0.56)
        gem(crest, V3(repeating: 0.46), 0x99ffff, 0.84)
      }
    }
  }
}
