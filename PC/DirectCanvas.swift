import Foundation
import KitsuNative

// Keep the same point coordinates and layout as the original HUD.
// Direct2D starts at the upper left, so the host begins with a vertical flip.
struct CGPath {
  let roundedRect: Rect, cornerWidth, cornerHeight: D
  let transform: Int?
}
final class CGContext {
  enum Join { case round }
  var path = Rect.zero
  var radius: D = 0
  func setLineCap(_ cap: Join) {}
  func setLineJoin(_ join: Join) {}
  func saveGState() { hudSave() }
  func restoreGState() { hudRestore() }
  func translateBy(x: D, y: D) { hudTransform(x, y, 1, 1, 0) }
  func scaleBy(x: D, y: D) { hudTransform(0, 0, x, y, 0) }
  func rotate(by a: D) { hudTransform(0, 0, 1, 1, a) }
  func addEllipse(in box: Rect) {
    path = box
    radius = box.width / 2
  }
  func addPath(_ p: CGPath) {
    path = p.roundedRect
    radius = p.cornerWidth
  }
  func clip() { hudClip(path.minX, path.minY, path.width, path.height, radius) }
  func clip(to r: Rect) { hudClip(r.minX, r.minY, r.width, r.height, 0) }
  func draw(_ i: Int, in box: Rect) {
    hudBitmap(Int32(i), box.minX, box.minY, box.width, box.height)
  }
}
struct Canvas {
  let c: CGContext
  static let maps = [0, 1, 2]
  static let island = 3
  static func fontID(_ name: String) -> Int32 {
    name == medium ? 0 : name == bold ? 1 : name == heavy ? 2 : 3
  }
  static func label(_ text: String, _ size: D, _ color: Int, _ font: String) -> (String, PanelSize)
  {
    let w = hudText(text, 0, 0, size, fontID(font), Int32(color), 0, 1, 0, 1)
    return (text, PanelSize(width: w, height: size))
  }
  func local(_ x: D, _ y: D, _ scale: D = 1, _ angle: D = 0, _ draw: () -> Void) {
    hudSave()
    hudTransform(x, y, scale, scale, angle)
    draw()
    hudRestore()
  }
  func text(
    _ s: String, _ x: D, _ y: D, _ size: D, _ color: Int = ivory, _ font: String = bold,
    _ align: D = 0.5, _ alpha: D = 1, _ kern: D = 0
  ) {
    hudText(s, x, y, size, Self.fontID(font), Int32(color), align, alpha, kern, 0)
  }
  func rect(_ x: D, _ y: D, _ w: D, _ h: D, _ col: Int, _ r: D = 0, _ alpha: D = 1, _ border: D = 0)
  {
    hudRect(x, y, w, h, r, Int32(col), alpha, border)
  }
  func gradient(_ r: Rect, _ colors: [Int], _ opacity: [D] = []) {
    let alpha =
      opacity.isEmpty ? [Double](repeating: 1, count: colors.count) : opacity.map { Double($0) }
    precondition(alpha.count == colors.count)
    hudGradient(
      r.minX, r.minY, r.width, r.height, colors.map(Int32.init), alpha, Int32(colors.count))
  }
  func glow(_ x: D, _ y: D, _ radius: D, _ col: Int, _ alpha: D = 0.6) {
    hudGlow(x, y, radius, Int32(col), alpha)
  }
  func line(_ pts: [D], _ col: Int, _ width: D = 2, _ alpha: D = 1, _ fill: Bool = false) {
    if pts.count >= 4 {
      hudPath(pts.map { Double($0) }, Int32(pts.count / 2), Int32(col), alpha, fill ? 0 : width)
    }
  }
  func poly(_ pts: [D], _ col: Int, _ alpha: D = 1) { line(pts, col, 1, alpha, true) }
  func circle(_ x: D, _ y: D, _ r: D, _ col: Int, _ stroke: D = 0, _ alpha: D = 1, _ part: D = 1) {
    hudCircle(x, y, r, Int32(col), alpha, stroke, part)
  }
}

typealias D = Double
struct Pt { var x, y: D }
struct PanelSize { var width, height: D }
struct Rect {
  var x, y, width, height: D
  static let zero = Rect(x: 0, y: 0, width: 0, height: 0)
  var size: PanelSize { PanelSize(width: width, height: height) }
  var minX: D { x }
  var minY: D { y }
  var midX: D { x + width / 2 }
  var midY: D { y + height / 2 }
  var maxX: D { x + width }
  var maxY: D { y + height }
  func contains(_ p: Pt) -> Bool { p.x >= x && p.x < maxX && p.y >= y && p.y < maxY }
  func offsetBy(dx: D, dy: D) -> Rect { Rect(x: x + dx, y: y + dy, width: width, height: height) }
}
