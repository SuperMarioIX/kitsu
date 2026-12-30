import Foundation
import simd

extension Mesh {
  mutating func forgedArm(_ g: Arena, _ stride: Float) {
    let w = g.profile.weapon
    let c = w.hue
    let dark = 0x1b243f
    let gold = 0xffad37
    let white = 0xeaffff
    if w == .fists {
      for d: Float in [-1, 1] {
        let palm = g.handPos(d, stride)
        let hot = (g.swing == 1) == (d < 0) ? g.thrust : 0
        for k in 0...2 {
          let p = palm + V3(0, -0.08, -0.31 + Float(k) * 0.16)
          let r: Float = 0.58 - Float(k) * 0.05
          box(p, V3(r, r, 0.17), dark, 0, d * 0.2)
          box(p, V3(r + 0.02, r + 0.02, 0.039), k == 0 ? gold : c, 0.68, d * 0.2)
        }
        gem(palm + up * 0.21, V3(0.17, 0.16, 0.24), c, 1)
        for n in -1...1 {
          let p = palm + V3(0.151 * Float(n), 0.02, 0.25)
          box(p, V3(0.15, 0.41, 0.28), gold)
          rod(p + up * 0.13, p + up * 0.18 + V3(0, 0, 0.26 + hot * 0.47), 0.085, 0, c, 5, 1.03)
          if hot > 0.2 { rod(p, p - V3(0, 0, 1.1 * hot), 0.063, 0, c, 5, 1.1) }
        }
      }
      return
    }
    let grip = g.handPos(-1, stride)
    let axis = g.swingAxis(g.strikeProgress)
    let across = normalize(cross(axis, V3(0, 0.29, -1)))
    let depth = cross(across, axis)
    let end = grip + axis * (w == .brand ? 2.65 : 1.69)
    rod(grip - axis * 0.52, end, 0.086, 0.064, dark)
    for k in 0...4 {
      let u = grip + axis * (Float(k) * 0.15 - 0.44)
      rod(u, u + axis * 0.036, 0.096, 0.095, gold, 6)
    }
    gem(grip - axis * 0.55, V3(repeating: 0.14), c, 0.91)
    if w == .brand {
      let root = grip + axis * 0.33
      for d: Float in [-1, 1] {
        let left = root + across * (d * 0.33)
        let b = root + axis * 1.58 + across * (d * 0.42)
        let ridge = root + depth * d * 0.108
        let tip = ridge + axis * 1.59
        for k: Float in [-1, 1] {
          let a = root + across * k * 0.27
          let edge = a + axis * 1.56
          quad(a, ridge, tip, edge, 0x145466)
          tri(edge, tip, end, c, 0.86)
        }
        quad(left, left - across * d * 0.09, b - across * d * 0.15, b, c, 0.93)
        rod(left, b, 0.043, 0.05, white, 5, 0.61)
        rod(b, end, 0.055, 0.004, white, 5, 0.96)
        let guardTip = root + across * d * 0.61 + axis * 0.24
        rod(root, guardTip, 0.177, 0.074, gold, 5)
        rod(guardTip, guardTip + axis * 0.34, 0.114, 0, c, 5, 0.81)
        for n in 1...3 {
          gem(ridge + axis * Float(n) * 0.35, V3(repeating: 0.095), c, 1.23, 4)
        }
      }
    } else {
      for k in 0..<5 {
        let p = end - axis * (Float(k) * 0.22)
        rod(p, p - axis * 0.09, 0.111, 0.115, gold, 6)
      }
      for d: Float in [-1, 1] {
        let u = across * d
        let upper = end + u * 0.58 + axis * 0.87
        let lower = end + u * 0.47 - axis * 0.85
        let top = end + u * 0.95 + axis * 0.38
        let bottom = end + u * 0.97 - axis * 0.35
        for face: Float in [-1, 1] {
          let spine = end + depth * face * 0.168
          let crest = spine + u * 0.67
          quad(spine + axis * 0.27, upper, crest, spine - axis * 0.26, 0x264575)
          tri(crest, lower, spine - axis * 0.26, 0x314880)
          tri(upper, top, crest, c, 0.6)
          tri(lower, crest, bottom, c, 0.8)
          tri(top, crest, bottom, white, 0.74)
          rod(spine, crest, 0.075, 0.024, gold)
        }
      }
      rod(end, end + axis * 0.85, 0.21, 0, gold, 5)
      gem(end, V3(repeating: 0.31), c, 0.99)
    }
  }
  mutating func poseRange(_ start: Int, _ pivot: V3, _ rotation: simd_quatf) {
    for j in start..<vertices.count {
      vertices[j].p = pivot + rotation.act(vertices[j].p - pivot)
      vertices[j].rotateNormal(rotation)
    }
  }

  // A swept, tapered tail. Keep the tangent continuous as it trails a stride.
  mutating func foxTail(_ t: Float, _ run: Float, _ tuck: Float, _ crouch: Float) {
    func center(_ s: Float) -> V3 {
      let wag = sin(t * 3.8 - s * 1.65) * 0.24
      let x = s * (0.48 + wag + 0.17 * crouch)
      let y = 0.5 + s * (0.3 + 0.28 * run - 0.17 * tuck) - 0.18 * sin(pi * s)
      return V3(x, y + 0.075 * s * cos(t * 4 - s * 4), -0.16 - s * (0.92 + 0.14 * run))
    }
    let count = detailed ? 16 : 7
    let rings = detailed ? 14 : 6
    var prev = [Vertex]()
    for j in 0...rings {
      let u = Float(j) / Float(rings)
      let p = center(u)
      let tangent = normalize(center(u + 0.02) - center(u - 0.02))
      let a = normalize(cross(tangent, up))
      let b = cross(a, tangent)
      let radius = 0.01 + (1 - u) * 0.09 + 0.216 * pow(max(0, sin(pi * u)), 0.78)
      var next = [Vertex]()
      for i in 0..<count {
        let theta = tau * Float(i) / Float(count)
        let n = a * cos(theta) + b * sin(theta)
        let shade = u > 0.62 + 0.062 * sin(theta * 5) ? 0xfff1ce : (u < 0.24 ? 0xa9291c : 0xed6225)
        let normal = normalize(n - tangent * (0.56 * cos(pi * u) - 0.12))
        next.append(vertex(p + n * radius, Half4(color(shade, 0)), normal))
      }
      if j > 0 {
        for i in 0..<count {
          let k = (i + 1) % count
          vertices.append(contentsOf: [prev[i], next[i], prev[k], prev[k], next[i], next[k]])
        }
      }
      prev = next
    }
  }

  mutating func movementArt(_ g: Arena) {
    let m = g.motion
    let tint = g.isDragon ? 0xff691f : g.power?.shade ?? 0x59ebea
    let size = 1 + 1.4 * g.dragon.size
    let p = xyz(g.pos, g.bodyLift)
    if m.landing > 0 {
      let u = 1 - m.landing / 0.24
      ring(p + up * 0.062, (0.47 + 1.1 * u) * size, (1 - u) * 0.084, tint, 1.09, 40)
      for j in 0..<11 {
        let d = xyz(dir(Float(j) * 2.4))
        let start = p + d * (0.44 + u * size) + up * (0.053 + m.compression * 0.23)
        rod(start, start + d * 0.34, 0.041 * (1 - u), 0, 0xffe0a5, 4, 0.84)
      }
    }
    let speed = max(g.burstPose, m.crouch)
    if speed > 0 {
      let heading = xyz(m.slide > 0 ? m.heading : g.dashVector)
      let side = cross(heading, up)
      let h: Float = m.slide > 0 ? 0.1 : 0.75 * size
      for j in 0..<8 {
        let f = Float(j)
        let s: Float = j % 2 == 0 ? 1 : -1
        let r = side * (s * size * (0.28 + f * 0.039))
        let y = h + (m.slide > 0 ? 0 : 0.51 * sin(f * 2.16))
        var last = p + r + up * y
        for k in 1...7 {
          let u = Float(k) / 7
          let length: Float = (m.slide > 0 ? 2.4 : 4.7) + 0.58 * cos(f * 3.5)
          let curl = sin(pi * u) * size
          let q =
            p + r * (1 + 0.47 * curl) + up * (y + curl * 0.18) - heading * (length * speed * u)
          let radius: Float = (m.slide > 0 ? 0.023 : 0.048) * speed
          rod(last, q, radius * (1.14 - u), radius * (1 - u), j % 3 == 0 ? 0xfff5c4 : tint, 4, 1.24)
          last = q
        }
      }
      if m.slide > 0 {
        for i in 0..<14 {
          let f = Float(i)
          let u = (g.t * 3.8 + f * 0.612).truncatingRemainder(dividingBy: 1)
          let v = side * (sin(f * 4.1) * size * (0.31 + 0.45 * u))
          let q = p + v - heading * (u * 2.65) + up * (0.08 + sin(pi * u) * 0.31)
          rod(q, q - heading * 0.25, 0.032 * speed, 0, 0xffbb4d, 3, 1.35)
        }
      }
    }
  }
}
