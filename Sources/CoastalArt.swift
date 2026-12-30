import Foundation
import simd

extension Mesh {
  // The ocean begins under the last strip of beach. Its green vertex channel
  // carries the distance gradient for whitewater, turquoise shallows and deep sea.
  mutating func ocean(_ d: Domain) {
    material = 11
    let coast = Domain.shorelines[d.i]
    let widths: [Float] = [-2, 0, 3, 11, 34, 102, 5200]
    let shades = [0x19ffbf, 0x19ffbf, 0x15d8cd, 0x0a9acb, 0x18589b, 0x160099, 0x160099]
    var prev = [Vertex]()
    for j in widths.indices {
      let col = Half4(color(shades[j], -1))
      let next = coast.map { p in vertex(xyz(p + unit(p) * widths[j], -0.105), col, up) }
      if j > 0 {
        for i in next.indices {
          let k = (i + 1) % next.count
          vertices.append(contentsOf: [prev[i], prev[k], next[k], next[k], next[i], prev[i]])
        }
      }
      prev = next
    }
    material = 0
  }

  // Curved tiled eaves built in strips from the ridge to the four upturned corners.
  mutating func eaves(_ at: V3, _ radius: Float, _ shade: Int) {
    for i in 0..<4 {
      let front = xyz(dir(Float(i) * pi / 2))
      let side = cross(front, up)
      func edge(_ x: Float, _ t: Float) -> V3 {
        let r = radius * (0.34 + 0.66 * t)
        let h = radius * (0.43 * (1 - t) * (1 - t) + 0.14 * x * x * t * t)
        return at + up * h + front * r + side * (x * r)
      }
      for k in 0..<12 {
        let u = Float(k) / 6 - 1
        let v = u + 1 / 6
        for j in 0..<4 {
          let s = Float(j) * 0.25
          let t = s + 0.25
          let a = edge(u, s)
          let b = edge(v, s)
          let c = edge(v, t)
          let e = edge(u, t)
          quad(a, b, c, e, k % 3 == 0 ? 0x243857 : shade)
          if k % 3 == 0 { rod(a, e, 0.064, 0.071, k == 0 ? 0xf5ae48 : 0x486378, 4, 0.14) }
        }
        let a = edge(u, 1)
        let b = edge(v, 1)
        quad(a, b, b - up * 0.24, a - up * 0.24, 0x8e343b)
        rod(a, b, 0.064, 0.064, 0xffb547, 4, 0.45)
      }
      let tip = edge(1, 1)
      rod(tip, tip + up * 0.39 + front * 0.23, 0.17, 0, 0xffbb5a, 5, 0.4)
      rod(tip, tip - up * 0.55, 0.022, 0.022, 0x542a44, 4)
      gem(tip - up * 0.71, V3(0.18, 0.3, 0.18), 0xff6643, 1.15, 6)
    }
    box(at + up * radius * 0.415, V3(radius * 0.71, 0.21, radius * 0.71), shade)
  }

  mutating func inn(_ p: V2, _ heading: Float, _ stories: Int, _ roof: Int) {
    pose(xyz(p), heading)
    if detailed { material = 8 }
    post(-up * 0.45, 0.94, 5.5, 5.45, 0x4a465e, 4)
    for j in 0..<stories {
      let base = up * (0.44 + Float(j) * 3.7)
      let r: Float = 3.1 - Float(j) * 0.42
      box(base + up * 1.74, V3(r * 2, 3.48, r * 2), 0xb74934)
      for i in 0..<4 {
        let f = xyz(dir(Float(i) * pi / 2))
        let side = cross(f, up)
        let c = base + f * (r + 0.06)
        for k in -2...2 {
          let q = c + side * (Float(k) * r * 0.41)
          let door = i == 2 && k == 0 && j == 0
          let y: Float = door ? 0 : 0.85
          let a = q + up * y
          let b = side * r * 0.17
          quad(
            a - b, a + b, q + b + up * 2.66, q - b + up * 2.66, door ? 0x341e31 : 0xffc169,
            door ? 0 : 0.95)
          rod(q + f * 0.04, q + up * 2.91 + f * 0.04, 0.046, 0.046, 0x53253b, 4)
        }
        for h: Float in [0.6, 1.78, 2.72, 3.17] {
          let v = c + up * h + f * 0.09
          rod(v - side * r, v + side * r, 0.077, 0.077, 0x613047, 5)
        }
        let corner = c + side * r
        post(corner, 3.38, 0.22, 0.17, 0x93232b)
        post(corner + up * 2.74, 0.31, 0.33, 0.3, 0xffac48)
      }
      eaves(base + up * 3.33, r + 1.41, roof)
    }
    let top = up * (2.13 + 3.7 * Float(stories))
    post(top, 1.28, 0.19, 0.03, 0xe5943e, 7)
    gem(top + up * 1.25, V3(0.15, 0.24, 0.15), 0xffcc6d, 1.15)
    material = 0
    pose()
  }

  mutating func beyond(_ d: Domain) {
    var rng = Random(UInt64(8871 + d.i))
    pose()
    let town = Domain.haven
    let routes = d.trails
    let camps = d.patrols
    var roads = [V2]()
    for route in routes {
      for j in 1..<route.count {
        let a = route[j - 1]
        let delta = route[j] - a
        let count = Int(length(delta) / 2.6) + 1
        let offset = xyz(dir(yaw(delta) + pi / 2)) * 1.62
        for k in 0..<count {
          let start = a + delta * (Float(k) / Float(count))
          roads.append(start)
          let p = xyz(start, 0.095)
          let q = p + xyz(delta) / Float(count)
          quad(p - offset, p + offset, q + offset, q - offset, 0xbb8053)
          if k % 10 == 3 {
            let side = offset * (k % 20 == 3 ? 1.46 : -1.46)
            post(p + side, 1.9, 0.125, 0.09, 0x563449, 5)
            gem(p + side + up * 1.98, V3(0.22, 0.34, 0.22), d.color, 1.21, 5)
          }
        }
      }
    }
    // Small groves leave the routes, battle rings and settlement clear.
    for j in 0..<470 {
      let direction = dir(rng.range(0, tau))
      let radius = rng.range(231, d.rim(direction) - 20)
      let p = direction * radius
      if length(p - town) < 75 || length(p - d.harbor) < 55 || length(p - d.guides[2]) < 38 {
        continue
      }
      if (camps + Domain.shrines).contains(where: { length_squared($0 - p) < 1050 }) { continue }
      if d.outposts.contains(where: { length(p - $0.center) < $0.kind.radius + 14 }) { continue }
      if roads.contains(where: { length_squared($0 - p) < 165 }) { continue }
      let clear = d.rivers.contains { $0.nearby(p, 25) } || d.rocky(p)
      for k in 0..<4 {
        let q = xyz(p + dir(Float(k) * 2.4) * rng.range(1, 10), -0.28)
        let size = rng.range(0.8, 2.4)
        if clear { continue }
        let leaf = [
          [0x256464, 0xb7353a, 0xeb9934], [0x105268, 0x1b827c, 0xaa5581],
          [0x55254c, 0xeb6c32, 0x8f3b36],
        ][d.i][j % 3]
        post(q, 3 * size, 0.34 * size, 0.16 * size, 0x483141, 4)
        material = 1
        if j % 3 == 0 {
          post(q + up * size, 4.8 * size, 2.1 * size, 0.1, leaf, 5)
          post(q + up * size * 2.7, 4 * size, 1.65 * size, 0, 0x35766c, 5)
        } else {
          gem(q + up * size * 3.65, V3(2.23, 1.76, 2.1) * size, leaf, 0, 5)
          gem(q + up * size * 4.29, V3(1.67, 1.54, 1.92) * size, leaf, 0.16, 5)
        }
        material = 0
      }
    }
    for j in 0..<26 {
      let v = dir(Float(j) * tau / 26)
      if v.x > 0 && abs(v.y) < 0.43 { continue }
      let h = rng.range(20, 45)
      if d.rivers[2].nearby(town + v * 104, 37) { continue }
      distantPeak(d, xyz(town + v * 104, -9), h, seed: j)
    }
    for (i, p) in Domain.cottages.enumerated() {
      inn(town + p, yaw(-p), i == 5 ? 3 : 1 + i % 2, d == .solar ? 0x592742 : 0x234558)
    }
    for k in 0..<3 { gate(xyz(town + V2(26 + Float(k) * 24, 0)), pi / 2, 1.37) }
    pose()
    settlementDetails(d)
    let plaza = xyz(town, 0.14)
    post(plaza - up * 0.19, 0.21, 8.2, 8.15, 0xc19a78, 32)
    ring(plaza + up * 0.04, 7.57, 0.19, 0xfac678, 0.41, 64)
    for i in 0..<12 {
      let v = xyz(dir(Float(i) * tau / 12))
      let side = cross(v, up)
      let center = plaza + up * 0.048
      quad(
        center + v * 1.35, center + v * 3.55 + side * 0.64, center + v * 6.9,
        center + v * 3.55 - side * 0.64, i % 2 == 0 ? 0xbf5635 : 0xf8b84b)
    }
    ring(plaza + up * 0.062, 1.62, 0.17, 0xf8bc51, 0.68)
    for i in 0..<7 {
      let v = V2(-22 + Float(i) * 7, i % 2 == 0 ? -17 : 19)
      tree(xyz(town + v), 1.58, i % 3, &rng)
    }
    // Strings of lanterns sag from the ridge houses towards the market.
    for j in -1...1 {
      let x = Float(j) * 8
      var last = plaza + V3(-14, 6, x)
      for k in 1...18 {
        let u = Float(k) / 18
        let next = plaza + V3(-14 + 28 * u, 6 - 1.45 * sin(u * pi), x)
        rod(last, next, 0.026, 0.026, 0x492842, 4)
        if k % 2 == 1 {
          gem(next - up * 0.29, V3(0.205, 0.36, 0.205), k % 4 == 1 ? 0xff5637 : 0xffbe59, 1.26)
          post(next - up * 0.89, 0.41, 0.028, 0.024, 0xf0a734, 4, 0.66)
        }
        last = next
      }
    }
    for (i, p) in d.guides.enumerated() where i < 3 {
      gate(xyz(p + V2(0, -5)), 0, 1.1)
      pose()
      lantern(xyz(p + V2(3, 2)), 1.41)
      lantern(xyz(p + V2(-3, 2)), 1.41)
      if i == 2 { inn(p + V2(-12, -6), pi / 2, 2, 0x1d485d) }
    }
    let tower = xyz(d.harbor + V2(-8, -10))
    for k in 0..<5 {
      let r: Float = 2.85 - Float(k) * 0.28
      post(tower + up * Float(k) * 2.9, 2.93, r, r - 0.26, k % 2 == 0 ? 0xfbf0c9 : 0xac2839, 14)
    }
    post(tower + up * 14.42, 0.47, 2.13, 2.13, 0x213959)
    post(tower + up * 14.86, 1.98, 1.17, 1.17, 0xffd55c, 12, 1.57)
    post(tower + up * 16.84, 1.37, 2.16, 0, 0xad2937, 14)
    for (i, v) in camps.enumerated() {
      for s: Float in [-1, 1] {
        let p = xyz(v + V2(8 * s, -6))
        post(p, 4.45, 4, 0.25, i % 2 == 0 ? 0xbc5836 : 0x2f5973, 6)
        post(p + up * 4.2, 1.71, 0.09, 0.075, 0x3a253a)
        tri(p + up * 4.45, p + up * 5.9, p + V3(2.6, 5.62, 0), d.color)
      }
      ring(xyz(v, 0.23), 10.7, 0.15, d.color, 0.51)
    }
    for (i, v) in Domain.shrines.enumerated() {
      let p = xyz(v)
      let color = Domain.trailColors[i + 1]
      for k in 0..<12 {
        let a = Float(k) * tau / 12
        let base = p + xyz(dir(a)) * 15
        if i == 0 {
          let q = base + xyz(dir(a)) * 2.5 + up * Float(k % 2 == 0 ? 12 : 7)
          rod(base, q, 2.7, 0.08, 0x168ea6, 6)
          rod(q - up * 2.2, q + up * 2.3, 1.21, 0, 0x8dffe5, 5, 0.79)
        } else if i == 1 {
          tree(base, 1.67, 1, &rng)
          gem(base + up * 4.5, V3(0.61, 0.87, 0.61), color, 1.32)
        } else {
          post(base, 10, 0.76, 0.57, 0x2d1b53, 6)
          post(base + up * 9.8, 0.47, 0.88, 0.88, 0xfecf78, 8)
          gem(base + up * 11, V3(0.61, 1.49, 0.61), color, 1.05)
        }
      }
      ring(p + up * 0.26, 16, 0.22, color, 1.13, 72)
      post(p, 0.54, 3.8, 3.33, 0x403850, 12)
      post(p + up * 0.51, 0.1, 3.3, 3.3, color, 12, 1)
    }
    pose()
  }
}

extension Mesh {
  mutating func settlementDetails(_ d: Domain) {
    let p = Domain.haven
    for i in 0..<16 {
      let a = Float(i) * tau / 16
      if i % 4 == 0 { continue }
      let center = xyz(p + dir(a) * 9.5)
      if i % 2 == 0 {
        lantern(center, 1.43)
      } else {
        post(center, 0.52, 0.86, 1.11, 0x8b4244, 7)
        post(center + up * 0.44, 0.16, 1.18, 1.18, 0xd69b47, 8)
        for j in 0..<12 {
          let u = xyz(dir(Float(j) * 2.41))
          let stem = center + up * 0.61 + u * (j % 2 == 0 ? 0.23 : 0.48)
          let tip = stem + up * (0.35 + 0.19 * sin(Float(j) * 1.76)) + u * 0.33
          rod(stem, tip, 0.094, 0.047, 0x29675a, 4)
          gem(tip, V3(0.18, 0.19, 0.17), j % 3 == 0 ? 0xffbe51 : 0xff548c, 0.36, 5)
        }
      }
    }
    // Stone paths, with a small shrine on the far side of the village.
    for k in 0..<4 {
      let heading = xyz(dir(Float(k) * pi / 2))
      let side = cross(heading, up)
      for j in 0..<14 {
        let mid = xyz(p, 0.07) + heading * (8.3 + 0.82 * Float(j))
        let b = heading * 0.38
        let e = side * 1.6
        quad(mid - b - e, mid - b + e, mid + b + e, mid + b - e, j % 2 == 0 ? 0xad826f : 0xc39774)
      }
    }
    gate(xyz(p + V2(-21, 0)), pi / 2, 1.36)
    for i in 0..<12 {
      let q = xyz(p + dir(Float(i) * tau / 12 + 0.14) * 29)
      post(q, 2.52, 0.18, 0.12, 0x714035)
      gem(q + up * 2.56, V3(0.44, 0.7, 0.46), 0xff8151, 1.15)
      post(q + up * 3.15, 0.38, 0.67, 0.07, 0x3f3053, 7)
    }
    // The port occupies a strip of sand west of the lighthouse. Leave an
    // open lane along the sea for the mirrors and the swimming course.
    let port = d.harbor
    inn(port + V2(-14, 12), pi * 0.73, 1, 0x195263)
    inn(port + V2(-22, -12), pi * 0.27, 1, 0x195263)
    for sign: Float in [-1, 1] {
      let anchor = xyz(port + V2(7, sign * 7))
      for j in 0..<4 {
        let at = anchor + V3(-3 * Float(j), 0, 0)
        post(at, 3.66, 0.073, 0.061, 0x50314b)
        let q = at + up * 3.6
        if j < 3 {
          let v = q - V3(3, 0, 0)
          rod(q, v, 0.03, 0.03, 0x392f42, 4)
          for k in 0..<4 {
            let f = q - V3(Float(k) * 0.75, 0, 0)
            tri(
              f, f - V3(0.74, 0, 0), f - V3(0.37, 0.86, 0.1),
              [0xf44136, 0xfef3c1, 0xffad31, 0x51d9e8][k])
          }
        }
      }
    }
    // Slender outriggers with two curved, battened sails.
    for j in 0..<6 {
      let theta = pi / 2 + (j % 2 == 0 ? -1 : 1) * (0.047 + 0.091 * Float(j / 2))
      let bearing = dir(theta)
      let q = bearing * (d.rim(bearing) + Float(39 + 17 * j))
      pose(xyz(q), theta + 0.48, j == 0 ? 1.19 : 1.58)
      let timber = 0x663039
      for s: Float in [-1, 1] {
        let aft = V3(0, 1.4, -5)
        let front = V3(0, 1.8, 6)
        let a = V3(s * 1.68, 0.83, -2.8)
        let b = V3(s * 1.68, 0.83, 2.87)
        quad(aft, a, a * 0.6 - up, V3(0, -0.4, -4), timber)
        quad(a, b, b * 0.66 - up, a * 0.66 - up, 0x793a2f)
        quad(b, front, V3(0, -0.4, 4.5), b * 0.66 - up, timber)
        for k in [(aft, a), (a, b), (b, front)] { rod(k.0, k.1, 0.118, 0.091, 0xffb646, 5) }
      }
      box(up * 0.65, V3(2.95, 0.28, 6), 0xba7146)
      post(.zero, 11.1, 0.16, 0.095, timber)
      for k in 0..<8 {
        func sail(_ idx: Int, _ side: Float) -> V3 {
          let t = Float(idx) / 8
          return V3(0.81 * sin(pi * t), 1.42 + t * 8.87, side * (1 - t * 0.72))
        }
        let a = sail(k, -3.5)
        let b = sail(k, 3.19)
        let c = sail(k + 1, 3.19)
        let e = sail(k + 1, -3.5)
        quad(a, b, c, e, k == 2 || k == 6 ? 0xffe5a4 : j % 2 == 0 ? 0xe94539 : 0x248ba2)
        rod(a, b, 0.068, 0.056, timber, 4)
      }
      tri(up * 11.1, up * 10.39, V3(0, 10.8, -2.14), 0xffb936)
      pose()
    }
  }
}
