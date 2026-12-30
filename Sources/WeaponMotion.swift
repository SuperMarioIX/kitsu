import Foundation
import simd

extension Mesh {
  mutating func sweepWeapon(_ g: Arena, _ start: Int, _ grip: V3) {
    let w = g.profile.weapon
    guard w.melee && !w.crafted else { return }
    let f = g.strikeProgress
    let pair = w.style == .pair
    let base: V3
    switch w {
    case .chain: base = V3(-1, 0.49, 0)
    case .sunfall, .zenith, .inferno: base = V3(-0.33, 0.92, 0.24)
    case .sword, .hammer: base = V3(-0.56, 0.93, 0)
    case .staff: base = up
    default: base = V3(-0.42, 1, 0)
    }
    func world(_ a: V3) -> V3 { right * a.x + up * a.y + forward * a.z }
    // Both mirrored meshes emit the same number of vertices, even when the blades cross.
    let half = start + (vertices.count - start) / 2
    for d in (pair ? [Float(-1), 1] : [Float(-1)]) {
      let hand = g.gripAt(f, d)
      let origin = point(pair ? V3(d * 0.54, 0.84, 0.23) : grip)
      let target = point(hand)
      let old = pair ? V3(0.43 * d, 0.62, 0.65) : base
      let angle = simd_quatf(from: normalize(world(old)), to: world(g.swingAxis(f, d)))
      let section =
        !pair ? (start..<vertices.count) : (d < 0 ? start..<half : half..<vertices.count)
      for j in section {
        vertices[j].p = target + angle.act(vertices[j].p - origin)
        vertices[j].rotateNormal(angle)
      }
    }
  }

  mutating func edgeTrail(_ g: Arena, _ d: Float) {
    let w = g.profile.weapon
    let f = g.strikeProgress
    guard f > 0.24 && f < 0.86, w.style != .jab else { return }
    let reach = w.range - (w.style == .thrust ? 1.08 : 0.88)
    let glow: Float = 1 - easeStroke((f - 0.61) / 0.25)
    if w.style == .thrust {
      let tip = g.gripAt(f, d) + g.swingAxis(f, d) * reach
      for side: Float in [-1, 1] {
        let root = tip + V3(0.13 * side, 0, -1.45)
        rod(root, tip, 0.016, 0.08 * glow, w.hue, 5, 1.4)
      }
      return
    }
    func sample(_ t: Float, _ inset: Float) -> V3 {
      g.gripAt(t, d) + g.swingAxis(t, d) * (reach - inset)
    }
    let front = min(f, 0.68)
    for i in 0..<12 {
      let k = Float(i) / 12
      let t = front - k * 0.22
      if t < 0.247 { break }
      let width = (1 - k) * 0.38 * glow
      let a = sample(t, 0)
      let b = sample(t - 0.019, 0)
      quad(a, b, sample(t - 0.019, width * 0.86), sample(t, width), w.hue, 1.12)
      rod(a, b, width * 0.074, width * 0.062, 0xfffddd, 4, 1.45)
    }
  }

  mutating func archery(_ g: Arena) {
    let w = g.profile.weapon
    let grip = g.handPos(-1, 0)
    let crossbow = w == .crossbow
    let string = g.handPos(1, 0)
    let c = w.hue
    if crossbow {
      rod(grip - V3(0, 0.09, 0.76), grip + V3(0, 0, 0.38), 0.11, 0.071, 0x603442)
      rod(grip, grip - up * 0.32, 0.08, 0.071, 0xffaf42)
    }
    for sign: Float in [-1, 1] {
      let span = crossbow ? V3(sign * 0.82, 0, 0) : V3(-0.46 * sign, sign * 1.05, 0)
      let middle = grip + span * 0.56 + V3(0, 0, 0.23)
      let end = grip + span - V3(0, 0, 0.08 + 0.15 * g.drawLength)
      rod(grip, middle, 0.063, 0.096, 0xfec455)
      rod(middle, end, 0.107, 0.027, c, 6, 0.96)
      rod(end, string, 0.012, 0.012, 0xfaffff, 4, 0.84)
      if w == .falcon || w == .hourglass {
        for k in 0..<4 {
          let start = middle + (end - middle) * (Float(k) * 0.16)
          rod(start, start + span * 0.32 + V3(0, 0, 0.23), 0.074, 0, c, 5, 1.1)
        }
      }
    }
    if g.drawLength > 0.2 {
      let head = string + V3(0, 0.04, 1.26)
      rod(string, head, 0.029, 0.024, 0xfff3c7)
      rod(head, head + V3(0, 0, 0.25), 0.097, 0, c, 4, 1.2)
    }
  }
}
