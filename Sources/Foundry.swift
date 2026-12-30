import AppKit

extension Canvas {
  func oreSymbol(_ o: Ore, _ x: D, _ y: D, _ r: D) {
    local(x, y, r / 10) {
      poly([-9, -3, -4, -9, 5, -9, 10, -3, 0, 10], o.rock)
      poly([0, 10, -5, -3, 4, -3], o.color)
      poly([-9, -3, -4, -9, 5, -9, 10, -3], o.color)
      poly([-5, -3, 0, -9, 4, -3], ivory)
      line([-9, -3, 0, 10, 10, -3], cream, 0.7)
    }
  }
  func relicBlade(_ w: Weapon) {
    let tint = w.hue
    let iron = 0x353655
    glow(0, -18, 146, tint, 0.24)
    if w == .fists {
      for d: D in [-1, 1] {
        local(59 * d, 9 * d, 0.89, d * 0.15) {
          for j in 0...2 {
            let v = D(j) * 26
            poly([-38, v, 38, v, 50, v + 36, 0, v + 56, -50, v + 36], iron)
            line([-47, v + 34, 0, v + 48, 47, v + 34], j == 2 ? gold : tint, 6)
          }
          for j in 0..<4 {
            let x = D(j) * 24 - 36
            let y = abs(x) / 2 - 84
            rect(x - 12, y, 23, 66, iron, 7)
            rect(x - 10, y + 5, 19, 23, tint, 6)
            rect(x - 7, y + 7, 13, 9, cream, 3)
          }
          poly([-52, -35, -29, -49, 32, -49, 53, -30, 42, 4, 0, 29, -42, 4], gold)
          poly([-46, -32, 0, -55, 46, -32, 39, -1, 0, 22, -39, -1], iron)
          diamond(0, -19, 29, tint)
          star(0, -19, 16, ivory)
        }
      }
      return
    }
    rect(-10, -71, 20, 207, iron, 5)
    for k in 0..<6 { line([-7, 58 + D(k) * 12, 7, 65 + D(k) * 12], gold, 5) }
    diamond(0, 136, 17, gold)
    diamond(0, 136, 10, tint)
    if w == .brand {
      poly([-33, 31, -45, -86, 0, -161, 45, -86, 33, 31], cream)
      poly([-23, 35, -33, -84, 0, -154, 33, -84, 23, 35], tint)
      poly([-20, 31, -26, -75, 0, -121, 26, -75, 20, 31], iron)
      poly([0, 24, -9, -63, 0, -112, 9, -63], tint)
      for d: D in [-1, 1] {
        poly([0, 20, 51 * d, 4, 81 * d, -24, 66 * d, 29, 0, 53], gold)
        poly([0, 20, 51 * d, 4, 81 * d, -24, 57 * d, 19], cream)
        diamond(d * 29, -63, 9, ivory)
      }
      diamond(0, 26, 31, ink)
      diamond(0, 26, 21, tint)
      star(0, 26, 12, ivory)
    } else {
      for d: D in [-1, 1] {
        local(0, -42) {
          c.scaleBy(x: d, y: 1)
          poly([0, -27, 52, -52, 67, -98, 121, -37, 130, 29, 106, 73, 57, 98, 70, 41, 0, 23], tint)
          poly([0, -27, 56, -48, 67, -98, 96, -25, 100, 32, 57, 98, 60, 43, 0, 23], cream)
          poly([0, -23, 48, -43, 67, -87, 88, -28, 90, 20, 57, 84, 52, 35, 0, 19], iron)
          line([12, -7, 62, -43, 74, -6, 62, 23, 12, 9], tint, 6)
          diamond(53, -7, 12, gold)
        }
      }
      diamond(0, -43, 54, gold)
      diamond(0, -43, 43, iron)
      star(0, -43, 28, tint)
    }
  }
}
extension HUD {
  func mineralBar(_ x: D, _ y: D, _ width: D) {
    let span = width / 3
    for o in Ore.allCases {
      let u = x - width / 2 + span * D(o.i)
      a.rect(u + 3, y - 17, span - 6, 34, ink, 10, 0.95)
      a.oreSymbol(o, u + 23, y, 11)
      a.text(o.title, u + 42, y, 15, o.color, heavy, 0)
      a.fit(String(g.profile.stock[o.i]), u + span - 16, y, 38, 16, cream, heavy, 1)
    }
  }
  func temper(_ w: Weapon) {
    let p = 1 - D(g.forgeFlash) / 1.32
    let phase = (p * 3).truncatingRemainder(dividingBy: 1)
    let bang = max(0, 1 - abs(phase - 0.52) * 4)
    a.local(0, 40) {
      a.poly([-61, 18, 50, 18, 40, 71, 76, 102, -76, 102, -40, 71], 0x55526d)
      a.poly([-139, -20, 133, -20, 107, 12, 65, 24, -72, 25, -116, 8], 0x83879d)
      a.rect(-77, -32, 154, 13, w.hue, 5)
      a.glow(0, -29, 161, w.hue, bang)
      a.local(106, -43, 1, 1.2 * pow(cos(phase * D.pi), 2)) {
        a.rect(-103, -18, 132, 14, 0xad5533, 4)
        a.rect(-133, -58, 62, 66, 0x43445b, 7)
        a.rect(-126, -54, 48, 59, 0xa1a5bd, 5)
        a.rect(-116, -58, 26, 66, gold, 3)
      }
      if phase > 0.44 {
        for j in 0..<22 {
          let theta = D(j) * 2.4
          let u = (phase - 0.44) * D(165 + j * 6)
          let v = abs(sin(theta)) * u
          a.star(cos(theta) * u, -33 - v, 6 - 5 * phase, j % 2 == 0 ? gold : w.hue)
        }
      }
    }
  }
}
