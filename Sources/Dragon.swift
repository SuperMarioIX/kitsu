import Foundation
import simd

enum DragonSkill: Int, CaseIterable {
  case toss, barrage, rush, breath, alpha, flight
  var level: Int { Power.wyrm.skillLevels[rawValue] }
  var recovery: Float { [5, 8, 6, 14, 1, 1][rawValue] }
  var name: String {
    [
      tr("Aruncare", "Sky Toss"), tr("Salvă de foc", "Fire Barrage"), tr("Asalt", "Razor Rush"),
      tr("Suflu solar", "Sunfire Beam"), tr("Dragon Alfa", "Alpha Dragon"), tr("Zbor", "Flight"),
    ][rawValue]
  }
  func name(in form: DragonForm?) -> String {
    guard form != nil else { return name }
    switch self {
    case .toss: return tr("Izbitură", "Dragon Slam")
    case .barrage: return tr("Ploaie de foc", "Fire Shower")
    default: return name
    }
  }
  func detail(in form: DragonForm?) -> String {
    guard let form else { return detail }
    switch self {
    case .toss:
      let r = Int(form.slamRadius)
      return tr(
        "Sari și izbește solul. Amețești inamicii pe o rază de \(r) m.",
        "Leap and slam the ground. Stun foes within \(r) m.")
    case .barrage:
      let count = form.showerWaves
      let r = Int(form.showerRadius)
      return tr(
        "\(count) valuri de foc și un meteorit final pe o rază de \(r) m.",
        "\(count) waves of fire and a final meteor in a \(r) m radius.")
    default: return detail
    }
  }
  var detail: String {
    [
      tr(
        "Prinde, aruncă în aer și strivește o țintă.",
        "Grab a foe, hurl it skyward and slam it down."),
      tr("Lansează 12 globuri de foc explozive.", "Rain 12 explosive fireballs on nearby foes."),
      tr("Avansează și taie toate țintele din cale.", "Dash through every enemy in front of you."),
      tr(
        "Țintește cu camera sau automat în Mod bebe.",
        "Aim with the camera. Baby Mode tracks targets."),
      tr(
        "T o dată pentru Alfa, de două ori pentru Hibrid.",
        "Tap T for Alpha. Double-tap T for Hybrid Dragon."),
      tr(
        "Clic dreapta ↕ pentru zbor. [ / ] altitudine. F aterizează.",
        "Right drag ↕ to steer. [ / ] change altitude. F lands."),
    ][rawValue]
  }
}
struct FireShot {
  let start: V3, end: V3, bend: V3, duration: Float
  var age: Float = 0
  func path(_ offset: Float = 0) -> V3 {
    let f = clamp((age + offset) / duration, 0, 1)
    return start + (end - start) * f + bend * (4 * f * (1 - f))
  }
}
struct DragonCut {
  let origin: V3, bearing: Float, side: Float, width: Float
  var life: Float = 0.32
}
struct SkyGrab {
  let id: Int, start: V2, hand: V2, land: V2, height: Float, grip: Float
  var age: Float = 0
  var fraction: Float { clamp((age - 0.27) / 1.27, 0, 1) }
  var lift: Float {
    let u = fraction
    return grip * min(1, age / 0.27) * (1 - u) + height * 4 * u * (1 - u)
  }
  var point: V2 {
    if age < 0.27 { return start + (hand - start) * easeStroke(age / 0.27) }
    return hand + (land - hand) * fraction
  }
}
enum DragonForm {
  case alpha, hybrid
  var name: String {
    self == .hybrid ? tr("Dragon Hibrid", "Hybrid Dragon") : DragonSkill.alpha.name
  }
}
extension DragonForm {
  var showerRadius: Float { self == .alpha ? 18 : 15 }
  var showerWaves: Int { self == .alpha ? 7 : 6 }
  var slamRadius: Float { self == .alpha ? 14 : 11 }
  var slamTime: Float { self == .alpha ? 0.68 : 0.46 }
}

// The rain stays where it was cast. Each wave hits once across the marked circle,
// even where multiple fireballs overlap. A last, larger meteor closes the storm.
struct FireShower {
  let center: V2, form: DragonForm, damage: Float
  var age: Float = 0
  var landed = 0
  var radius: Float { form.showerRadius }
  var interval: Float { form == .alpha ? 0.32 : 0.23 }
  var fall: Float { form == .alpha ? 0.65 : 0.48 }
  func impact(_ wave: Int) -> Float {
    fall + Float(wave) * interval + (wave == form.showerWaves ? 0.18 : 0)
  }
  var end: Float { impact(form.showerWaves) + 0.45 }
  func power(_ wave: Int) -> Float {
    let final = wave == form.showerWaves
    return damage * (form == .alpha ? (final ? 4.8 : 2.15) : (final ? 4 : 2))
  }
}

struct DragonSlam {
  let start: V2, land: V2, heading: Float, initialHeight: Float, form: DragonForm, damage: Float
  var age: Float = 0
  var impacted = false
  var progress: Float { min(1, age / form.slamTime) }
  var point: V2 { start + (land - start) * easeStroke(progress) }
  var lift: Float {
    let p = progress
    let leap: Float = form == .alpha ? 9 : 6
    return initialHeight * (1 - p * p) + leap * 4 * p * (1 - p)
  }
  var after: Float { age - form.slamTime }
  var radius: Float { form.slamRadius }
  var windup: Float { impacted ? 0 : max(0, sin(progress * pi)) }
  var strike: Float { clamp(1 - abs(after) / 0.23, 0, 1) }
}

struct DragonMastery {
  private let progress: Float
  init(_ rank: Int) {
    let start = DragonSkill.alpha.level
    progress = clamp(Float(rank - start) / Float(Profile.cap - start), 0, 1)
  }
  func reduction(_ form: DragonForm) -> Float {
    switch form {
    case .hybrid: return 0.25 + 0.30 * progress
    case .alpha: return 0.75 + 0.15 * progress
    }
  }
  var damageBonus: Float { 0.30 * progress }
}

struct DragonState {
  static let doubleTapWindow: Float = 0.30
  var tapWindow: Float = 0
  var wings = WingMotion()
  var form = DragonForm.alpha
  var transformed = false, flying = false
  var size: Float = 0, altitude: Float = 0, desired: Float = 7, flare: Float = 0
  var grab: SkyGrab?
  var shower: FireShower?
  var slam: DragonSlam?
  var diving: Bool { slam?.impacted == false }
  var shots = [FireShot](), cuts = [DragonCut]()
  var barrage = 0, delay: Float = 0
  var beam: Float = 0, pulse: Float = 0
  var rush: Float = 0, heading: Float = 0, scar: Float = 0
  var hitIDs = Set<Int>()
  var airborne: Bool { altitude > 1.8 }
  var fire: Bool { beam > 0 && beam <= 2.35 }
  var active: Bool {
    transformed || flying || altitude > 0 || size > 0 || grab != nil || !shots.isEmpty
      || !cuts.isEmpty
      || shower != nil || slam != nil || barrage > 0 || rush > 0 || beam > 0 || flare > 0
  }
}

extension Arena {
  var isDragon: Bool { power == .wyrm }
  var transformed: Bool { isDragon && dragon.transformed }
  var alpha: Bool { transformed && dragon.form == .alpha }
  var hybrid: Bool { transformed && dragon.form == .hybrid }
  var flight: Bool { isDragon && dragon.flying }
  var dragonLift: Float { isDragon ? dragon.altitude : 0 }
  func dragonBearing(_ range: Float) -> Float {
    if dragon.rush > 0 { return dragon.heading }
    if profile.autoAim, let foe = combatTarget(range) { return yaw(foe.pos - pos) }
    return cam
  }
  var dragonAim: Float {
    if dragon.rush > 0 { return dragon.heading }
    if dragon.beam > 0 { return dragonBearing(44) }
    if dragon.barrage > 0 { return dragonBearing(33) }
    return cam
  }
  var dragonHeadY: Float {
    if dragon.form == .hybrid { return dragonLift + 5.48 + 0.09 * sin(t * 3.6) }
    return dragonLift + 3.75 + 0.23 * sin(t * 3.6)
  }
  var muzzle: V3 {
    let big = dragon.size > 0.06
    let depth: Float = big ? (dragon.form == .hybrid ? 1.6 : 5.95) * dragon.size : 0.54
    let y = big ? dragonLift + (dragonHeadY - dragonLift) * dragon.size : dragonLift + 1.38
    let point = pos + dir(dragonAim) * depth
    let offset = big && surface ? land.elevation(pos) - land.elevation(point) : 0
    let source = xyz(point, y + offset + motion.height)
    return dragonLift > 0 ? bankedPoint(source) : source
  }
  var beamEnd: V3 { xyz(pos + dir(dragonAim) * 43, 0.65) }
  var dragonMastery: DragonMastery { DragonMastery(profile.ranks[Power.wyrm.i]) }
  var dragonReduction: Float { transformed ? dragonMastery.reduction(dragon.form) : 0 }
  func powerDamage(_ p: Power) -> Float {
    let base = profile.dmg(p)
    guard p == .wyrm, transformed else { return base }
    return base * 1.65 * (1 + dragonMastery.damageBonus)
  }
  var dragonDamage: Float { powerDamage(.wyrm) }
  func resetDragon() {
    dragon = DragonState()
  }
  func altitude(of foe: Foe) -> Float {
    guard let grab = dragon.grab, grab.id == foe.id else { return 0 }
    return grab.lift
  }
  func dragonTargets(_ distance: Float, _ angle: Float, bearing: Float) -> [Int] {
    let v = dir(bearing)
    return monsters.indices.filter { j in
      let delta = monsters[j].pos - pos
      return monsters[j].life > 0 && length(delta) <= distance && dot(v, unit(delta)) >= angle
        && !(monsters[j].kind == .nadir && trial?.stars.isEmpty == false)
    }.sorted { length(monsters[$0].pos - pos) < length(monsters[$1].pos - pos) }
  }
  var currentForm: DragonForm? { transformed ? dragon.form : nil }
  func startShower() {
    let target = combatTarget(33)
    let center = target?.pos ?? boundary(pos + dir(cam) * 18)
    dragon.shower = FireShower(center: center, form: dragon.form, damage: dragonDamage)
    facing = yaw(center - pos)
  }
  func startSlam() {
    let target = combatTarget(15)
    let goal = target?.pos ?? pos + dir(cam) * 7
    let point = surface ? coastalMove(goal) : boundary(goal)
    // Don't dive across the safe zone when fighting at the edge of town.
    let landing = surface && length(point) < 17 ? pos : point
    let heading = length(landing - pos) < 0.01 ? cam : yaw(landing - pos)
    dragon.slam = DragonSlam(
      start: pos, land: landing, heading: heading, initialHeight: bodyLift,
      form: dragon.form, damage: dragonDamage * (alpha ? 9 : 7))
    facing = heading
    motion = Traversal()
    playerVelocity = .zero
    dash = 0
    cast = 0
  }
  func tickTransformedMoves(_ dt: Float) {
    if var slam = dragon.slam {
      if !slam.impacted && slam.after >= 0 {
        slam.impacted = true
        dragon.slam = slam
        sound(.nova)
        spray(xyz(slam.land, 0.45), 0xffb83d, 52, 12)
        strikeGround(slam.land, radius: slam.radius, damage: slam.damage, stun: true)
      }
      if slam.after >= 0.65 { dragon.slam = nil }
    }
    guard playing, var rain = dragon.shower else { return }
    rain.age += dt
    while rain.landed <= rain.form.showerWaves && rain.age >= rain.impact(rain.landed) {
      let final = rain.landed == rain.form.showerWaves
      sound(final ? .nova : .hit)
      if final { spray(xyz(rain.center, 0.45), 0xffbf41, 48, 13) }
      strikeGround(rain.center, radius: rain.radius, damage: rain.power(rain.landed), stun: false)
      rain.landed += 1
      if !playing { return }
    }
    dragon.shower = rain.age < rain.end ? rain : nil
  }
  func strikeGround(_ center: V2, radius: Float, damage: Float, stun: Bool) {
    guard !inTown else { return }
    for j in monsters.indices where monsters[j].life > 0 {
      let foe = monsters[j]
      guard length(foe.pos - center) <= radius else { continue }
      if foe.kind == .nadir && trial?.stars.isEmpty == false { continue }
      if stun {
        monsters[j].ice = max(foe.ice, foe.kind.boss ? 0.35 : 1.6)
        if !foe.kind.boss {
          monsters[j].wind = 0
          monsters[j].push = unit(foe.pos - center) * 10
        }
      }
      hit(j, damage, .wyrm, groupDamage: !stun)
      if !playing { return }
    }
  }
  func dragonAction(_ skill: DragonSkill) {
    guard isDragon, playing, extraction == nil else { return }
    guard profile.ranks[Power.wyrm.i] >= skill.level else {
      say(skill.name + tr("   •   Nivel ", "   •   Level ") + String(skill.level))
      return
    }
    if dragon.diving && skill != .barrage { return }
    if transformed && (skill == .toss || skill == .barrage) {
      guard !inTown else {
        say(tr("Ieși din oraș pentru luptă", "Leave town to fight"))
        return
      }
      if skill == .toss && dragon.rush > 0 { return }
    }
    let i = skill.rawValue
    // Only the second press of a fresh T pair can bypass transformation cooldown.
    let doubleTap = skill == .alpha && dragon.tapWindow > 0
    guard doubleTap || (skill == .flight ? nova : cooldowns[i]) <= 0 else { return }
    if skill == .flight {
      if !flight && stamina < 12 {
        say(tr("Energie insuficientă", "Low stamina"))
        return
      }
      dragon.flying.toggle()
      dragon.altitude += motion.height
      motion = Traversal()
      dragon.wings.target = 0
      dragon.wings.lastYaw = cam
      dragon.wings.rate = 0
      dragon.desired = max(7,dragon.altitude)
      nova = skill.recovery
      sound(.dash)
      #if KITSU_TOUCH
      say(flight ? tr("Trage vertical pentru altitudine. F pentru aterizare.",
                      "Drag up or down to steer. Tap F to land.") : tr("Aterizare", "Landing"))
      #else
      say(
        flight
          ? tr("Clic dreapta ↕   •   [ ] Altitudine   •   F Aterizare", "Right drag ↕   •   [ ] Altitude   •   F Land")
          : tr("Aterizare", "Landing"))
      #endif
      return
    }
    let bearing = dragonBearing(skill == .toss ? 19 : 20)
    let v = dir(bearing)
    switch skill {
    case .alpha:
      if doubleTap {
        dragon.form = .hybrid
        dragon.transformed = true
        dragon.tapWindow = 0
      } else {
        dragon.tapWindow = DragonState.doubleTapWindow
        dragon.transformed.toggle()
        if transformed { dragon.form = .alpha }
      }
      dragon.flare = 0.9
      profile.weaponMode = false
      pendingStrike = nil
      combo = 0
      cast = 0
      rings.append(Pulse(pos: pos, radius: 9, color: 0xff7b24))
      spray(xyz(pos, dragonLift + 1), 0xffb435, 55, 9)
    case .toss where transformed:
      startSlam()
    case .barrage where transformed:
      startShower()
    case .toss:
      guard let j = dragonTargets(19, 0, bearing: bearing).first, !inTown else {
        say(tr("Țintește un inamic din apropiere", "Face a nearby enemy"))
        return
      }
      let foe = monsters[j]
      let grasp = boundary(pos + v * 2.2)
      dragon.grab = SkyGrab(
        id: foe.id, start: foe.pos, hand: grasp, land: boundary(pos + v * 9),
        height: foe.kind.boss ? 6.5 : 12, grip: dragonLift + 1.45)
      monsters[j].wind = 0
      monsters[j].push = .zero
      monsters[j].ice = 1.58
    case .barrage:
      dragon.barrage = 12
      dragon.delay = 0
    case .rush:
      motion.slide = 0
      dragon.heading = bearing
      dragon.rush = 0.33
      dragon.scar = 0
      dragon.hitIDs = []
      dash = 0
      safe = max(0.46, safe)
    case .breath:
      dragon.beam = 2.82
      dragon.pulse = 0
    case .flight: return
    }
    if !transformed || (skill != .toss && skill != .barrage) {
      facing = skill == .toss ? bearing : dragonAim
    }
    cooldowns[i] = skill.recovery
    say(
      skill == .alpha
        ? (transformed ? dragon.form.name : Power.wyrm.name) : skill.name(in: currentForm))
    sound(skill == .rush || (transformed && skill == .toss) ? .dash : .nova)
  }
  func dragonStrike() {
    guard shot <= 0, dragon.rush <= 0 else { return }
    combo = (combo + 1) % 3
    comboWindow = 1.6
    swing = 1 - swing
    cast = strikeDuration
    shot = attackInterval
    let strong = combo == 0
    let reach: Float = strong ? 13 : 10
    facing = dragonBearing(reach)
    dragon.cuts.append(
      DragonCut(
        origin: xyz(pos, (hybrid ? 2.6 : 1.3) + dragonLift * 0.45), bearing: facing,
        side: swing == 1 ? 1 : -1,
        width: strong ? 13 : 10))
    sound(.shot)
    guard !inTown else { return }
    for j in dragonTargets(reach, 0.02, bearing: facing) {
      hit(j, dragonDamage * (strong ? 2.7 : 1.34), .wyrm)
    }
  }
  func dragonMove(_ dt: Float) {
    if !isDragon {
      if dragon.active { resetDragon() }
      return
    }
    dragon.tapWindow = max(0, dragon.tapWindow - dt)
    // Share a short flare until the gesture resolves, avoiding a flash of the wrong body.
    if !transformed || dragon.tapWindow == 0 {
      dragon.size = clamp(dragon.size + dt * (transformed ? 2.8 : -2.8), 0, 1)
    }
    dragon.flare = max(0, dragon.flare - dt)
    steerFlight(dt)
    if flight {
      rest = 0.7
      stamina = max(0, stamina - dt * (surface && emptied(2) ? 4.5 : 6))
      if stamina <= 0 {
        dragon.flying = false
        say(tr("Epuizat • Aterizare", "Exhausted • Landing"))
      }
    }
    if var slam = dragon.slam {
      slam.age += dt
      dragon.slam = slam
      if !slam.impacted {
        dragon.altitude = slam.lift
        pos = slam.point
        return
      }
    }
    let wanted: Float = flight ? dragon.desired : 0
    let high = easeStroke((dragon.altitude-18)/26)
    let down: Float = (flight ? 23 : 14) + 53*high
    let up: Float = flight && dragon.altitude >= 6.9 ? 15+38*high : 11
    dragon.altitude += clamp(wanted - dragon.altitude, -dt * down, dt * up)
    if dragon.altitude < 0.001 && !flight { dragon.altitude = 0 }
  }
  func flyLimit(_ point: V2) -> V2 {
    if inCave { return Jade.limit(point, flying: true) }
    if challenge { return inside(point, 16.7) }
    if realm != nil { return inside(point, 39.5) }
    return passWards(point)
  }
  func tickDragon(_ dt: Float, previous: V2) {
    guard isDragon else { return }
    tickTransformedMoves(dt)
    guard playing else { return }
    for i in dragon.cuts.indices { dragon.cuts[i].life -= dt }
    dragon.cuts.removeAll { $0.life <= 0 }
    if dragon.rush > 0 {
      let v = dir(dragon.heading)
      let run = max(0, dot(pos - previous, v))
      dragon.scar -= dt
      if dragon.scar <= 0 {
        dragon.cuts.append(
          DragonCut(
            origin: xyz(pos, 1.42 + dragonLift * 0.44), bearing: dragon.heading,
            side: dragon.rush > 0.17 ? 1 : -1, width: transformed ? 8 : 5))
        dragon.scar = 0.053
      }
      for j in monsters.indices
      where !inTown && monsters[j].life > 0 && !dragon.hitIDs.contains(monsters[j].id) {
        let offset = monsters[j].pos - previous
        let parallel = dot(v, offset)
        if parallel >= -0.2 && parallel <= run + 3
          && length(offset - v * parallel) < (transformed ? 7 : 4.6)
        {
          dragon.hitIDs.insert(monsters[j].id)
          monsters[j].ice = 0.69
          hit(j, dragonDamage * 4.7, .wyrm)
        }
      }
      dragon.rush = max(0, dragon.rush - dt)
      if dragon.rush == 0 { playerVelocity = .zero }
    }
    if var grip = dragon.grab {
      grip.age += dt
      if let j = monsters.firstIndex(where: { $0.id == grip.id && $0.life > 0 }) {
        monsters[j].pos = grip.point
        dragon.grab = grip
        if grip.fraction >= 1 {
          dragon.grab = nil
          explodeFire(grip.land, 6, 4.2)
        }
      } else {
        dragon.grab = nil
      }
    }
    if dragon.barrage > 0 {
      dragon.delay -= dt
      if dragon.delay <= 0 {
        let n = 12 - dragon.barrage
        let targets = dragonTargets(33, 0.08, bearing: dragonBearing(33))
        let side: Float = n % 2 == 0 ? 1 : -1
        let destination =
          targets.isEmpty
          ? pos + dir(cam + 0.12 * (Float(n % 5) - 2)) * 22
          : monsters[targets[n % targets.count]].pos
        let bend = xyz(dir(dragonAim + pi / 2) * side * (2.4 + Float(n % 3)), 3.8 + Float(n % 4))
        dragon.shots.append(
          FireShot(
            start: muzzle, end: xyz(destination, 0.65), bend: bend,
            duration: 0.36 + length(destination - pos) / 82))
        dragon.barrage -= 1
        dragon.delay += 0.105
        if n % 3 == 0 { sound(.shot) }
      }
    }
    for i in dragon.shots.indices.reversed() {
      dragon.shots[i].age += dt
      if dragon.shots[i].age >= dragon.shots[i].duration {
        let impact = dragon.shots.remove(at: i)
        explodeFire(xz(impact.end), 4.4, 1.12)
      }
    }
    if dragon.beam > 0 {
      dragon.beam = max(0, dragon.beam - dt)
      if dragon.fire {
        dragon.pulse -= dt
        if dragon.pulse <= 0 {
          dragon.pulse += 0.13
          let aim = dir(dragonAim)
          for j in monsters.indices where monsters[j].life > 0 && !inTown {
            let delta = monsters[j].pos - pos
            let depth = dot(delta, aim)
            if depth > 0 && depth < 44 && length(delta - aim * depth) < 2.55 + monsters[j].size {
              hit(j, dragonDamage * 1.85, .wyrm)
            }
          }
          spray(beamEnd, 0xff7022, 9, 6)
        }
      }
    }
  }
  func explodeFire(_ point: V2, _ radius: Float, _ multiplier: Float) {
    rings.append(Pulse(pos: point, radius: radius, color: 0xff6b13))
    spray(xyz(point, 0.86), 0xff8b18, 18, 8)
    guard !inTown else { return }
    for j in monsters.indices where monsters[j].life > 0 && length(monsters[j].pos - point) < radius
    {
      hit(j, dragonDamage * multiplier, .wyrm)
    }
  }
}
