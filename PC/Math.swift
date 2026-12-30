import Foundation

// Swift SIMD vectors are portable. Supply the Apple simd operations used by Kitsu.
func dot<T: SIMD>(_ a: T, _ b: T) -> Float where T.Scalar == Float { (a * b).sum() }
func length_squared<T: SIMD>(_ a: T) -> Float where T.Scalar == Float { dot(a, a) }
func length<T: SIMD>(_ a: T) -> Float where T.Scalar == Float { sqrt(length_squared(a)) }
func normalize<T: SIMD>(_ a: T) -> T where T.Scalar == Float { a / max(length(a), 1e-12) }
func abs(_ a: V3) -> V3 { V3(abs(a.x), abs(a.y), abs(a.z)) }
func simd_max(_ a: V3, _ b: V3) -> V3 { a.replacing(with: b, where: b .> a) }
func mix(_ a: V3, _ b: V3, t: V3) -> V3 { a + (b - a) * t }
func cross(_ a: V3, _ b: V3) -> V3 {
  V3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
}
struct simd_float4x4 {
  var columns: (V4, V4, V4, V4)
  init(_ a: V4, _ b: V4, _ c: V4, _ d: V4) { columns = (a, b, c, d) }
  init(_ x: Float) { self.init(V4(x, 0, 0, 0), V4(0, x, 0, 0), V4(0, 0, x, 0), V4(0, 0, 0, x)) }
  var transpose: M4 {
    let (a, b, c, d) = columns
    func row(_ i: Int) -> V4 { V4(a[i], b[i], c[i], d[i]) }
    return M4(row(0), row(1), row(2), row(3))
  }
  static func * (m: M4, v: V4) -> V4 {
    let (a, b, c, d) = m.columns
    return (a * v.x + b * v.y) + (c * v.z + d * v.w)
  }
  static func * (m: M4, n: M4) -> M4 {
    let (a, b, c, d) = n.columns
    return M4(m * a, m * b, m * c, m * d)
  }
}
struct simd_quatf {
  var axis: V3
  var cosine, sine: Float
  init(angle: Float, axis: V3) {
    self.axis = normalize(axis)
    cosine = cos(angle)
    sine = sin(angle)
  }
  init(from a: V3, to b: V3) {
    let n = normalize(b)
    let k = cross(a, n)
    cosine = dot(a, n)
    sine = length(k)
    axis = sine > 1e-6 ? k / sine : normalize(cross(a, abs(a.y) < 0.9 ? up : V3(1, 0, 0)))
  }
  func act(_ v: V3) -> V3 {
    v * cosine + cross(axis, v) * sine + axis * (dot(axis, v) * (1 - cosine))
  }
}
