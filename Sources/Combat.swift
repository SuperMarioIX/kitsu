import Foundation
import simd

extension Arena {
  func ultimate(_ p: Power) {
    guard specialCD <= 0 else { return }
    let closest = monsters.filter { $0.life > 0 && length($0.pos - pos) < 19 }.min {
      length($0.pos - pos) < length($1.pos - pos)
    }
    var direction = closest.map { unit($0.pos - pos) } ?? dir(cam)
    if length(direction) < 0.5 { direction = dir(cam) }
    let goal = closest?.pos ?? pos + direction * 6
    var origin = goal
    var v = V2.zero
    switch p {
    case .fire:
      origin = pos + direction * 2.3
      v = direction * 4.9
    case .tide:
      origin = pos
      v = direction * 7
    case .sun, .wind, .thunder, .stone: origin = pos
    default: break
    }
    special = Special(p: p, center: origin, velocity: v)
    specialCD = 14
    sound(.nova)
    say(p.special)
  }
  func magic(_ dt: Float) {
    specialCD = max(0, specialCD - dt)
    guard var spell = special else { return }
    let p = spell.p
    let d = profile.dmg(p)
    spell.life -= dt
    if p == .fire,
      let m = monsters.filter({ $0.life > 0 && length($0.pos - spell.center) < 14 }).min(by: {
        length($0.pos - spell.center) < length($1.pos - spell.center)
      })
    {
      let to = m.pos - spell.center
      spell.velocity = unit(to) * min(length(to) * 2, 6.5)
    }
    if [.wind, .thunder, .stone, .sun].contains(p) { spell.center = pos }
    spell.center += spell.velocity * dt
    let c = spell.center
    spell.delay -= dt
    if spell.delay <= 0 {
      spell.delay = 0.42
      let radius: Float = [9, 5.7, 7, 12, 8, 8, 6, 6.5, 8, 9, 8, 11, 7, 10, 9, 12, 9, 11, 10][p.i]
      rings.append(Pulse(pos: c, radius: radius, color: p.shade))
      if p == .sun { heal(6) }
      for j in monsters.indices where monsters[j].life > 0 && length(monsters[j].pos - c) < radius {
        let enemy = monsters[j]
        let away = unit(enemy.pos - c)
        var factor: Float = 0.86
        switch p {
        case .fire, .void: monsters[j].push = -away * (p == .fire ? 7 : 14)
        case .wind:
          monsters[j].push = away * 13
          factor = 1.85
        case .frost: monsters[j].ice = 0.78
        case .thunder, .aether:
          let start = xyz(enemy.pos, enemy.height)
          links.append(Link(a: start + up * 11, b: start, color: p.shade, time: 0.3))
        case .nature:
          monsters[j].ice = 0.55
          monsters[j].poison = 3
        case .tide:
          monsters[j].push = unit(spell.velocity) * 14
          factor = 1.45
        case .stone: factor = 0.75
        case .sun: factor = 0.62
        case .blood, .dune, .prism, .gravity, .raven, .wyrm, .aurora, .magma, .chrono:
          factor = exotic(p, j, c, 0)
        }
        hit(j, max(1, (d * factor).rounded()), p)
        if p == .frost { monsters[j].ice = 0.85 }
      }
      spray(xyz(c, 0.5), p.shade, 16, 4)
    }
    special = spell.life > 0 ? spell : nil
  }
  func monstersTick(_ dt: Float) {
    for j in monsters.indices where monsters[j].life > 0 {
      if dragon.grab?.id == monsters[j].id {
        monsters[j].ice = max(0, monsters[j].ice - dt)
        monsters[j].flash = max(0, monsters[j].flash - dt)
        continue
      }
      if monsters[j].poison > 0 {
        monsters[j].poison -= dt
        monsters[j].poisonTick -= dt
        if monsters[j].poisonTick <= 0 {
          monsters[j].poisonTick = 0.6
          hit(j, (profile.dmg(.nature) * 0.34).rounded(), .nature)
          if monsters[j].life <= 0 { continue }
        }
      }
      if monsters[j].kind.guardian {
        bossTick(j, dt)
        continue
      }
      var e = monsters[j]
      e.flash = max(0, e.flash - dt)
      e.ice = max(0, e.ice - dt)
      e.wait -= dt
      let d = length(pos - e.pos)
      let towards = unit(pos - e.pos)
      let ranged = e.kind.ranged
      let boss = e.kind.boss
      let leash: Float = boss ? 34 : 23
      let aggro =
        !inTown && (d < (boss ? 24 : 18) || e.life < e.maxLife) && length(pos - e.home) < leash
      if !aggro {
        e.wind = 0
        if length(e.home - e.pos) > 0.18 {
          let v = unit(e.home - e.pos)
          e.face = turn(e.face, yaw(v), dt * 8)
          e.pos += v * min(length(e.pos - e.home), dt * 4.6)
          e.pace += dt * 9
        }
        if d > 26 && e.flash <= 0 { e.life = min(e.maxLife, e.life + dt * e.maxLife * 0.18) }
        e.push = .zero
        monsters[j] = e
        continue
      }
      if e.ice <= 0 {
        if e.wind > 0 {
          e.wind = max(0, e.wind - dt)
          if e.wind == 0 {
            e.wait = boss ? 0.72 : 1.22
            if ranged {
              let n = e.kind == .drake ? 2 : e.kind == .queen || e.kind == .wisp ? 1 : 0
              for k in -n...n {
                let dir2 = dir(yaw(e.focus - e.pos) + Float(k) * 0.23)
                // Ranged enemies lead with the current flight height. A jump or
                // slide can still clear a shot that was aimed along the ground.
                let slope = dragonLift / max(1, length(e.focus - e.pos))
                let vel = normalize(xyz(dir2, slope)) * (boss ? 12 : 9)
                bolts.append(
                  Bolt(pos: xyz(e.pos, 1.1), velocity: vel, target: -1, power: nil, source: e.kind))
              }
              if e.kind == .shade || e.kind == .queen {
                rings.append(Pulse(pos: e.focus, radius: 3, color: 0xd61f69))
                if length(pos - e.focus) < 3 { hurt(22, from: e.kind) }
                if e.kind == .shade { e.pos = boundary(e.home + dir(t * 1.4) * 8) }
              }
            } else {
              rings.append(Pulse(pos: e.pos, radius: e.radius, color: 0xff453c))
              if !dragon.airborne && motion.height < 1.25 && d < e.radius {
                hurt(boss ? 27 : e.kind == .brute ? 21 : 13, from: e.kind)
              }
            }
            if boss && !ranged {
              let count = e.kind == .king ? 10 : 16
              for i in 0..<count {
                bolts.append(
                  Bolt(
                    pos: xyz(e.pos, 0.85),
                    velocity: xyz(dir(Float(i) * tau / Float(count) + t))
                      * (e.kind == .glacier ? 9 : 6), target: -1, power: nil, source: e.kind))
              }
              if e.kind == .titan { e.push = towards * 18 }
            }
          }
        } else {
          e.face = turn(e.face, yaw(towards), dt * 10)
          if d < (ranged ? (boss ? 15 : 11) : e.radius * 0.83) && e.wait <= 0 {
            e.wind = e.strike
            e.focus = pos
          } else if d > (ranged ? 7 : e.radius * 0.65) {
            let speed = e.kind.speed
            e.pos += towards * (speed * dt)
            e.pace += dt * speed * 3
          }
        }
      }
      for other in monsters where other.id != e.id {
        let gap = e.pos - other.pos
        let overlap = (other.size + e.size) * 0.63 - length(gap)
        if overlap > 0 { e.pos += unit(gap) * (overlap * dt * 6) }
      }
      if d < 0.5 + 0.48 * e.size { e.pos -= towards * (dt * 5) }
      e.pos = boundary(e.pos + e.push * dt)
      if realm == nil && length(e.pos) < 18 { e.pos = unit(e.pos) * 18 }
      e.push *= max(0, 1 - 6 * dt)
      monsters[j] = e
    }
  }
  func worldTick(_ dt: Float) {
    if inTown { heal(dt * 20) }
    for i in 0..<12
    where atHome && !profile.treasures.contains(i) && length(World.chest(i) - pos) < 2.25 {
      profile.treasures.insert(i)
      profile.money += 150
      save()
      sound(.coin)
      spray(xyz(pos, 1), 0xffcc46, 32, 5)
      say(tr("Cufăr găsit   +150", "Chest found   +150"))
    }
    for i in respawns.indices.reversed() {
      respawns[i].time -= dt
      if respawns[i].time <= 0 && length(respawns[i].foe.home - pos) > 15 {
        let foe = respawns.remove(at: i).foe
        addFoe(foe.kind, foe.home)
      }
    }
    monsters.removeAll { $0.life <= 0 }
  }
}
