import Foundation
import simd

extension Mesh {
  // Place wind-blown seed heads in clumps, keeping the court and main lanes clear.
  mutating func meadow(_ domain: Domain) {
    var rng = Random(7419 + UInt64(domain.i))
    let colors = [
      [0x9cb652, 0xe3a744, 0x7da49d, 0x36a777, 0xc76a43, 0x86578e],
      [0x398e94, 0xe2899f, 0x66b397, 0x36ab93, 0xae83b1, 0x42a6a5],
      [0xd48343, 0xdc9842, 0x8b4335, 0x7b5736, 0xffb347, 0x973d52],
    ][domain.i]
    let number = detailed ? 3900 : 1700
    material = 2
    for _ in 0..<number {
      let v = dir(rng.range(0, tau))
      let p = v * rng.range(18, domain.oldRim(v) - 6)
      if domain == .kitsu && (0..<3).contains(where: { abs(dot(p, World.lateral($0))) < 2.8 }) {
        continue
      }
      if domain.elevation(p) > 13 { continue }
      let col = colors[domain.region(p)]
      let height = rng.range(0.16, 0.52)
      for j in 0..<(detailed ? 8 : 4) {
        let axis = xyz(dir(rng.range(0, tau)))
        let x = xyz(p, -0.135) + axis * rng.range(0.03, 0.58)
        let side = cross(axis, up) * 0.064
        let tip = x + axis * 0.19 + up * height * rng.range(0.6, 1.26)
        tri(x - side, x + side, tip, col, 0.07)
        if detailed && j == 0 {
          let bloom = domain == .kitsu ? 0xffcf89 : domain.color
          tri(tip - side, tip + side, tip + up * 0.096 + axis * 0.07, bloom, 0.41)
        }
      }
    }
    material = 0
  }

  // Each drifting leaf is tied to a world cell so walking or turning the camera
  // does not drag the particles along with the hero.
  mutating func airbornePetals(_ g: Arena) {
    guard g.surface else { return }
    let position = g.pos
    let t = g.t
    let land = g.land
    let x = Int(floor(position.x / 6))
    let z = Int(floor(position.y / 6))
    let solar = land == .solar
    let dusk = g.opts.sky == 2 || (g.opts.sky == 3 && cos(t * pi / 180) < -0.7)
    let glow: Float = dusk || solar ? 1.39 : 0.45
    let color = dusk ? 0xa3f8ff : solar ? 0xff9224 : land == .coral ? 0xffabeb : 0xff8b37
    pose()
    for j in (z - 4)...(z + 4) {
      for i in (x - 4)...(x + 4) {
        var rng = Random(UInt64((i + 1024) * 7937 + (j + 1024) * 173))
        let phase = rng.range(0, tau)
        let speed = rng.range(0.26, 0.65)
        let h = (rng.range(0, 12) + t * speed).truncatingRemainder(dividingBy: 12)
        let v = V2(Float(i) * 6 + rng.range(0, 6), Float(j) * 6 + rng.range(0, 6))
        let p = v + dir(phase + t * speed) * 1.32
        let distance = length(p - position)
        if distance > 21 || distance < 2 { continue }
        let fade = min(1, h, 12 - h, (21 - distance) * 0.32)
        let point = xyz(p, (solar ? h : 12 - h) + sin(t * 1.6 + phase) * 0.16)
        let r = fade * (dusk ? 0.058 : 0.09)
        let spin = phase + t * speed * 4
        let leaf = xyz(dir(spin), cos(spin) * 0.64) * r
        let across = xyz(dir(spin + pi / 2), 0.44) * r * 0.44
        let tail = point - leaf
        tri(point + leaf, tail, point + across, color, glow)
        tri(point + leaf, point - across, tail, solar ? 0xffce5c : 0xffdfa1, glow)
      }
    }
  }
}
