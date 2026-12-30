import Foundation
import simd

// Short-lived movement state. A save always starts on solid ground.
struct Traversal {
  static let dashDuration: Float = 0.245
  static let slideDuration: Float = 0.64
  var height: Float = 0, speedY: Float = 0, landing: Float = 0, buffered: Float = 0
  var slide: Float = 0, slideCooldown: Float = 0, slideSpeed: Float = 0
  var heading = V2.zero
  var launch: Float = 0
  var jumping: Bool { height > 0 || speedY > 0 }
  var tuck: Float { easeStroke(height / 1.2) }
  var crouch: Float {
    let age = Self.slideDuration - slide
    return easeStroke(age / 0.105) * easeStroke(slide / 0.17)
  }
  var compression: Float { sin(pi * clamp(landing / 0.24, 0, 1)) }
}

// Input pitch is independent of the terrain-following camera slope. A ridge
// passing under the dragon should never be interpreted as a climb command.
struct WingMotion {
  var target: Float = 0, pitch: Float = 0, bank: Float = 0, lastYaw: Float = 0
  var rate: Float = 0, phase: Float = 0, climb: Float = 0, dive: Float = 0
  var air: Float = 0
  var tilt: Float { climb * 0.38 - dive * 0.48 }
}

extension Arena {
  var bodyLift: Float { dragonLift + motion.height }
  var burstPose: Float {
    let u = clamp(dash / Traversal.dashDuration, 0, 1)
    return sin(pi * u)
  }
  var attackKey: UInt16 { opts.classicSpace == true ? 49 : 50 }
  var jumpKey: UInt16 { opts.classicSpace == true ? 50 : 49 }

  func startJump() {
    guard playing, !dragon.diving, dragon.rush <= 0 else { return }
    if flight {
      dragon.wings.target = 0
      dragon.wings.rate = 0
      dragon.desired = max(3, dragon.altitude)
      return
    }
    guard dragonLift == 0 else { return }
    if motion.jumping {
      // Only buffer a press just before landing. Holding the key never repeats.
      if motion.speedY < 0 && motion.height < 0.93 { motion.buffered = 0.14 }
      return
    }
    guard spendStamina(8) else { return }
    extraction = nil
    let launch = motion.slide > 0 || dash > 0
    if launch {
      playerVelocity = (dash > 0 ? dashVector : motion.heading) * 16
      motion.launch = 0.32
    }
    motion.slide = 0
    dash = 0
    motion.landing = 0
    motion.buffered = 0
    motion.speedY = launch ? 10.9 : 9.65
    sound(.dash)
  }

  func startSlide() {
    guard playing, !swimming, !motion.jumping, !flight, bodyLift == 0, !dragon.diving,
      dragon.rush <= 0,
      motion.slideCooldown <= 0, spendStamina(10)
    else { return }
    let move = walk()
    let direction = length_squared(move) > 0 ? move : dir(facing)
    motion.heading = dash > 0 ? dashVector : direction
    motion.slideSpeed = dash > 0 ? 23 : 17.5
    motion.slide = Traversal.slideDuration
    motion.slideCooldown = 0.96
    motion.landing = 0
    motion.launch = 0
    dash = 0
    extraction = nil
    pendingStrike = nil
    cast = 0
    sound(.dash)
  }

  func groundMotion(_ dt: Float) {
    motion.slideCooldown = max(0, motion.slideCooldown - dt)
    motion.launch = max(0, motion.launch - dt)
    motion.landing = max(0, motion.landing - dt)
    motion.buffered = max(0, motion.buffered - dt)
    if motion.jumping {
      // Constant gravity integrated at the midpoint. Height is local to the
      // terrain, like the rest of the character and projectile coordinates.
      let gravity: Float = 24
      motion.height += (motion.speedY - gravity * dt * 0.5) * dt
      motion.speedY -= gravity * dt
      if motion.height <= 0 && motion.speedY < 0 {
        motion.height = 0
        motion.speedY = 0
        motion.landing = 0.24
        if motion.buffered > 0 { startJump() }
      }
    }
  }

  func travel(_ dt: Float, _ move: V2) {
    let hasInput = length_squared(move) > 0
    if dragon.diving {
      playerVelocity = .zero
    } else if dragon.rush > 0 {
      playerVelocity = dir(dragon.heading) * 52
    } else if dash > 0 {
      let progress = 1 - dash / Traversal.dashDuration
      if hasInput {
        dashVector = dir(turn(yaw(dashVector), yaw(move), 1 - exp(-dt * 5.2)))
      }
      // Front-load the impulse, then ease back toward running speed.
      // Integrate smoothstep across this frame, including the last partial tick.
      func impulse(_ x: Float) -> Float { x - x * x * x + 0.5 * x * x * x * x }
      let duration = Traversal.dashDuration
      let end = min(1, progress + dt / duration)
      let boost = 32 * duration * (impulse(end) - impulse(progress)) / max(dt, 0.00001)
      playerVelocity = dashVector * ((flight ? 25 : 10) + boost)
      dash = max(0, dash - dt)
    } else if flight {
      let speed: Float = 25 + 12 * dragon.wings.dive - 3 * dragon.wings.climb
      let rate: Float = hasInput ? 11.6 : 9.8
      playerVelocity += (move * speed - playerVelocity) * (1 - exp(-dt * rate))
    } else if swimming {
      let speed: Float = (transformed ? 13 : 8.2) * (tideBlessing ? 1.5 : 1)
      playerVelocity += (move * speed - playerVelocity) * (1 - exp(-dt * 6.2))
    } else if motion.slide > 0 {
      let turnRate: Float = 1 - exp(-dt * 3.4)
      if hasInput {
        motion.heading = dir(turn(yaw(motion.heading), yaw(move), turnRate))
      }
      let time = motion.slide / Traversal.slideDuration
      let slope = surface ? land.elevation(pos) - land.elevation(pos + motion.heading) : 0
      let speed = (4 + (motion.slideSpeed - 4) * time) * clamp(1 + slope * 0.53, 0.75, 1.38)
      playerVelocity = motion.heading * speed
      motion.slide = max(0, motion.slide - dt)
    } else {
      let speed: Float = race == .sylph ? 12.42 : race == .mutant ? 11.5 : 9.2
      let rate: Float = motion.launch > 0 ? 2.2 : motion.jumping ? 7 : 19
      playerVelocity +=
        (move * (speed * (dawn ? 1.25 : 1) * (surface && emptied(1) ? 1.15 : 1)) - playerVelocity)
        * min(1, dt * rate)
    }
  }

  func lookVertical(_ dy: Float) {
    guard playing, flight, !dragon.diving, dy.isFinite else { return }
    let sensitivity = Float(opts.lens.sensitivity) / 100
    dragon.wings.target = clamp(dragon.wings.target - dy * sensitivity * 0.0045, -0.85, 0.85)
  }

  func steerFlight(_ dt: Float) {
    var w = dragon.wings
    let active = flight && !dragon.diving
    let manual: Float = (keys.contains(30) ? 1 : 0) - (keys.contains(33) ? 1 : 0)
    if !active || manual != 0 { w.target = 0 }
    w.pitch += (w.target - w.pitch) * (1 - exp(-dt * 12))
    if abs(w.pitch) < 0.0001 { w.pitch = 0 }
    let yawSpeed = atan2(sin(cam - w.lastYaw), cos(cam - w.lastYaw)) / max(dt, 0.001)
    let strafe = dot(walk(), dir(cam + pi / 2))
    let lean: Float = active ? clamp(yawSpeed * 0.105 + strafe * 0.22, -0.46, 0.46) : 0
    w.bank += (lean - w.bank) * (1 - exp(-dt * 6.7))
    w.lastYaw = cam
    let steer: Float = w.target == 0 ? 0 : easeStroke((abs(w.pitch) - 0.065) / 0.69)
    if active {
      let high = easeStroke((dragon.altitude - 18) / 26)
      let target: Float = w.pitch < 0 ? -(21 + 44 * high) * steer : (14 + 32 * high) * steer
      w.rate += (target - w.rate) * (1 - exp(-dt * 9.6))
      if manual != 0 { w.rate = (8 + 33 * high) * manual }
      if abs(w.rate) < 0.01 { w.rate = 0 }
      dragon.desired = clamp(dragon.desired + w.rate * dt, 3, flightCap)
      if (dragon.desired == flightCap && w.rate > 0) || (dragon.desired == 3 && w.rate < 0) {
        w.rate = 0
      }
    } else {
      w.rate = 0
    }
    let delta: Float = active ? dragon.desired - dragon.altitude : 0
    let climbing = active ? max(easeStroke(delta / 3), clamp(w.rate / 12, 0, 1)) : 0
    let descending = active ? max(easeStroke(-delta / 3), clamp(-w.rate / 13, 0, 1)) : 0
    w.climb += (climbing - w.climb) * (1 - exp(-dt * 8.5))
    w.dive += (descending - w.dive) * (1 - exp(-dt * 8.5))
    w.air += ((active ? 1 : 0) - w.air) * (1 - exp(-dt * 7))
    w.phase += dt * (2.45 + w.air * 3.35 + w.climb * 4.75 - w.dive * 3.9)
    dragon.wings = w
  }
}

struct DragonPose {
  let pivot: V3
  let pitch, bank: simd_quatf
  init(_ g: Arena) {
    let wing = g.dragon.wings
    let mix = easeStroke(g.dragonLift / 3) * (g.dragon.diving ? 0 : wing.air)
    let side = xyz(dir(g.facing + pi / 2))
    let small = g.dragon.size <= 0.06
    let center: Float = small ? 1 : (g.dragon.form == .hybrid ? 3.4 : 2.64) * g.dragon.size
    pivot = xyz(g.pos, g.bodyLift + center)
    let angle = wing.tilt - (small || g.dragon.form == .hybrid ? 0.23 : 0)
    pitch = simd_quatf(angle: angle * mix, axis: side)
    bank = simd_quatf(angle: wing.bank * mix, axis: xyz(dir(g.facing)))
  }
  func point(_ p: V3) -> V3 { pivot + bank.act(pitch.act(p - pivot)) }
}
extension Arena {
  func bankedPoint(_ p: V3) -> V3 { DragonPose(self).point(p) }
}
