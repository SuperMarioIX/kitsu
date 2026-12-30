import AppKit

@main
struct WindowsAssets {
  static func main() throws {
    let dir = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
    _ = NSApplication.shared
    let audio = Audio()
    for fx in SoundFX.allCases {
      try audio.effect(fx).write(to: dir.appendingPathComponent("fx\(fx.rawValue).wav"))
    }
    for (i, map) in (Canvas.maps + [Canvas.island]).enumerated() {
      let w = map.width
      var pixels = Data(count: w * w * 4)
      pixels.withUnsafeMutableBytes { raw in
        let c = CGContext(
          data: raw.baseAddress, width: w, height: w, bitsPerComponent: 8,
          bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
          bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue
            | CGBitmapInfo.byteOrder32Little.rawValue)!
        c.translateBy(x: 0, y: CGFloat(w))
        c.scaleBy(x: 1, y: -1)
        c.draw(map, in: CGRect(x: 0, y: 0, width: w, height: w))
      }
      try pixels.write(to: dir.appendingPathComponent("map\(i).bgra"))
    }
  }
}
