import Foundation
import simd

extension Domain {
  // The old coast has mean square radius R². A radial outline encloses π times
  // that mean. Normalize the four harmonics to preserve exactly 10 × πR².
  static let coastRadii: [Float] = [628.4611, 554.3025, 607.2491]
  static let segments = 432
  func rim(_ p: V2) -> Float {
    let a = yaw(p) + Float(i) * 1.27
    let r = 1 + 0.128 * cos(a * 3 + 1.3) + 0.085 * sin(a * 5 - 0.5)
    return Self.coastRadii[i] * (r + 0.045 * cos(a * 8 + 0.7) + 0.029 * sin(a * 13))
  }
  static let shorelines = Domain.allCases.map { d in
    (0..<segments).map { k -> V2 in
      let u = dir(tau * Float(k) / Float(segments))
      return u * d.rim(u)
    }
  }
  // Distance offshore must be to the nearest beach, even when rounding a cape.
  func nearestBeach(_ p: V2) -> V2 {
    let points = Self.shorelines[i]
    var a = points.last!
    var best = a
    var distance = Float.infinity
    for b in points {
      let edge = b - a
      let q = a + edge * clamp(dot(p - a, edge) / length_squared(edge), 0, 1)
      let gap = length_squared(p - q)
      if gap < distance {
        distance = gap
        best = q
      }
      a = b
    }
    return best
  }
  static let haven = V2(-290, -278)
  static let volcano = Summit(position: V2(250, 261), radius: 113, altitude: 86)
  static let needle = Summit(position: V2(44, -333), radius: 82, altitude: 69)
  // Keep this height function in sync with the dynamic vertex shaders.
  func highlandHeight(_ p: V2, _ base: Float, _ r: Float) -> Float {
    if r < 211 { return base }
    let shore = rim(p) - r
    if shore <= 0 { return 0 }
    let v = p - Self.haven
    let a = length(v)
    let plateau = 46 * (1 - easeStroke((a - 32) / 138))
    let saddle = 1 - easeStroke((abs(v.y) - 11) / 43)
    let wall = 1 - easeStroke(abs(a - 87) / 50)
    let range =
      wall * (1 - saddle * easeStroke(v.x / 48))
      * (61 + 13 * sin(0.077 * v.x) + 12 * cos(0.119 * v.y))
    let rolling = 8 + 4 * sin(p.x * 0.025) * cos(p.y * 0.034) + 2 * cos(r * 0.073)
    var h = rolling + Self.volcano.height(p) + Self.needle.height(p)
    h += (plateau + range - rolling) * easeStroke((177 - a) / 33)
    let edge = 0.17 * min(shore, 26)
    let height = base + (h - base) * easeStroke((r - 211) / 50)
    return shaped(p, edge + (height - edge) * easeStroke((shore - 15) / 64))
  }
  var havenName: String {
    [
      tr("Satul Senka", "Senka Village"), tr("Satul Ayu", "Ayu Village"),
      tr("Satul Solis", "Solis Village"),
    ][i]
  }
  var trails: [[V2]] {
    [
      [stations[0], V2(-101, -208), V2(-141, -253), V2(-184, -278), V2(-218, -278), Self.haven],
      [
        V2(-141, -253), V2(-49, -262), V2(44, -280), V2(133, -251), V2(229, -218), V2(303, -118),
        V2(328, 0),
      ],
      [
        V2(328, 0), V2(316, 140), V2(235, 195), V2(151, 253), V2(44, 296), V2(-110, 280),
        V2(-210, 218), V2(-282, 122), V2(-307, 0), V2(-229, -126), V2(-141, -253),
      ],
      [stations[1], V2(220, -121), V2(303, -118)],
      [stations[2], V2(44, 296)],
      [V2(328, 0), V2(rim(V2(1, 0)) - 15, 0)],
    ]
  }
}

struct Passage {
  static let limit: Float = 1000
  var offshore: Float = 0
  var beach = V2.zero
  var stroke: Float = 0
  var dip: Float = 0
}

extension Arena {
  var swimming: Bool { surface && voyage.offshore > 0 && !flight && bodyLift <= 0.05 }
  func coastalMove(_ candidate: V2) -> V2 {
    let r = length(candidate)
    if r < 207 { return dragon.airborne ? candidate : land.limit(candidate) }
    return passWards(candidate)
  }
  func seaTick(_ dt: Float) {
    guard surface else {
      voyage = Passage()
      return
    }
    if length_squared(pos) > 350 * 350 && length(pos) > land.rim(pos) {
      let coast = land.nearestBeach(pos)
      voyage.offshore = length(pos - coast)
      voyage.beach = unit(coast) * (land.rim(coast) - 8)
      if voyage.offshore >= Passage.limit {
        let home = voyage.beach
        resetDragon()
        motion = Traversal()
        dash = 0
        playerVelocity = .zero
        pos = home
        facing = yaw(-home)
        cam = facing
        voyage = Passage()
        safe = max(3, safe)
        sound(.reveal)
        say(tr("Curentul te-a adus la mal", "The tide carried you back to shore"))
        return
      }
    } else {
      voyage.offshore = 0
    }
    if swimming { motion.slide = 0 }
    let blend: Float = swimming ? min(1, voyage.offshore / 2) : 0
    voyage.dip += (blend - voyage.dip) * (1 - exp(-dt * 12))
    if blend == 0 && voyage.dip < 0.003 { voyage.dip = 0 }
    if voyage.dip > 0 { voyage.stroke += dt * (2.6 + min(6, length(playerVelocity) * 0.65)) }
  }
}
