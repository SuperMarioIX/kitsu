import Foundation
import simd

extension Mesh {
  // Subdivide in bounded passes. The two triangles sharing an edge make
  // the same subdivision decision, including across the banks of a stream.
  private func splitEdge(_ a: V3, _ b: V3, _ d: Domain) -> Float {
    let l = length_squared(b - a)
    if l < 1.64 { return 0 }
    let q = xz((a + b) * 0.5)
    if d.rivers.contains(where: { $0.nearby(q, 17) }) { return l }
    if length_squared(q - Domain.haven) < 130 * 130 && l > 4.8 { return l }
    if length_squared(q - Domain.volcano.position) < 122 * 122
      || length_squared(q - Domain.needle.position) < 94 * 94
    {
      return l
    }
    return 0
  }
  private func midpoint(_ u: Vertex, _ v: Vertex, _ d: Domain) -> Vertex {
    let p = (u.p + v.p) * 0.5
    let q = xz(p)
    let ex = V2(0.58, 0)
    let ez = V2(0, 0.58)
    var normal = V3.zero
    if detailed {
      normal = normalize(
        V3(
          d.elevation(q - ex) - d.elevation(q + ex), 1.16, d.elevation(q - ez) - d.elevation(q + ez)
        ))
    }
    func colour(_ v: Vertex) -> V4 {
      V4(Float(v.tint.x), Float(v.tint.y), Float(v.tint.z), Float(v.tint.w))
    }
    return Vertex(p: p, tint: Half4((colour(u) + colour(v)) * 0.5), surface: Half4(V4(normal, 4)))
  }
  private mutating func splitLand(
    _ a: Vertex, _ b: Vertex, _ c: Vertex, _ d: Domain, _ levels: Int = 4
  ) {
    let x = levels > 0 && splitEdge(a.p, b.p, d) > 0
    let y = levels > 0 && splitEdge(b.p, c.p, d) > 0
    let z = levels > 0 && splitEdge(c.p, a.p, d) > 0
    let n = levels - 1
    if x && y && z {
      let ab = midpoint(a, b, d)
      let bc = midpoint(b, c, d)
      let ca = midpoint(c, a, d)
      splitLand(a, ab, ca, d, n)
      splitLand(ab, b, bc, d, n)
      splitLand(ca, bc, c, d, n)
      splitLand(ab, bc, ca, d, n)
    } else if (x && y) || (y && z) || (z && x) {
      let (u, v, w) = x && y ? (a, b, c) : y && z ? (b, c, a) : (c, a, b)
      let uv = midpoint(u, v, d)
      let vw = midpoint(v, w, d)
      splitLand(u, uv, w, d, n)
      splitLand(uv, vw, w, d, n)
      splitLand(uv, v, vw, d, n)
    } else if x || y || z {
      let (u, v, w) = x ? (a, b, c) : y ? (b, c, a) : (c, a, b)
      let m = midpoint(u, v, d)
      splitLand(u, m, w, d, n)
      splitLand(m, v, w, d, n)
    } else {
      vertices.append(a)
      vertices.append(b)
      vertices.append(c)
    }
  }
  mutating func refineTerrain(_ d: Domain) {
    let old = vertices
    vertices = []
    vertices.reserveCapacity(old.count + 380000)
    for i in stride(from: 0, to: old.count, by: 3) {
      let a = old[i]
      let b = old[i + 1]
      let c = old[i + 2]
      if a.surface.w == 4 && length_squared(xz(a.p)) > 180 * 180 {
        splitLand(a, b, c, d)
      } else {
        vertices.append(a)
        vertices.append(b)
        vertices.append(c)
      }
    }
  }

  // Painted river vertices carry local coordinates along the channel and bank distance.
  private mutating func stream(_ river: River, _ d: Domain, _ rng: inout Random) {
    let count = Int(ceil((river.end - river.start) * 1.45))
    var last = [Vertex]()
    material = 13
    for j in 0...count {
      let t = river.start + (river.end - river.start) * Float(j) / Float(count)
      let level = river.level(t)
      let n = normalize(up - xyz(river.axis) * (river.level(t + 0.5) - river.level(t - 0.5)))
      var next = [Vertex]()
      for f: Float in [-1.12, -0.8, -0.45, 0, 0.45, 0.8, 1.12] {
        let q = river.point(t, river.width(t) * f)
        let h = level - d.elevation(q)
        let color = V4(f * 0.4 + 0.5, (t - river.start) / 384, abs(f) * 0.91, 0)
        next.append(vertex(xyz(q, h), Half4(color), n))
      }
      if j > 0 {
        for i in 1..<next.count {
          vertices.append(contentsOf: [
            last[i - 1], last[i], next[i], next[i], next[i - 1], last[i - 1],
          ])
        }
      }
      last = next
    }
    material = 0
    // Gravel, tall reeds, and clusters of flat stepping stones.
    for k in stride(from: 0, to: Int(river.end - river.start) - 5, by: 2) {
      let t = river.start + Float(k)
      let sign: Float = rng.next() < 0.5 ? -1 : 1
      let q = river.point(t, sign * (river.width(t) + rng.range(0.12, 3.5)))
      let p = xyz(q, -0.22)
      let size = rng.range(0.46, 1.45)
      for edge: Float in [-1, 1] {
        for j in 0...2 {
          let v = t + Float(j) * 0.68
          let rr = rng.range(0.18, 0.78)
          let k = river.point(v, edge * (river.width(v) + rng.range(-1.08, 0.36)))
          material = 12
          gem(xyz(k, -0.04), V3(1.32, 0.68, 0.91) * rr, j == 1 ? 0x658588 : 0x536376, 0, 5)
        }
      }
      material = 12
      gem(p, V3(1.21, 0.79, 0.93) * size, k % 6 == 0 ? 0x537670 : 0x535676, 0, 5)
      material = 2
      for _ in 0..<9 {
        let b = p + xyz(dir(rng.range(0, tau)) * rng.range(0.46, 1.22), 0.05)
        let v = xyz(dir(rng.range(0, tau)))
        let tip = b + up * rng.range(0.67, 1.8) + v * 0.29
        tri(b - v * 0.106, b + v * 0.106, tip, rng.next() < 0.5 ? 0x39835b : 0x86b044)
      }
    }
    material = 0
    let ford = min(river.end - 21, river.start + river.descent + 17)
    for i in -4...4 {
      let q = river.point(ford + 0.59 * cos(Float(i) * 2.48), Float(i) * river.width(ford) / 4.5)
      gem(xyz(q, 0.04), V3(1.09, 0.36, 0.91), i % 2 == 0 ? 0x819087 : 0x596079, 0, 5)
    }
    for i in -3...3 {
      let q = river.point(river.start - 1.7, Float(i) * 1.7)
      gem(xyz(q, -0.7), V3(2.41, 2.1 + Float(abs(i)) * 0.47, 2.48), 0x424762, 0, 5)
    }
  }

  // Staggered paving slabs follow a continuous grade. Short panels keep the
  // edges tight to the slope even at a hairpin.
  private mutating func causeway(_ line: [V2], _ width: Float, _ shade: Int) {
    var distance: Float = 0
    var lamp: Float = 4
    var previous = V2.zero
    for i in 1..<line.count {
      let a = line[i - 1]
      let b = line[i]
      let ahead = unit(b - a)
      let side = V2(-ahead.y, ahead.x)
      if i == 1 { previous = side }
      let next = unit(line[min(line.count - 1, i + 1)] - a)
      let edge = V2(-next.y, next.x)
      let u = xyz(a, 0.18)
      let v = xyz(b, 0.18)
      material = 9
      for j in -2..<2 {
        let x = Float(j) * width / 2
        let z = Float(j + 1) * width / 2
        let p = u + xyz(previous) * x
        let q = u + xyz(previous) * z
        let r = v + xyz(edge) * z
        let s = v + xyz(edge) * x
        quad(p, q, r, s, (j + i) % 3 == 0 ? 0xb19278 : 0x977969)
        if i % 2 == 0 { quad(p, q, q + (r - q) * 0.064, p + (s - p) * 0.064, 0x613e40) }
      }
      material = 0
      for sign: Float in [-1, 1] {
        let x = u + xyz(previous) * width * sign
        let y = v + xyz(edge) * width * sign
        quad(x - up * 0.29, y - up * 0.29, y + up * 0.13, x + up * 0.13, 0x57353e)
        let w = xyz(previous) * 0.11
        quad(x - w + up * 0.14, x + w + up * 0.14, y + w + up * 0.14, y - w + up * 0.14, 0xd58a45)
        if distance >= lamp {
          post(x - up * 0.21, 1.78, 0.18, 0.14, 0x612739, 5)
          post(x + up * 1.46, 0.16, 0.25, 0.25, 0xe59941, 5)
          gem(x + up * 1.91, V3(0.29, 0.48, 0.29), shade, 1.34, 6)
          post(x + up * 2.3, 0.38, 0.46, 0.055, 0x303554, 6)
        }
      }
      if distance >= lamp { lamp += 11 }
      distance += length(a - b)
      previous = edge
    }
  }
  mutating func waterways(_ d: Domain) {
    pose()
    var rng = Random(UInt64(19784 + d.i))
    for river in d.rivers { stream(river, d, &rng) }
    for (i, trail) in Domain.ascents.enumerated() {
      let line = (0...254).map { trail.point(Float($0) / 254) }
      causeway(line, 2.58, i == 0 ? 0x65feff : 0xff8531)
    }
    let road = (0...140).map { Domain.haven + V2(22 + Float($0), 0) }
    causeway(road, 2.78, 0xffbe49)
    if d == .kitsu {
      causeway((0...62).map { Domain.haven - V2(18 + Float($0) * 0.5, 0) }, 2.87, 0x5bffe4)
      jadeEntrance(d)
    }
    pose()
  }
}
