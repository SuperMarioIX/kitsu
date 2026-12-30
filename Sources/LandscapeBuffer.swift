import Metal
import simd

// Store triangles in neighboring cells in one shared buffer. Bounds are taken
// from the actual elevated vertices, including structures that cross a cell edge.
final class LandscapeBuffer {
  struct Cell {
    var lo = V3(repeating: Float.infinity), hi = V3(repeating: -Float.infinity)
    var start = 0, count = 0
  }
  let vertices: MTLBuffer
  let count: Int
  let cells: [Cell]

  init(_ mesh: Mesh, _ land: Domain?, device: MTLDevice, cave: Bool = false) {
    let points = mesh.vertices
    count = points.count
    let buffer = device.makeBuffer(
      length: count * MemoryLayout<Vertex>.stride, options: .storageModeShared)!
    let target = buffer.contents().bindMemory(to: Vertex.self, capacity: count)
    var buckets = [Cell](repeating: Cell(), count: 64 * 64)
    var slots = [Int]()
    slots.reserveCapacity(count / 3)
    func coord(_ value: Float) -> Int { min(63, max(0, Int(value / 26 + 32))) }
    for i in stride(from: 0, to: count, by: 3) {
      let center = (points[i].p + points[i + 1].p + points[i + 2].p) / 3
      let cell = coord(center.z) * 64 + coord(center.x)
      slots.append(cell)
      buckets[cell].count += 3
    }
    var offset = 0
    for i in buckets.indices {
      buckets[i].start = offset
      offset += buckets[i].count
    }
    var next = buckets.map(\.start)
    // Static vertices only need the terrain displacement once, including in the shadow pass.
    for (index, slot) in slots.enumerated() {
      var bounds = buckets[slot]
      for k in 0..<3 {
        var v = points[3 * index + k]
        let p = xz(v.p)
        if v.surface.w != 11 {
          v.p.y += cave ? Jade.height(p) : land?.elevation(p) ?? World.height(p)
        }
        bounds.lo = simd_min(bounds.lo, v.p)
        bounds.hi = simd_max(bounds.hi, v.p)
        target[next[slot] + k] = v
      }
      buckets[slot] = bounds
      next[slot] += 3
    }
    vertices = buffer
    cells = buckets.filter { $0.count > 0 }
    assert(offset == count && next == buckets.map { $0.start + $0.count })
  }

  // Clip-space plane tests for both Metal cameras (0 <= Z <= W).
  @discardableResult
  func draw(_ encoder: MTLRenderCommandEncoder, matrix: M4) -> Int {
    let (x, y, z, w) = matrix.transpose.columns
    let planes = [w + x, w - x, w + y, w - y, z, w - z]
    encoder.setVertexBuffer(vertices, offset: 0, index: 0)
    var start = 0
    var length = 0
    var submitted = 0
    for cell in cells {
      // Keep the bounds conservative for swaying foliage.
      let c = V4((cell.lo + cell.hi) * 0.5, 1)
      let r = V4((cell.hi - cell.lo) * 0.5 + V3(repeating: 0.35), 0)
      let culled = planes.contains { dot($0, c) + dot(abs($0), r) < 0 }
      if !culled {
        if length == 0 { start = cell.start }
        length += cell.count
      } else if length > 0 {
        encoder.drawPrimitives(type: .triangle, vertexStart: start, vertexCount: length)
        submitted += length
        length = 0
      }
    }
    if length > 0 {
      encoder.drawPrimitives(type: .triangle, vertexStart: start, vertexCount: length)
      submitted += length
    }
    return submitted
  }
}
