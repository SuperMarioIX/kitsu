import Foundation
import simd

private let timber = 0x542938
private let gilt = 0xffb242

extension Mesh {
  // Flat roofs and balconies sit on deep foundations. Undo the terrain
  // displacement around each anchor, leaving roads and plantings conformal.
  private mutating func levelFoundation(_ from: Int, _ d: Domain, _ p: V2) {
    let base = d.elevation(p)
    for k in from..<vertices.count {
      vertices[k].p.y += base - d.elevation(xz(vertices[k].p))
    }
  }

  // A two-stage curved roof, with a turned-up silhouette and a gold hip on
  // each corner. The repeated roof panels share one profile at all scales.
  private mutating func tiledRoof(_ y: Float, _ width: Float, _ tile: Int) {
    for i in 0..<4 {
      let f = xyz(dir(Float(i) * pi / 2))
      let side = cross(up, f)
      func edge(_ k: Int, _ row: Int) -> V3 {
        let u = Float(k) / 4 - 1
        let t = Float(row) / 3
        let r = width * (0.18 + t * 0.82)
        let h = 0.56 * (1 - t) * (1 - t) + 0.175 * u * u * t * t
        return up * (y + h * width) + f * r + side * (r * u)
      }
      for k in 0..<8 {
        for j in 0..<3 {
          let a = edge(k, j)
          let b = edge(k, j + 1)
          quad(a, b, edge(k + 1, j + 1), edge(k + 1, j), k % 2 == 0 ? tile : 0x263955)
          if k == 0 { rod(a, b, 0.09, 0.09, gilt, 4, 0.32) }
        }
        let q = edge(k, 3)
        let e = edge(k + 1, 3)
        quad(q, e, e - up * 0.32, q - up * 0.32, timber)
        quad(q, e, e - up * 0.085, q - up * 0.085, gilt, 0.37)
        tri(up * (y - 0.28), q - up * 0.32, e - up * 0.32, 0x782f29)
      }
      let tip = edge(0, 3)
      rod(tip, tip + up * 0.55 + f * 0.32, 0.165, 0, gilt, 5)
      post(tip - up * 0.77, 0.62, 0.024, 0.024, timber, 4)
      gem(tip - up * 0.86, V3(0.21, 0.35, 0.21), 0xff5231, 1.3, 5)
      gem(tip - up * 1.27, V3(0.064, 0.2, 0.064), gilt, 0.68, 4)
    }
    box(up * (y + width * 0.55), V3(width * 0.41, 0.18, width * 0.41), tile)
  }

  private mutating func watchtower(_ h: Float, _ tile: Int, _ silk: Int) {
    let stone = 0x49405a
    post(-up * 1.6, 3.65, 3.4, 2.65, stone, 8)
    post(up * 1.69, 0.41, 2.94, 2.87, 0xbb7955, 8)
    let deck = up * h
    box(deck, V3(6.44, 0.43, 6.44), timber)
    box(deck - up * 0.23, V3(6.56, 0.13, 6.56), gilt)
    // Open timber truss, lookout rail, braces, and glowing paper windows.
    for j in 0..<4 {
      let f = xyz(dir(Float(j) * pi / 2))
      let v = cross(up, f)
      let a = (f + v) * 1.81
      rod(a + up * 1.84, a + deck + up * 3.8, 0.255, 0.196, 0x9c362a, 5)
      for k in 0..<2 {
        let bottom = up * (2 + Float(k) * (h - 2) / 2)
        let top = bottom + up * ((h - 2) / 2)
        let b = (f - v) * 1.81
        rod(a + bottom, b + top, 0.15, 0.15, timber, 4)
        rod(b + bottom, a + top, 0.15, 0.15, timber, 4)
        rod(a + bottom, b + bottom, 0.22, 0.22, 0x833535, 4)
      }
      let c = deck + f * 3
      rod(a + deck - up * 1.67, c + v * 2.9, 0.128, 0.18, timber, 4)
      for k in -2...1 { post(c + v * (Float(k) * 1.49), 1.25, 0.11, 0.084, 0xbc3627, 4) }
      for y: Float in [0.61, 1.23] {
        rod(c + v * 3 + up * y, c - v * 3 + up * y, 0.1, 0.1, y > 1 ? gilt : 0xb83628, 4)
      }
      let w = deck + f * 1.8 + up * 1.16
      quad(
        w - v * 1.58, w + v * 1.58, w + v * 1.58 + up * 2.4, w - v * 1.58 + up * 2.4, 0xffb14a, 0.92
      )
      for k in -1...1 { post(w + v * Float(k) * 0.84 + f * 0.04, 2.4, 0.075, 0.065, timber, 4) }
      rod(
        w - v * 1.63 + up * 1.28 + f * 0.05, w + v * 1.63 + up * 1.28 + f * 0.05, 0.067, 0.067,
        timber, 4)
      if j % 2 == 0 {
        let q = deck - up * 0.24 + f * 2.35
        quad(q - v, q + v, q + v - up * 3.58, q - v - up * 3.58, silk)
        let m = q - up * 1.64 + f * 0.03
        quad(m - up, m - v * 0.7, m + up, m + v * 0.7, gilt, 0.42)
        tri(q - v - up * 3.57, q - v * 0.04 - up * 3.57, q - v - up * 4.6, silk)
        tri(q + v - up * 3.57, q + v * 0.04 - up * 3.57, q + v - up * 4.6, silk)
      }
    }
    tiledRoof(h + 3.62, 3.86, tile)
    let pole = deck + up * 5.76
    post(pole, 4.4, 0.1, 0.071, timber, 5)
    gem(pole + up * 4.44, V3(0.19, 0.32, 0.19), gilt, 1.12)
    for j in 0..<7 {
      func flag(_ k: Int) -> V3 {
        let u = Float(k) / 7
        return pole + V3(4.8 * u, 4 - u * 0.91 + sin(tau * u) * 0.29, 0.56 * sin(7 * u))
      }
      let a = flag(j)
      let b = flag(j + 1)
      quad(a, b, b - up * 1.65, a - up * 1.65, j == 1 ? gilt : silk)
      quad(a, b, b - up * 0.1, a - up * 0.1, gilt)
    }
  }
  private mutating func cottage(_ tile: Int, _ silk: Int, _ levels: Int) {
    box(-up * 0.64, V3(6.11, 2.16, 6.11), 0x564658)
    for floor in 0..<levels {
      let r: Float = 2.73 - Float(floor) * 0.43
      let base = up * (0.43 + Float(floor) * 3.94)
      box(base + up * 1.82, V3(r * 2, 3.64, r * 2), 0xf1bd8a)
      for j in 0..<4 {
        let f = xyz(dir(Float(j) * pi / 2))
        let side = cross(up, f)
        let q = base + f * (r + 0.045)
        let c = q + side * r
        post(c, 3.6, 0.217, 0.168, silk, 5)
        post(c + up * 2.92, 0.26, 0.28, 0.29, gilt, 5)
        for k in -1...1 {
          let door = j == 2 && k == 0 && floor == 0
          let b = q + side * Float(k) * r * 0.62
          let u = b + up * (door ? 0 : 1.01)
          let t = b + up * 2.88
          let span = side * r * 0.265
          quad(u - span, u + span, t + span, t - span, door ? 0x45203a : 0xffcc72, door ? 0 : 0.91)
          for s: Float in [-1, 0, 1] {
            rod(u + span * s + f * 0.03, t + span * s + f * 0.03, 0.059, 0.059, timber, 4)
          }
          if !door {
            rod(
              b - span + up * 1.89 + f * 0.04, b + span + up * 1.89 + f * 0.04, 0.05, 0.05, timber,
              4)
          }
        }
        for y: Float in [0.12, 0.96, 2.91, 3.37] {
          let beam = q + f * 0.08 + up * y
          if j == 2 && floor == 0 && y == 0.96 { continue }
          rod(beam - side * r, beam + side * r, 0.094, 0.094, timber, 4)
        }
      }
      tiledRoof(base.y + 3.46, r + 1.23, tile)
    }
    for k in 0..<2 {
      box(V3(0, 0.14 + Float(k) * 0.18, 3.45 - Float(k) * 0.52), V3(2.44, 0.22, 0.58), 0xb67348)
    }
  }

  private mutating func marketStall(_ silk: Int) {
    box(up * 0.1, V3(4.24, 1.96, 2.15), timber)
    box(up * 1.11, V3(4.51, 0.15, 2.31), 0xffad50)
    for s: Float in [-1, 1] {
      post(V3(1.96 * s, 0, -0.86), 3.9, 0.113, 0.088, timber, 5)
      post(V3(1.96 * s, 0, 0.86), 3.2, 0.113, 0.088, timber, 5)
    }
    for k in 0..<9 {
      let p = V3(Float(k) * 0.54 - 2.43, 4.04, -1.57)
      let w = V3(0.54, 0, 0)
      let q = p + V3(0, -1.06, 3.37)
      let c = k % 2 == 1 ? silk : 0xffe5ad
      quad(p, p + w, q + w, q, c)
      quad(q, q + w, q + w - up * 0.34, q - up * 0.34, c)
      tri(q - up * 0.34, q + w - up * 0.34, q + w * 0.5 - up * 0.6, c)
      for j in 0..<3 {
        gem(
          V3(p.x + 0.28, 1.39, 0.65 - Float(j) * 0.58), V3(0.23, 0.26, 0.23),
          [0xed4a31, 0x94d948, 0xffab25][k / 3], 0.23, 5)
      }
    }
  }

  private mutating func siteBuildings(_ site: Outpost) {
    let d = site.domain
    let tile = [0x185270, 0x177776, 0x532847][d.i]
    let silk = [[0xd7322b, 0xa9304c], [0x128a96, 0xcb3866], [0xd2451c, 0x862e65]][d.i][site.id % 2]
    var rng = Random(UInt64(9876 + site.id))
    for b in site.buildings {
      let first = vertices.count
      pose(xyz(b.position), b.angle)
      material = detailed ? 8 : 0
      switch b.part {
      case .tower:
        watchtower(
          site.kind == .village ? 8.5 + Float(site.id % 3) * 1.38 : rng.range(11, 16), tile, silk)
      case .hall, .home:
        if b.part == .hall { scale = 1.18 }
        let levels = b.part == .hall ? 2 + site.id % 2 : (rng.next() < 0.32 ? 2 : 1)
        cottage(tile, silk, levels)
      case .stall: marketStall(silk)
      case .belfry:
        for side: Float in [-1, 1] {
          for z: Float in [-1.53, 1.53] {
            let p = V3(side * 1.82, -1, z)
            post(p, 7, 0.33, 0.24, silk, 6)
            post(p + up * 1.12, 0.72, 0.42, 0.37, timber, 6)
          }
        }
        tiledRoof(6, 3.43, tile)
        post(up * 4.14, 1.94, 0.13, 0.13, timber, 6)
        post(up * 2.15, 2.22, 1.18, 0.79, 0xa77141, 14)
        post(up * 1.86, 0.44, 1.41, 1.13, 0xcc8e49, 14)
        post(up * 3.95, 0.16, 0.94, 0.92, gilt, 14)
        post(up * 2.68, 0.18, 1.17, 1.15, gilt, 14)
        gem(up * 1.77, V3(repeating: 0.38), 0xffae5b, 1.2)
        ring(up * 1.82, 1.45, 0.087, gilt, 1.05)
      case .pillar:
        let height: Float = length(b.position - site.center) < 6 ? 7 : rng.range(2, 5)
        let stone = [0x645467, 0x376071, 0x944545][d.i]
        post(-up, 1.89, 1.84, 1.58, stone, 6)
        post(up * 0.82, height - 0.92, 1.36, 0.89, stone, 6)
        for k in 1...3 {
          post(
            up * Float(k) * height / 4, 0.12, 1.45 - Float(k) * 0.116, 1.45 - Float(k) * 0.116,
            d.color, 6, 0.84)
        }
        post(up * (height - 0.4), 0.54, 0.94, 1.45, stone, 6)
        if height < 7 { post(up * height, 1.86, 0.72, 0.046, d.color, 5, 0.8) }
      }
      levelFoundation(first, d, b.position)
      material = 0
      pose()
    }
    pose(xyz(site.center), site.angle)
    switch site.kind {
    case .ruin:
      box(V3(0, 7.51, -4), V3(10.5, 1.14, 2.61), 0x574763)
      box(V3(0, 8.13, -4), V3(10.91, 0.16, 2.95), gilt)
      post(V3(0, 8.18, -4), 1.7, 1.26, 0.34, 0x635373, 6)
      ring(up * 0.13, 5.33, 0.18, d.color, 0.81, 36)
      for _ in 0..<9 {
        let p = V3(rng.range(-6, 6), 0, -6.21)
        gem(p, V3(1.21, rng.range(0.6, 1.91), 1.06), 0x4d495b, 0, 5)
      }
    case .watch:
      for s: Float in [-1, 1] {
        for k in 0..<6 {
          let p = V3(s * (3.55 + 0.77 * Float(k)), 0, 3.3 - Float(k) * 0.64)
          post(p - up * 0.26, 2.43, 0.33, 0.33, 0x813f2d, 5)
          post(p + up * 2.17, 0.76, 0.33, 0.02, 0xd58b52, 5)
        }
        lantern(V3(s * 3.3, 0, 5), 1.28)
      }
    case .market, .bell:
      for s: Float in [-1, 1] {
        lantern(V3(s * 3.14, 0, 4.6), 1.25)
        tree(V3(s * 5.6, 0, -5.53), 1.43, site.id % 3, &rng)
      }
    case .grove:
      for sign: Float in [-1, 1] {
        tree(V3(sign * 4.4, -0.25, -2.33), 1.32, site.id % 3, &rng)
      }
      for k in 0..<8 {
        let a = Float(k) * 2.4
        let v = xyz(dir(a))
        if v.z > 0.41 { continue }
        let base = v * 3.3
        rod(base - up * 0.36, base + up * 1.12 + v * 0.3, 0.83, 0.35, 0x524059, 5)
        gem(base + up * 1.47 + v * 0.3, V3(0.25, 0.68, 0.25), d.color, 0.84, 5)
      }
    case .village:
      if site.id % 3 == 2 {
        gate(xyz(site.point(0, 18)), site.angle, 1.1)
        pose(xyz(site.center), site.angle)
      }
      // Short side streets join the lantern walk at the village square.
      for sign: Float in [-1, 1] {
        for k in 0..<6 {
          let q = V3(sign * (3.21 + Float(k) * 1.5), 0.096, -1.67)
          let x = V3(0.729, 0, 0)
          let z = V3(0, 0, 1.06)
          quad(q - x - z, q + x - z, q + x + z, q - x + z, k % 2 == 0 ? 0xc39878 : 0xb3856a)
        }
      }
      for k in -6...7 {
        let q = V3(0, 0.11, Float(k) * 2.15)
        let x = V3(2.42, 0, 0)
        let z = V3(0, 0, 1.055)
        quad(q - x - z, q + x - z, q + x + z, q - x + z, k % 2 == 0 ? 0xd29157 : 0xca8158)
      }
      ring(up * 0.16, 5.64, 0.22, 0xffc45a, 0.42, 40)
      for s: Float in [-1, 1] {
        lantern(V3(3.52 * s, 0, 13.55), 1.38)
        lantern(V3(3.52 * s, 0, -9.4), 1.13)
        for z: Float in [-6.3, 6.5] { tree(V3(17.11 * s, 0, z), 1.63, site.id % 3, &rng) }
      }
      for z: Float in [-12, 12] {
        func rope(_ k: Int) -> V3 {
          let f = Float(k) / 18
          return V3((f - 0.5) * (z > 0 ? site.gateWidth * 2 : 26), 7.63 - sin(pi * f) * 2.4, z)
        }
        for k in 0..<18 {
          let a = rope(k)
          let b = rope(k + 1)
          rod(a, b, 0.038, 0.038, timber, 4)
          if k.isMultiple(of: 2) {
            gem(a - up * 0.39, V3(0.26, 0.44, 0.26), k % 4 == 0 ? 0xff4922 : gilt, 1.4, 6)
            post(a - up * 1.24, 0.47, 0.049, 0.027, gilt, 4)
          } else {
            tri(a, b, (a + b) * 0.5 - up * 0.77, silk)
          }
        }
      }
    }
    pose()
  }

  mutating func settlements(_ d: Domain) {
    for site in d.outposts { siteBuildings(site) }
  }
}

extension Mesh {
  mutating func outdoorTreasure(_ g: Arena) {
    for site in g.land.outposts where length_squared(site.center - g.pos) < 115 * 115 {
      if length_squared(site.center - g.pos) < 58 * 58 {
        residents(site, g.t)
      }
      for chest in site.loot {
        let distance = length_squared(chest.position - g.pos)
        if distance > 95 * 95 { continue }
        let opened = g.collected(chest)
        let elapsed = g.lastChest.map { $0.id == chest.id ? g.t - $0.time : 2 } ?? 2
        let trim = opened ? 0x98684b : chest.trim
        let wood =
          opened
          ? 0x573237 : chest.coins < 750 ? 0x9b3427 : chest.coins < 1750 ? 0x15536a : 0x622774
        pose(xyz(chest.position), chest.heading)
        let glow: Float = opened ? 0 : 0.47
        box(up * 0.34, V3(2.28, 0.84, 1.37), wood)
        box(up * 0.13, V3(2.39, 0.16, 1.46), trim, glow)
        box(up * 0.79, V3(2.36, 0.144, 1.43), trim, glow)
        box(up * 0.86, V3(2.14, 0.038, 1.22), 0x321d2c)
        for s: Float in [-1, 1] {
          box(V3(s * 0.81, 0.48, 0), V3(0.15, 0.73, 1.44), trim, glow)
          if distance < 30 * 30 {
            for h: Float in [0.33, 0.61] {
              gem(V3(s * 0.81, h, 0.735), V3(repeating: 0.053), 0xffdb9a, glow, 4)
            }
          }
        }
        // The lid rolls back around the rear edge. Only the claim is saved.
        let lid = vertices.count
        for k in 0..<10 {
          func edge(_ j: Int) -> V3 {
            let theta = Float(j) * pi / 10
            return V3(0, 0.87 + 0.61 * sin(theta), 0.72 * cos(theta))
          }
          let a = edge(k)
          let b = edge(k + 1)
          let span = V3(1.16, 0, 0)
          quad(
            a - span, a + span, b + span, b - span, k % 2 == 0 ? wood : opened ? 0x593035 : 0x963d30
          )
          for s: Float in [-1, 1] {
            tri(a + s * span, b + s * span, up * 0.87 + s * span, wood)
            let x = V3(0.815 * s, 0.024, 0)
            let band = V3(0.091, 0, 0)
            quad(a + x - band, a + x + band, b + x + band, b + x - band, trim, glow)
            rod(a + s * span, b + s * span, 0.046, 0.046, trim, 4, glow)
          }
        }
        box(up * 0.874, V3(2.36, 0.07, 1.46), trim, glow)
        box(V3(0, 0.83, 0.755), V3(0.49, 0.53, 0.11), trim, glow, pi / 4)
        gem(V3(0, 0.84, 0.83), V3(0.125, 0.16, 0.07), 0x27152a, 0, 5)
        if opened {
          let amount = easeStroke(elapsed / 0.37)
          poseRange(lid, point(V3(0, 0.86, -0.72)), simd_quatf(angle: -1.94 * amount, axis: right))
          if elapsed < 1 {
            for j in 0..<14 {
              let t = clamp((elapsed - Float(j % 5) * 0.05) / 0.79, 0, 1)
              if t <= 0 || t >= 1 { continue }
              let ray = xyz(dir(Float(j) * 2.4))
              let height = 1.1 + sin(t * pi) * (1.57 + Float(j % 4) * 0.61)
              let p = up * height + ray * (t * 1.6)
              let axis = xyz(dir(t * 12 + Float(j))) * 0.036
              let r = 0.167 * (1 - t * t)
              rod(p - axis, p + axis, r, r, 0xffc533, 9, 1.19)
            }
          }
        } else {
          let p = up * (2.31 + 0.16 * sin(3 * g.t))
          let axis = xyz(dir(g.t * 2)) * 0.069
          rod(p - axis, p + axis, 0.35, 0.35, 0xffad28, 16, 1.21)
          rod(p - axis * 1.12, p + axis * 1.12, 0.24, 0.24, 0xffec88, 12, 1.22)
          for j in 0..<7 {
            let t = (g.t * 0.65 + Float(j) * 0.38).truncatingRemainder(dividingBy: 1)
            let at = xyz(dir(Float(j) * 2.42 + g.t), 0.42 + 2.8 * t)
            gem(at, V3(0.055, 0.169, 0.055) * sin(pi * t), 0xffda76, 1.52, 4)
          }
          ring(up * 0.15, 1.69, 0.071, trim, 0.93, 32)
        }
        pose()
      }
    }
  }
}

extension Mesh {
  // Local shopkeepers stay behind the counter. Two lantern bearers walk
  // opposite loops along the sides of the main street, clear of the chests.
  private mutating func residents(_ site: Outpost, _ time: Float) {
    if site.kind != .village && site.kind != .market { return }
    func robe(_ j: Int) -> Int { [0x196878, 0xa63146, 0x55317b, 0x34754a][(j + site.id) % 4] }
    for b in site.buildings where b.part == .stall {
      pose(xyz(b.position), b.angle)
      resident(robe(1), time, 0, true)
    }
    if site.kind == .village {
      for j in 0..<2 {
        let side: Float = j == 0 ? 1 : -1
        let phase = time * 0.26 + Float(j) * pi + Float(site.id)
        let x = side * (3.1 + 0.61 * cos(phase))
        let z = 7.14 * sin(phase)
        let heading = site.angle - atan2(-side * 0.61 * sin(phase), 7.14 * cos(phase))
        pose(xyz(site.point(x, z)), heading, 0.94)
        resident(robe(2 + j), time, cos(phase) * sin(6.3 * time + Float(j)), false)
      }
    }
    pose()
  }
  private mutating func resident(_ coat: Int, _ time: Float, _ step: Float, _ seller: Bool) {
    let bob = 0.06 * abs(step) + 0.034 * sin(3.27 * time)
    let head = up * (1.68 + bob)
    post(up * (0.36 + bob), 1, 0.49, 0.31, coat, 9)
    post(up * (0.89 + bob), 0.135, 0.435, 0.422, gilt, 9, 0.53)
    gem(head, V3(0.53, 0.51, 0.51), 0x282138)
    for side: Float in [-1, 1] {
      let swing = step * side
      let foot = V3(0.22 * side, 0.13 + 0.13 * max(0, -swing), 0.29 * swing)
      rod(foot, V3(0.2 * side, 0.55, 0), 0.135, 0.12, 0x462f36, 5)
      gem(foot, V3(0.16, 0.13, 0.24), 0x262039, 0, 5)
      gem(head + V3(0.166 * side, 0, 0.454), V3(0.062, 0.116, 0.056), 0xffdf80, 1.23, 5)
      let hold = !seller && side > 0
      let hand =
        head
        + V3(
          side * 0.57, hold ? -0.41 : seller ? -0.31 : -0.88,
          hold ? 0.5 : seller ? 0.49 : -swing * 0.32)
      rod(head + V3(0.24 * side, -0.46, 0), hand, 0.153, 0.2, coat, 6)
      gem(hand, V3(repeating: 0.137), 0x442534, 0, 5)
      if hold {
        post(hand - up * 0.24, 0.59, 0.039, 0.039, timber, 4)
        gem(hand + up * 0.49, V3(0.18, 0.28, 0.18), 0xff7638, 1.4)
      }
    }
    post(head + up * 0.31, 0.49, 0.78, 0.057, seller ? 0xcc4e37 : 0xd48b36, 10)
    ring(head + up * 0.31, 0.78, 0.064, gilt, 0.48, 18)
  }
}
