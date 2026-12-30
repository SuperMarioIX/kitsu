import Foundation
import simd

extension Mesh {
  // Local coordinates face the player on arrival from the town square.
  mutating func hall(_ smith: Bool) {
    let wood = 0x663524
    let iron = 0x262435
    let gold = 0xffb43a
    let trim = 0xc97a39
    let roof = smith ? 0x963829 : 0x205474
    let hot = smith ? 0xff6726 : 0x45fbd7
    let s: Float = smith ? 1 : -1
    pose(V3(5.95 * s, 0, -9.36), pi + s * 0.10)
    if detailed { material = 8 }
    box(V3(0, 0.26, 0), V3(6.7, 0.54, 4.96), 0x524459)
    box(V3(0, 0.54, 0.1), V3(6.8, 0.16, 5.15), trim)
    box(V3(0, 2.21, -0.65), V3(6.12, 3.28, 3.48), wood)
    box(V3(0, 2.82, 1.13), V3(6, 3.88, 0.23), 0x321f30)
    tri(V3(-3.3, 3.8, 2.3), V3(3.3, 3.8, 2.3), V3(0, 6.66, 2.3), 0x723623)
    for d: Float in [-1, 1] {
      for z: Float in [-2.09, 2.04] {
        let p = V3(d * 2.91, 0, z)
        box(p + up * 2.3, V3(0.34, 4.6, 0.33), wood)
        for h: Float in [0.6, 1.06, 3.72] {
          box(p + up * h, V3(0.47, 0.19, 0.47), trim)
        }
        box(p + up * 0.43, V3(0.69, 0.88, 0.69), 0x413848)
        box(p + V3(-0.51 * d, 3.65, 0), V3(0.22, 1.56, 0.18), trim, 0, -d * 0.74)
      }
      let p = V3(d * 2.14, 2.49, 1.31)
      box(p, V3(1.06, 1.96, 0.23), trim)
      box(p + V3(0, 0, 0.07), V3(0.88, 1.74, 0.22), smith ? 0xffbb43 : 0x69edd5, 0.95)
      box(p + V3(0, 0, 0.23), V3(0.105, 1.89, 0.13), iron)
      for k in -1...1 { box(p + V3(0, Float(k) * 0.45, 0.23), V3(1, 0.09, 0.12), iron) }
      for j in 0..<7 {
        let f = Float(j)
        let u = V3(d * (0.27 + 0.54 * f), 6.5 - f * 0.4, 0)
        box(u, V3(0.95, 0.32, 5.92), j % 2 == 0 ? roof : iron, 0, -d * 0.64)
        box(u + V3(0, 0, 2.99), V3(0.93, 0.27, 0.19), trim, 0, -d * 0.64)
        box(u + V3(0, 0.11, 3.06), V3(0.89, 0.061, 0.088), gold, 0.4, -d * 0.64)
      }
      if detailed {
        let apex = V3(0, 6.81, 0)
        for i in 0..<16 {
          let z = Float(i) * 0.38 - 2.84
          let root = apex + V3(0, 0, z)
          let edge = V3(d * 4.01, 3.82, z)
          rod(root, edge, 0.078, 0.104, roof, 8)
          gem(edge, V3(0.13, 0.14, 0.13), trim, 0.14, 6)
        }
        for i in 0..<7 {
          let p = V3(d * (0.28 + 0.541 * Float(i)), 6.51 - Float(i) * 0.4, 3.094)
          rod(p, p + V3(0, 0, 0.065), 0.075, 0.049, gold, 8, 0.4)
        }
        let strip = V3(d * 1.34, 3.88, 2.59)
        for z in 0..<4 {
          let a = strip + V3(d * Float(z) * 0.48, 0, 0)
          box(a, V3(0.44, 0.38, 0.062), roof)
          box(a - up * 0.158, V3(0.44, 0.04, 0.07), gold, 0.41)
          box(a + V3(0, 0, 0.039), V3(0.108, 0.108, 0.018), hot, 0.69, pi / 4)
        }
      }
      let hook = V3(d * 3.41, 3.17, 2.5)
      if detailed {
        // Glazed trim, red cords and suspended silk lanterns frame each doorway.
        for i in 0..<14 {
          let f = Float(i)
          let n = V3(d*(0.2+f*0.276),6.75-f*0.205,3.115)
          rod(n,n+V3(0,0,0.11),0.109,0.105,iron,12)
          rod(n+V3(0,0,0.108),n+V3(0,0,0.127),0.078,0.078,gold,12,0.38)
          gem(n+V3(0,0,0.139),V3(0.047,0.047,0.021),roof)
        }
        let at = V3(d*2.43,3.31,2.63)
        post(at,0.69,0.019,0.019,gold)
        gem(at,V3(0.258,0.372,0.258),smith ? 0xf13c1f : 0x248caf,0.49,10)
        for j in -3...3 {
          let r = 0.242 - Float(j*j)*0.008
          post(at+up*Float(j)*0.079,0.018,r,r,trim,14,0.43)
        }
        for q: Float in [-1,1] { post(at+up*q*0.328,0.067,0.166,0.166,gold,12,0.44) }
        rod(at-up*0.34,at-up*0.68,0.021,0.067,0xd92b22)
      }
      post(hook, 0.86, 0.037, 0.037, iron)
      gem(hook, V3(0.255, 0.41, 0.255), hot, 1.12)
      post(hook + up * 0.29, 0.12, 0.28, 0.06, gold)
      post(hook - up * 0.46, 0.16, 0.06, 0.26, gold)
    }
    box(V3(0, 4.07, 2.48), V3(7.39, 0.3, 0.35), iron)
    box(V3(0, 4.22, 2.48), V3(7.47, 0.075, 0.39), trim)
    let badge = V3(0, 4.97, 2.85)
    material = 0
    if detailed {
      for i in 0..<28 {
        let angle = tau*Float(i)/28
        let ray = V3(cos(angle),sin(angle),0)
        let a = badge + ray*0.945 + V3(0,0,0.245)
        rod(a,a+ray*(i%7==0 ? 0.13 : 0.065),0.022,0.014,gold,5,0.7)
      }
    }
    rod(badge, badge + V3(0, 0, 0.19), 1.21, 1.21, gold, 12)
    rod(badge, badge + V3(0, 0, 0.23), 1.074, 1.074, iron, 12)
    let chimney = V3(s * 2.09, 3.7, -1.33)
    post(chimney, 4.4, 0.87, 0.66, 0x53303a, 6)
    for f: Float in [1.92, 3.83, 4.37] { post(chimney + up * f, 0.14, 0.79, 0.79, trim, 6) }
    if smith {
      let stamp = badge + V3(0, 0, 0.32)
      box(stamp, V3(0.18, 1.58, 0.12), creamMetal, 0.82, -0.63)
      box(stamp + V3(0.25, 0.37, 0), V3(1.21, 0.47, 0.14), gold, 0.75, -0.63)
      for d: Float in [-1, 1] {
        for k in 0...4 {
          box(
            V3(d * 1.29, 0.84 + Float(k) * 0.43, 1.83), V3(0.59, 0.41, 1.23),
            k % 2 == 0 ? 0x555366 : 0x726177)
        }
      }
      for j in 0...8 {
        let f = Float(j) * pi / 8
        box(
          V3(cos(f) * 1.29, 2.56 + sin(f) * 1.12, 1.8), V3(0.66, 0.41, 1.29),
          j % 2 == 0 ? 0x4b495b : 0x827184, 0, f)
      }
      box(V3(0, 1.46, 1.27), V3(2.05, 1.54, 0.14), 0xff5b10, 1.17)
      post(V3(0, 0.72, 1.83), 0.19, 1.49, 1.48, 0xffae24, 9, 1.29)
      for n in -3...3 {
        post(V3(Float(n) * 0.306, 0.6, 2.63), 0.65, 0.06, 0.07, iron)
      }
      box(V3(0, 1.08, 2.63), V3(2.33, 0.13, 0.13), iron)
      for d: Float in [-1, 1] {
        let root = V3(d * 2.02, 0.73, 2.42)
        box(root, V3(1.31, 0.61, 0.63), wood)
        for k in -1...1 {
          let h = root + V3(Float(k) * 0.32, 0, 0.05)
          post(h, 0.92, 0.057, 0.057, iron)
          box(h + up * 0.84, V3(0.43, 0.09, 0.14), gold)
          rod(
            h + up * 0.91, h + up * (k == 0 ? 2.4 : 1.94), 0.164, 0.01, k == 0 ? hot : creamMetal,
            4, 0.6)
        }
      }
    } else {
      let p = badge + V3(0, 0, 0.32)
      box(p, V3(0.96, 0.96, 0.12), hot, 0.84, pi / 4)
      box(p + V3(0, 0, 0.08), V3(0.47, 0.47, 0.12), creamMetal, 1.09, pi / 4)
      box(V3(0, 0.91, 2.08), V3(5.48, 0.74, 0.96), wood)
      box(V3(0, 1.36, 2.08), V3(5.82, 0.15, 1.23), gold)
      for j in -2...2 {
        let v = V3(Float(j) * 1.05, 1.47, 2.33)
        post(v, 0.27, 0.4, 0.27, iron)
        post(v + up * 0.24, 0.051, 0.37, 0.33, trim)
        if j != 0 { gem(v + up * 0.63, V3(0.31, 0.47, 0.31), j < 0 ? 0x53fbdb : 0xf997ff, 1.04, 5) }
      }
    }
    pose()
  }
  var creamMetal: Int { 0xffecae }
  mutating func minePass(_ zone: Int) {
    let o = Ore(rawValue: zone % 3)!
    let beam = 0x77412e
    let metal = 0x343143
    var rng = Random(UInt64(zone + 327))
    pose(xyz(World.gallery(zone)), pi + Float(zone) * pi / 3)
    // Give the tall, coarse tunnel walls a continuous camera cutaway. The
    // rails and floor stay visible even when the camera is inside a pillar.
    let previousMaterial = material
    material = 10
    for i in 0...4 {
      let z: Float = -24 - Float(i) * 4
      let h: Float = [11.4, 12.1, 14.2, 12.4, 10.7][i]
      let sandstone = [0x4a455a, 0x573945, 0x4d6075, 0x395152, 0x76534a, 0x45305e][zone]
      for d: Float in [-1, 1] {
        let p = V3(d * 8.02, -1, z)
        post(p, h + 1.7, 4.11, 3.45, sandstone, 7)
        gem(p + up * h, V3(4.58, rng.range(2.65, 6.6), 4.7), sandstone)
        let ledge = p + V3(d * 2.95, h * 0.25, 0)
        gem(ledge, V3(3.92, h * 0.8, 4.24), i % 2 == 0 ? 0x454052 : sandstone)
        for k in 0..<3 {
          let q = V3(d * 4.22, Float(k) * 3.18 + 1.14, z)
          gem(q, V3(0.87, 1.46, 1.42), sandstone, 0, 5)
          let tip = q + V3(-d * rng.range(0.46, 1.2), rng.range(0.76, 2.1), 0.41)
          rod(q, tip, 0.44, 0.14, o.rock, 5)
          rod(q + (tip - q) * 0.65, tip + up * 0.3, 0.26, 0, o.color, 5, 0.89)
        }
        if i % 2 == 0 {
          let v = V3(d * 4, 0, z + 1.1)
          box(v + up * 4.46, V3(0.58, 9.25, 0.67), beam)
          box(v + V3(-d * 1.21, 7.31, 0), V3(0.46, 3.8, 0.59), beam, 0, d * 0.76)
          for h: Float in [0.46, 4.6, 8.25] {
            box(v + up * h, V3(0.69, 0.51, 0.77), metal)
            box(v + up * (h + 0.25), V3(0.72, 0.09, 0.79), 0xd78c3c)
          }
          let lamp = v + V3(-d * 0.62, 4.25, 0.4)
          post(lamp, 2.8, 0.04, 0.04, metal)
          gem(lamp, V3(0.24, 0.55, 0.24), 0xffbc40, 1.23, 6)
          post(lamp + up * 0.39, 0.24, 0.35, 0.13, metal)
        }
      }
      gem(V3(0, 11.89, z), V3(9.23, 3.07, 5.1), sandstone, 0, 9)
      box(V3(0, 9.78, z), V3(10.5, 1.4, 4.12), sandstone)
      if i % 2 == 0 {
        box(V3(0, 8.81, z + 1.09), V3(10.2, 0.68, 0.86), beam)
        box(V3(0, 8.62, z + 1.63), V3(9.5, 0.09, 0.13), 0xf9a247)
        box(V3(0, 8.75, z + 1.64), V3(1.59, 1.59, 0.18), metal, 0, pi / 4)
        box(V3(0, 8.75, z + 1.77), V3(1, 1, 0.19), o.color, 1.08, pi / 4)
      }
    }
    galleryDetail(zone, &rng)
    material = previousMaterial
    box(V3(0, -0.09, -32), V3(8.4, 0.155, 19.4), 0x574858)
    for i in 0..<34 {
      let r = V3(0, 0.028, -19 - Float(i) * 0.745)
      box(r, V3(2.04, 0.073, 0.24), beam)
      for d: Float in [-1, 1] {
        let p = r + V3(d * 0.72, 0.064, 0)
        box(p, V3(0.086, 0.105, 0.78), 0x828498)
        if i % 3 == 0 { box(p + V3(d * 0.18, 0, 0), V3(0.11, 0.11, 0.11), 0xffb344) }
      }
    }
    pose()
  }
  mutating func miningArt(_ g: Arena) {
    if !g.inCave { drift(g) }
    let t = g.t
    if length(g.pos) < 31 {
      pose(V3(5.95, 0, -9.36), pi + 0.10)
      for j in -5...5 {
        let v = V3(Float(j) * 0.177, 0.8, 2.20)
        let heat: Float = 1.62 + sin(t * 5 + Float(j) * 3.1) * 0.58 - abs(Float(j)) * 0.14
        rod(v, v + up * (heat + 0.28), 0.26, 0, 0xff5914, 5, 1.04)
        rod(v + V3(0, 0, 0.17), v + up * heat, 0.162, 0, 0xffd02b, 5, 1.19)
        let y = (t * 1.2 + Float(j + 6) * 0.74).truncatingRemainder(dividingBy: 3)
        gem(v + V3(sin(y) * 0.21, y, 0.53), V3(0.038, 0.081, 0.046), 0xffec7a, 1.38)
      }
      for i in 0..<6 {
        let f = (Float(i) + t * 1.62).truncatingRemainder(dividingBy: 6)
        gem(V3(2.09 + f * 0.43, 8.24 + f, -1.33), V3(repeating: 0.55 + f * 0.18), 0x8f7d81)
      }
      pose(V3(-5.95, 0, -9.36), pi - 0.10)
      let core = V3(0, 2.52 + sin(2 * t) * 0.15, 2.33)
      gem(core, V3(0.46, 0.67, 0.46), 0xa59bff, 1.17, 5)
      for k in 0..<14 {
        let a = t + Float(k) * tau / 14
        gem(core + V3(sin(a), 0.4 * sin(a), cos(a)) * 0.84, V3(repeating: 0.062), 0xffcc72, 1.1)
      }
      pose()
    }
    for v in (g.inCave ? Jade.veins : Vein.all) where length(v.pos - g.pos) < 46 {
      oreCluster(g,v)
    }
  }
}

extension Mesh {
  mutating func galleryDetail(_ zone: Int, _ rng: inout Random) {
    let o = Ore(rawValue: zone % 3)!
    let stone = [0x274544, 0x4c2633, 0x304766][o.i]
    for d: Float in [-1, 1] {
      for i in 0..<28 {
        let z: Float = -22.1 - Float(i) * 0.74
        let r = rng.range(0.34, 0.69)
        let p = V3(d * (3.76 + rng.range(-0.25, 0.18)), 0.1, z)
        gem(p, V3(0.82, r, 0.92), stone, 0, 5)
        let top = V3(d * rng.range(1.25, 3.58), 9.36, z)
        let point = top - up * rng.range(0.86, 2.31)
        rod(top, point, 0.51, 0.04, o == .glacier ? 0xb2ebff : stone, 5, 0.13)
        if i % 4 == 0 { rod(point + up * 0.51, point - up * 0.36, 0.186, 0, o.color, 5, 0.89) }
        if o == .jade {
          let v = p + up * r
          gem(v, V3(0.74, 0.36, 0.75), i % 2 == 0 ? 0x247252 : 0x78b83e, 0, 6)
          if i % 4 == 0 {
            post(v, 0.64, 0.085, 0.112, 0xbcef71, 5)
            post(v + up * 0.53, 0.41, 0.48, 0.06, 0x48ff9d, 7, 0.78)
          }
          if i % 3 == 1 {
            let anchor = top + V3(-d * 0.33, -0.1, 0.51)
            let bottom = anchor - up * rng.range(2.1, 4.51)
            rod(anchor, bottom, 0.04, 0.02, 0x286949, 4)
            for j in 0..<6 {
              let v = bottom + up * Float(j) * 0.35
              rod(
                v, v + V3(j % 2 == 0 ? 0.32 : -0.32, -0.35, 0.16), 0.12, 0,
                j % 2 == 0 ? 0x3b9463 : 0x63dd71, 4)
            }
          }
        } else if o == .ember {
          let v = V3(1.83 * d, 0.065, z)
          quad(
            v, v + V3(d * 1.9, 0, 0), v + V3(d * 1.9, 0, -0.76), v + V3(0, 0, -0.76), 0xff4912, -1)
          box(v + up * 0.14, V3(0.26, 0.28, 0.714), stone)
          if i % 6 == 1 {
            let start = p + V3(-d * 0.14, 0.09, 0)
            let end = start + V3(d * 0.54, 4.7, 0)
            rod(start, end, 0.36, 0.18, 0xff5016, 7, 1.14)
            rod(start - V3(d * 0.24, 0, 0), end, 0.19, 0.21, 0xffc337, 5, 1.18)
          }
        } else {
          gem(p + up * r * 0.59, V3(0.95, 0.5, 0.82), 0xd0f4ff, 0.18, 6)
          if i % 3 == 0 {
            let v = p - V3(d * 0.31, 0, 0)
            rod(v, v + V3(-0.4 * d, rng.range(1.44, 3.1), 0), 0.38, 0, 0x60d7fd, 4, 0.63)
          }
        }
      }
    }
    // The ore cart sits beside the track to keep the route clear.
    let p = V3(2.92, 0.74, -35.2)
    box(p, V3(1.31, 0.68, 1.85), 0x743721)
    for d: Float in [-1, 1] {
      for k: Float in [-1, 1] {
        let hub = p + V3(d * 0.69, -0.43, k * 0.61)
        rod(hub, hub + V3(d * 0.12, 0, 0), 0.334, 0.334, 0x22203a, 9)
        rod(hub, hub + V3(d * 0.15, 0, 0), 0.136, 0.136, 0xdf973e, 7)
        box(p + V3(d * 0.65, 0.01, k * 0.81), V3(0.103, 0.79, 0.1), 0x302f43)
      }
      box(p + up * (0.323 * d), V3(1.46, 0.112, 1.99), 0xc87639)
    }
    for j in 0..<7 {
      let x = V3(sin(Float(j) * 2.3) * 0.33, 0.38, Float(j - 3) * 0.22)
      gem(p + x, V3(0.42, rng.range(0.31, 0.68), 0.4), j % 2 == 0 ? o.color : o.rock, 0.58, 5)
    }
  }
  mutating func drift(_ g: Arena) {
    let i = World.index(g.pos)
    let o = Ore(rawValue: i % 3)!
    let v = g.pos - World.gallery(i)
    let z = dot(v, World.axis(i))
    guard z > 13, z < 48, abs(dot(v, World.lateral(i))) < 9 else { return }
    pose(xyz(World.gallery(i)), pi + Float(i) * pi / 3)
    let time = g.t
    for j in 0..<74 {
      let f = Float(j)
      let x = sin(11.4 * f) * 3.51 + sin(f + time * 1.37) * 0.25
      let y = (time * (o == .ember ? 2 : 0.81) + f * 2.711).truncatingRemainder(dividingBy: 7.25)
      let p = V3(x, o == .glacier ? 7.5 - y : y, -31 + 10 * sin(f * 4.39))
      let size: Float = 0.023 + 0.019 * sin(time * 3 + f)
      gem(
        p, V3(size, o == .ember ? size * 3 : size, size), o == .glacier ? 0xfaffff : o.color, 1.14,
        4)
    }
    pose()
  }
}
