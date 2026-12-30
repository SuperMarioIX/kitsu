import Foundation
import simd

extension Mesh {
  mutating func swimPose(_ g: Arena) {
    let w = g.voyage
    let a = w.stroke
    let d = w.dip
    let size = g.dragon.size
    let side = xyz(dir(g.facing + pi / 2))
    let f = xyz(dir(g.facing))
    let p = xyz(g.pos)
    let pitch: Float = g.alpha ? 0 : -0.67 * d
    let pivot = p + up * (1 + size * 1.7)
    poseRange(0, pivot, simd_quatf(angle: pitch, axis: side))
    let sink = (0.93 + size * 1.25 - 0.074 * sin(a * 2)) * d
    for j in vertices.indices { vertices[j].p.y -= sink }
    pose()
    for i in 0..<3 {
      let t = (a * 0.24 + Float(i) / 3).truncatingRemainder(dividingBy: 1)
      let center = p - f * (t * min(3, length(g.playerVelocity) * 0.36))
      ring(
        center, 0.49 + size * 1.48 + t * 1.49, 0.087 * (1 - t) * d, 0x92fff3, 0.75, 46, 0.85,
        g.facing - 0.3)
    }
    for i in 0..<12 {
      let t = (g.t * 1.7 + Float(i) * 0.69).truncatingRemainder(dividingBy: 1)
      let s: Float = i % 2 == 0 ? 1 : -1
      let q = p + side * s * (0.48 + size + t * 1.26) - f * (t * 2.49)
      let l = up * (0.043 + 0.28 * sin(t * pi))
      gem(q + l, V3(repeating: d * 0.068 * (1 - t)), 0xdbfffc, 0.86, 4)
    }
  }
  mutating func trailArt(_ g: Arena) {
    let d = g.land
    let t = g.t
    let guides = d.guides
    for i in 0..<4 {
      let p = guides[i]
      let c = Domain.trailColors[i]
      if length_squared(g.pos - p) < 75 * 75 {
        pose(xyz(p), yaw(g.pos - p))
        let bob = 0.045 * sin(3 * t + Float(i))
        let head = up * (1.74 + bob)
        post(up * 0.12, 1.32, 0.61, 0.38, [0x8c3132, 0x214b73, 0x206251, 0x562a61][i], 9)
        post(up * 0.73, 0.17, 0.54, 0.52, c, 9, 0.57)
        gem(head, V3(0.68, 0.63, 0.64), 0x212332)
        for s: Float in [-1, 1] {
          gem(head + V3(0.205 * s, 0, 0.56), V3(0.066, 0.14, 0.046), c, 1.35)
          let hand = head + V3(s * 0.61, -0.64 + 0.08 * sin(3.6 * t + s), 0.18)
          rod(head + V3(s * 0.26, -0.4, 0), hand, 0.24, 0.145, 0x442540, 7)
          gem(hand, V3(repeating: 0.167), c)
        }
        post(head + up * 0.32, 0.49, 0.87, 0.071, c, 11)
        ring(head + up * 0.33, 0.94, 0.135, 0xffb840, 0.57)
        if i == 3 || i == 0 {
          post(V3(-0.72, 0, 0.18), 2.8, 0.07, 0.05, 0x692c2e)
          gem(V3(-0.72, 2.65, 0.18), V3(0.2, 0.38, 0.2), c, 1.32)
        }
        if g.nextJob(i) != nil {
          let q = head + up * (1.4 + 0.14 * sin(3 * t))
          post(q, 0.44, 0.084, 0.13, 0xffde61, 6, 1.38)
          gem(q - up * 0.18, V3(repeating: 0.1), 0xffde61, 1.4)
        }
        pose()
      }
      if let (n, job, v) = g.activeMarker(i), length(g.pos - v) < 134 {
        let at = xyz(v)
        ring(at + up * 0.2, 3.66, 0.136, c, 1.13)
        switch job.action {
        case .swim:
          let base = at + up * (0.12 + 0.105 * sin(t * 2))
          post(base, 0.69, 0.73, 0.4, 0xff5334, 12)
          post(base + up * 0.43, 0.21, 0.66, 0.61, 0xfffbdf, 10, 0.82)
          post(base + up * 0.72, 1.74, 0.053, 0.044, 0x40364a)
          gem(base + up * 2.48, V3(0.23, 0.39, 0.23), 0xffcc42, 1.34)
        case .hunt: break
        case .race, .dash, .jump, .slide:
          let k = g.jobCount(n)
          let delta = v - (k == 0 ? p : job.points[k - 1])
          let side = xyz(dir(yaw(delta) + pi / 2))
          let height: Float = job.action == .slide ? 1.32 : job.action == .jump ? 3.85 : 4.52
          for sign: Float in [-1, 1] {
            post(at + side * (sign * 3.6), height, 0.23, 0.14, 0xa2362e)
          }
          let top = at + up * height
          rod(top - side * 4, top + side * 4, 0.14, 0.14, c, 6, 1.17)
          if job.action == .jump {
            let middle = at + up * 2.4
            for k in 0..<24 {
              func pt(_ j: Int) -> V3 {
                let theta = Float(j) * pi / 12
                return middle + side * (1.33 * cos(theta)) + up * (1.33 * sin(theta))
              }
              rod(pt(k), pt(k + 1), 0.098, 0.098, c, 5, 1.17)
            }
          }
        case .use:
          if n == 0 {
            lantern(at, 1.67)
          } else if n == 6 {
            for k in 0..<7 {
              let u = xyz(dir(Float(k) * tau / 7))
              gem(at + up + u * 0.5, V3(0.35, 0.61, 0.38), 0xffac43, 1.14)
            }
            post(at, 1.48, 0.11, 0.11, 0x398a43)
          } else {
            post(at, 1.15, 0.78, 0.43, 0x48354c)
            post(at + up * 1.11, 0.14, 0.72, 0.72, 0xffce53)
            gem(at + up * (2 + 0.14 * sin(t * 3)), V3(0.42, 0.65, 0.42), c, 1.4)
          }
        }
        if job.action != .hunt {
          let mid = at + up * (6 + sin(t * 3) * 0.28)
          rod(mid, mid - up * 1.35, 0.65, 0, 0xffe592, 5, 1.24)
        }
      }
    }
    for (i, p) in Domain.shrines.enumerated() where length(g.pos - p) < 177 {
      let c = Domain.trailColors[i + 1]
      let q = xyz(p)
      if !g.openVault(i) {
        ring(q + up * 0.29, 23, 0.39, c, 1.27, 84)
        for j in 0..<32 {
          let a = Float(j) * pi / 16
          let rad = xyz(dir(a))
          let foot = q + rad * 22
          let tip = q + up * 23
          var last = foot
          for k in 1...6 {
            let f = Float(k) * pi / 12
            let next = q + up * (sin(f) * 23) + rad * (22 * cos(f))
            rod(last, next, 0.088, 0.087, c, 4, 0.92 + 0.27 * sin(a * 4 + t * 2))
            last = next
          }
          if j % 4 == 0 { gem(foot + up * (2 + 0.32 * sin(a + t)), V3(0.48, 1.16, 0.48), c, 1.48) }
          if j == 0 { gem(tip, V3(repeating: 1.28), c, 1.31) }
        }
      } else if !g.emptied(i) {
        box(q + up * 1.12, V3(2.36, 1.02, 1.47), 0x8a3825)
        box(q + up * 1.71, V3(2.44, 0.3, 1.5), 0xffb73a, 0.7)
        for s: Float in [-1, 1] { box(q + V3(s * 0.73, 1.21, 0), V3(0.22, 1.28, 1.57), c, 0.78) }
        gem(q + up * (3 + 0.27 * cos(t * 3)), V3(0.64, 1.12, 0.64), c, 1.45)
      }
    }
  }
}
