import AppKit

typealias Pt = CGPoint
typealias Rect = CGRect
typealias D = CGFloat
let ink = 0x12182e
let cream = 0xfff4d8
let gold = 0xffcd66
let ivory = 0xfffcf1
let mist = 0xb5c5dc
let heavy = "AvenirNext-Heavy"
let bold = "AvenirNext-Bold"
let medium = "AvenirNext-DemiBold"
let titleFont = "AvenirNext-HeavyItalic"
func ns(_ hex: Int, _ alpha: D = 1) -> NSColor {
  NSColor(
    srgbRed: D(hex >> 16 & 255) / 255, green: D(hex >> 8 & 255) / 255, blue: D(hex & 255) / 255,
    alpha: alpha)
}
func image(_ w: Int, _ h: Int, _ f: (CGContext) -> Void) -> CGImage {
  let c = CGContext(
    data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
    space: CGColorSpace(name: CGColorSpace.sRGB)!,
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(cgContext: c, flipped: false)
  f(c)
  NSGraphicsContext.restoreGraphicsState()
  return c.makeImage()!
}
func png(_ img: CGImage, _ path: String) {
  let rep = NSBitmapImageRep(cgImage: img)
  try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}
struct Canvas {
  let c: CGContext
  // The HUD is rendered on the main thread. Cache frequently reused text and
  // measurements, including both languages. Animated labels bypass the cache.
  private struct LabelKey: Hashable {
    let text, font: String
    let size: D
    let color: Int
  }
  private static var labels = [LabelKey: (NSAttributedString, CGSize)]()
  static func label(
    _ text: String, _ size: D, _ color: Int, _ font: String, _ alpha: D = 1, _ kern: D = 0
  ) -> (NSAttributedString, CGSize) {
    let key = LabelKey(text: text, font: font, size: size, color: color)
    let cache = alpha == 1 && kern == 0 && text.count < 100
    if cache, let hit = labels[key] { return hit }
    let value = NSAttributedString(
      string: text,
      attributes: [
        .font: NSFont(name: font, size: size) ?? NSFont.boldSystemFont(ofSize: size),
        .foregroundColor: ns(color, alpha), .kern: kern,
      ])
    let result = (value, value.size())
    if cache {
      if labels.count >= 2048 { labels.removeAll(keepingCapacity: true) }
      labels[key] = result
    }
    return result
  }
  func local(_ x: D, _ y: D, _ scale: D = 1, _ angle: D = 0, _ draw: () -> Void) {
    c.saveGState()
    c.translateBy(x: x, y: y)
    c.scaleBy(x: scale, y: scale)
    c.rotate(by: angle)
    draw()
    c.restoreGState()
  }
  func text(
    _ s: String, _ x: D, _ y: D, _ size: D, _ color: Int = ivory, _ font: String = bold,
    _ align: D = 0.5, _ alpha: D = 1, _ kern: D = 0
  ) {
    let (str, measure) = Self.label(s, size, color, font, alpha, kern)
    local(x, y) {
      c.scaleBy(x: 1, y: -1)
      str.draw(at: Pt(x: -align * measure.width, y: -measure.height * 0.5))
    }
  }
  func rect(_ x: D, _ y: D, _ w: D, _ h: D, _ col: Int, _ r: D = 0, _ alpha: D = 1, _ border: D = 0)
  {
    let path = CGPath(
      roundedRect: Rect(x: x, y: y, width: w, height: h), cornerWidth: r, cornerHeight: r,
      transform: nil)
    c.addPath(path)
    if border > 0 {
      c.setStrokeColor(ns(col, alpha).cgColor)
      c.setLineWidth(border)
      c.strokePath()
    } else {
      c.setFillColor(ns(col, alpha).cgColor)
      c.fillPath()
    }
  }
  func gradient(_ bounds: Rect, _ colors: [Int], _ opacity: [D] = []) {
    let array = colors.enumerated().map {
      ns($0.element, opacity.isEmpty ? 1 : opacity[$0.offset]).cgColor
    }
    let g = CGGradient(
      colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: array as CFArray, locations: nil)!
    c.saveGState()
    c.clip(to: bounds)
    c.drawLinearGradient(
      g, start: Pt(x: 0, y: bounds.minY), end: Pt(x: 0, y: bounds.maxY), options: [])
    c.restoreGState()
  }
  func glow(_ x: D, _ y: D, _ radius: D, _ col: Int, _ alpha: D = 0.6) {
    let g = CGGradient(
      colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
      colors: [ns(col, alpha).cgColor, ns(col, 0).cgColor] as CFArray, locations: nil)!
    let p = Pt(x: x, y: y)
    c.drawRadialGradient(
      g, startCenter: p, startRadius: 0, endCenter: p, endRadius: radius, options: [])
  }
  func line(_ points: [D], _ col: Int, _ width: D = 2, _ alpha: D = 1, _ fill: Bool = false) {
    c.beginPath()
    c.move(to: Pt(x: points[0], y: points[1]))
    for i in stride(from: 2, to: points.count, by: 2) {
      c.addLine(to: Pt(x: points[i], y: points[i + 1]))
    }
    if fill {
      c.setFillColor(ns(col, alpha).cgColor)
      c.closePath()
      c.fillPath()
    } else {
      c.setStrokeColor(ns(col, alpha).cgColor)
      c.setLineWidth(width)
      c.strokePath()
    }
  }
  func poly(_ pts: [D], _ col: Int, _ alpha: D = 1) { line(pts, col, 1, alpha, true) }
  func circle(_ x: D, _ y: D, _ r: D, _ col: Int, _ stroke: D = 0, _ alpha: D = 1, _ part: D = 1) {
    c.beginPath()
    c.addArc(
      center: Pt(x: x, y: y), radius: r, startAngle: -.pi / 2, endAngle: -.pi / 2 + part * 2 * .pi,
      clockwise: false)
    if stroke > 0 {
      c.setStrokeColor(ns(col, alpha).cgColor)
      c.setLineWidth(stroke)
      c.strokePath()
    } else {
      c.setFillColor(ns(col, alpha).cgColor)
      c.fillPath()
    }
  }
  func star(_ x: D, _ y: D, _ r: D, _ col: Int, _ alpha: D = 1) {
    let a = r * 0.22
    poly(
      [
        x, y - r, x + a, y - a, x + r * 0.78, y, x + a, y + a, x, y + r, x - a, y + a, x - r * 0.78,
        y, x - a, y - a,
      ], col, alpha)
  }
  func diamond(_ x: D, _ y: D, _ r: D, _ col: Int, _ alpha: D = 1) {
    poly([x - r, y, x, y - r, x + r, y, x, y + r], col, alpha)
  }
  func coin(_ x: D, _ y: D, _ radius: D = 12) {
    local(x, y, radius / 16) {
      circle(0, 1, 16, 0xb9591c)
      circle(0, 0, 15.6, 0xffe68f)
      circle(0, 0, 12.8, 0xf5941d)
      circle(0, 0, 11.7, 0xffbd2f)
      diamond(0, 0, 8, 0xe9841d)
      diamond(0, -1, 6.4, 0xffec90)
      star(-9, -10, 5.7, ivory)
    }
  }
  func foxMask(_ x: D, _ y: D, _ size: D) {
    local(x, y, size / 100) {
      poly(
        [
          -89, -89, -27, -53, 0, -57, 27, -53, 89, -89, 75, -4, 89, 24, 35, 61, 0, 80, -35, 61, -89,
          24, -75, -4,
        ], cream)
      poly([0, -57, 27, -53, 89, -89, 75, -4, 89, 24, 35, 61, 0, 80], 0xf3d3ac)
      let red = 0xda3425
      for d: D in [-1, 1] {
        c.saveGState()
        c.scaleBy(x: d, y: 1)
        poly([76, -69, 50, -41, 69, -21], red)
        poly([12, 15, 61, -9, 47, 15, 22, 22], ink)
        poly([58, -6, 70, -17, 48, 7], ink)
        poly([34, 33, 78, 12, 60, 32], red)
        poly([19, 47, 50, 39, 39, 49], red)
        poly([12, -17, 50, -33, 27, -15], red)
        c.restoreGState()
      }
      poly([0, -47, -12, -24, 0, -8, 12, -24], red)
      poly([-13, 42, 0, 40, 13, 42, 0, 53], ink)
      line([-13, 59, 0, 55, 13, 59], ink, 3)
    }
  }
  func sigil(_ p: Power, _ x: D, _ y: D, _ radius: D, _ col: Int) {
    local(x, y, radius / 25) {
      c.setLineCap(.round)
      c.setLineJoin(.round)
      switch p {
      case .chrono:
        circle(0, 0, 20, col, 3)
        line([0, -15, 0, 0, 12, 6], col, 4)
        diamond(0, 0, 5, col)
      case .aurora:
        for j in -2...2 {
          let x = D(j) * 9
          line([x, -16 + abs(x) * 0.43, x, 19 - abs(x) * 0.6], col, 4)
        }
      case .magma:
        poly([-24, 18, -7, -9, 6, -9, 24, 18, 6, 9, 1, -1, -4, 9], col)
        star(0, -18, 7, col)
      case .blood:
        poly([0, -25, 16, 2, 16, 11, 10, 20, 0, 24, -10, 20, -16, 11, -16, 2], col)
        line([-10, 6, -8, 12, -4, 15], ivory, 3)
      case .dune:
        for j in 0..<3 { local(0, D(j) * 12 - 10) { poly([-24, 5, 7, -7, 24, 5, 6, 0], col) } }
      case .prism:
        for d: D in [-1, 0, 1] {
          local(d * 12, abs(d) * 6, 1, d * 0.34) { poly([0, -24, 6, -6, 0, 20, -6, -6], col) }
        }
      case .gravity:
        circle(0, 0, 9, col)
        circle(0, 0, 18, col, 3)
        circle(-12, -13, 6, col)
      case .raven:
        for d: D in [-1, 1] { poly([0, 1, d * 24, -21, d * 20, 2, d * 8, 8, 0, 23], col) }
      case .wyrm:
        poly(
          [-21, 18, -11, -3, -18, -23, 2, -13, 11, -22, 11, -7, 24, 9, 4, 13, 0, 5, -10, 23], col)
        diamond(5, -3, 3, ink)
      case .wind:
        for i in 0..<3 {
          local(0, 0, 1, D(i) * 2.094) {
            poly([-16, -14, -4, -23, 12, -22, 23, -9, 8, -14, -5, -10, -8, 4, -3, 11, -15, 5], col)
          }
        }
      case .fire:
        poly(
          [
            0, -26, 14, -10, 19, -15, 21, 5, 15, 17, 4, 24, 10, 10, 2, 0, 3, 8, -5, 13, -3, 24, -16,
            16, -21, 4, -17, -12, -12, -5, -4, -12,
          ], col)
      case .frost:
        for i in 0..<6 {
          local(0, 0, 1, D(i) * (.pi / 3)) {
            line([0, 0, 0, -24], col, 4)
            line([-7, -17, 0, -10, 7, -17], col, 3.2)
          }
        }
      case .thunder: poly([7, -25, -19, 3, -3, 3, -11, 25, 20, -6, 4, -6, 16, -25], col)
      case .void:
        circle(0, 0, 16, col, 5)
        diamond(0, 0, 7, col)
        for i in 0..<3 {
          local(0, 0, 1, D(i) * 2.094) { poly([0, -26, 22, -9, 6, -15, -15, -6], col) }
        }
      case .aether:
        circle(0, 0, 17, col, 2.6)
        star(0, 0, 26, col)
        for d: D in [-1, 1] { star(19 * d, -15, 6, col) }
      case .nature:
        poly(
          [-18, 15, -21, -7, -12, -17, 19, -24, 21, 0, 12, 14, -6, 19, -12, 15, 12, -12, -18, 15],
          col)
        line([-18, 22, -6, 6], col, 4)
      case .tide:
        for k in -1...1 {
          let y = D(k * 12)
          line([-21, y, -11, y - 6, 0, y, 11, y + 5, 21, y], col, 5)
        }
      case .stone:
        poly(
          [-21, 12, -14, -13, 7, -22, 22, 3, 11, 19, -7, 19, 0, 9, 10, 3, -2, -10, 1, 3, -11, 15],
          col)
      case .sun:
        circle(0, 0, 11, col)
        for i in 0..<8 {
          local(0, 0, 1, D(i) * (.pi / 4)) { poly([-4, -14, 0, -26, 4, -14], col) }
        }
      }
    }
  }
  func crystal(_ p: Power?, _ x: D, _ y: D, _ radius: D, _ angle: D = 0) {
    let color = p?.shade ?? 0x74e5ff
    glow(x, y, radius * 1.7, color, 0.45)
    local(x, y, radius / 100, angle) {
      let outline: [D] = [0, -105, 66, -48, 66, 36, 0, 105, -66, 36, -66, -48]
      poly(outline, color)
      poly([-66, -48, 0, -105, -31, -40], ivory, 0.74)
      poly([-31, -40, 0, -105, 39, -39], ivory, 0.31)
      poly([39, -39, 66, -48, 66, 36, 37, 33], ink, 0.33)
      poly([-66, -48, -31, -40, -37, 33, -66, 36], ivory, 0.28)
      poly([-66, 36, 0, 105, -37, 33], ink, 0.32)
      poly([-37, 33, 0, 105, 0, 45], ivory, 0.44)
      poly([0, 45, 0, 105, 37, 33, 66, 36], ink, 0.44)
      poly([-31, -40, 0, -55, 39, -39, 40, 26, 0, 51, -40, 26], ink, 0.56)
      line(outline + [0, -105], ivory, 1.9, 0.73)
      if let p {
        sigil(p, 0, -2, 32, ivory)
      } else {
        star(0, -1, 35, ivory)
        star(21, -25, 10, ivory)
      }
      star(60, -44, 17, ivory)
      star(-60, 34, 8, ivory)
    }
  }
}
