import Foundation
import simd

func step(_ g: Arena, _ n: Int) {
  for _ in 0..<n { g.tick(1 / 60) }
}
func tap(_ g: Arena, _ k: UInt16) {
  g.key(k)
  g.key(k, false)
}
let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
let save = directory.appendingPathComponent("world.json")
let legacy = directory.appendingPathComponent("arena.json")
try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: directory) }
let old = Data(
  #"{"money":500,"kills":118,"wave":17,"ranks":[18,18,32,7,2,1],"active":5,"muted":false}"#.utf8)
try old.write(to: legacy)
let imported = Arena(save)
precondition(
  imported.profile.ranks == [18, 18, 20, 7, 2, 1, 0, 0, 0, 0] + Array(repeating: 0, count: 9)
    && imported.power == .sun)
precondition(imported.profile.money == 500 && imported.profile.kills == 118)
tap(imported, 5)
tap(imported, 19)
precondition(imported.power == .sun && imported.preview == .fire)
imported.draw(20, consent: true)
tap(imported, 53)
tap(imported, 6)
precondition(imported.power == .fire && imported.special?.p == .fire)
tap(imported, 34)
tap(imported, 11)
tap(imported, 19)
tap(imported, 36)
tap(imported, 36)
precondition(imported.profile.money == 200 && imported.profile.weapon == .bow)
tap(imported, 23)
tap(imported, 36)
precondition(imported.profile.weapon == .bow && imported.profile.money == 200)
let restored = Arena(save)
precondition(
  restored.power == .fire && restored.profile.weapon == .bow && restored.profile.money == 200)
let bytes = try Data(contentsOf: legacy)
precondition(bytes == old)
print("OK • Legacy import, cap, weapon purchases, re-equip and disk persistence")
let g = Arena()
precondition(g.monsters.count == 105 && g.monsters.filter { $0.kind.boss }.count == 6)
precondition(g.profile.money == 1000 && g.inTown && g.power == nil)
tap(g, 11)
tap(g, 23)
tap(g, 36)
tap(g, 21)
tap(g, 36)
precondition(g.profile.money == 400 && g.profile.weapon == .twin)
tap(g, 5)
for _ in 0..<4 {
  g.roll(25)
  g.roll(25)
  step(g, 65)
}
precondition(
  g.profile.money == 0 && g.profile.ranks[1] == 3 && g.profile.xp[1] == 3 && g.power == .fire)
tap(g, 15)
precondition(g.reveal == 0 && g.profile.money == 0)
tap(g, 53)
tap(g, 6)
precondition(g.special?.p == .fire && g.specialCD == 14)
for i in 0..<7 {
  g.hit(i, 9999, .fire)
  g.hit(i, 9999, .fire)
}
precondition(g.profile.money == 350 && g.profile.kills == 7 && g.profile.ranks[1] == 41)
tap(g, 6)
precondition(g.special?.p == .fire)
tap(g, 34)
precondition(g.special == nil && g.inTown)
print("OK • Reserve first roll, 100 cost, 50 per monster, level 1 unlock")
var pr = Profile()
let total = pr.totalWeight
precondition(total == 100)
var seen = [Int](repeating: 0, count: Power.allCases.count)
for i in 0..<total {
  var temp = Profile()
  let p = temp.roll(i)!
  seen[p.i] += 1
}
precondition(seen == Power.allCases.map { $0.odds })
pr.money = 90_000_000
var ticket = 0
for p in pr.eligible {
  for _ in 0..<150 where pr.ranks[p.i] < 20 {
    if let tier = pr.powerPity.guaranteed {
      precondition(pr.roll(ticket)!.tier.rawValue >= tier.rawValue)
    } else {
      precondition(pr.roll(ticket) == p)
    }
  }
  ticket += p.odds
}
precondition(pr.ranks.allSatisfy { $0 >= 20 })
pr.ranks = Array(repeating: 500, count: Power.allCases.count)
let amount = pr.money
let priceAtCap = pr.price
precondition(pr.roll(99) == .aether && pr.money == amount - priceAtCap && pr.ranks[9] == 500)
for p in Power.allCases {
  for _ in 0..<12 { precondition(!pr.earn(p)) }
  precondition(pr.ranks[p.i] == 500)
  if p == .wyrm { continue }
  let test = Arena()
  test.profile.active = p
  test.profile.ranks[p.i] = 5
  test.pos = V2(0, -32)
  let index = test.monsters.firstIndex { $0.kind == .oni }!
  let hp = test.monsters[index].life
  tap(test, 6)
  step(test, 18)
  precondition(test.special?.p == p && test.specialCD > 13)
  precondition(test.monsters.first(where: { $0.id == 2 })?.life ?? 0 < hp)
  let cooldown = test.specialCD
  tap(test, 6)
  precondition(test.specialCD == cooldown)
  step(test, 245)
  precondition(test.special == nil)
}
print("OK • Increasing prices, legacy special abilities deal damage, 500 limit, cooldowns")
let action = Arena()
action.profile.active = .fire
action.profile.ranks[1] = 5
tap(action, 46)
tap(action, 48)
let time = action.t
step(action, 30)
precondition(action.mode == .map && action.t == time)
tap(action, 18)
precondition(action.playing && action.waypoint == World.boss(0))
action.key(13)
step(action, 210)
action.key(13, false)
precondition(!action.inTown && action.pos.y < -23)
tap(action, 11)
tap(action, 5)
precondition(action.playing)
tap(action, 6)
action.key(action.attackKey)
step(action, 150)
precondition(action.profile.kills > 0 && action.profile.money == 1000 + 50 * action.profile.kills)
tap(action, 34)
precondition(
  action.hp == 100 && action.inTown && action.pos == World.spawn && action.bolts.isEmpty
    && action.special == nil)
action.hurt(200)
precondition(action.hp == 100)
let start = action.profile.money
for i in 0..<12 {
  action.pos = World.chest(i)
  step(action, 3)
}
precondition(action.profile.treasures.count == 12 && action.profile.money == start + 12 * 150)
action.safe = 0
action.hurt(200)
precondition(action.mode == .fallen)
tap(action, 36)
precondition(action.hp == 100 && action.inTown)
print("OK • Map, travel on foot, fire cyclone, return to spawn, 12 chests and death")
let bosses = Arena()
bosses.profile.active = .fire
bosses.profile.ranks[1] = 20
for i in 0..<6 {
  let b = World.regions[i].boss
  let index = bosses.monsters.firstIndex { $0.kind == b }!
  bosses.pos = bosses.monsters[index].pos - World.axis(i) * 2.66
  step(bosses, 154)
  precondition(bosses.hp < 100 || !bosses.bolts.isEmpty)
  bosses.hit(bosses.monsters.firstIndex { $0.kind == b }!, 100000, .fire)
  tap(bosses, 34)
}
precondition(bosses.profile.crests == Set(0..<6) && bosses.profile.money == 1300)
step(bosses, 5500)
precondition(bosses.monsters.filter { $0.kind.boss }.count == 6 && bosses.respawns.isEmpty)
for i in 0..<6 {
  let run = Arena()
  run.cam = yaw(World.boss(i) - World.spawn)
  run.key(13)
  step(run, Int(length(World.spawn - World.boss(i)) / 9.2 * 60))
  precondition(length(run.pos - World.boss(i)) < 1 && run.hp > 0,"route \(i) \(run.pos)")
}
print("OK • 6 boss attacks and respawns, six routes reachable from the village")
var costs = Profile()
costs.money = 1500
for i in 1...12 {
  let expected = 100 + 50 * max(0, i - 10)
  let money = costs.money
  precondition(costs.price == expected && costs.roll(0) != nil && costs.money == money - expected)
}
precondition(costs.price == 250 && costs.money == 150 && costs.roll(0) == nil && costs.price == 250)
let v2 = directory.appendingPathComponent("world.json")
let v3 = directory.appendingPathComponent("ascension.json")
let v2bytes = Data(
  #"{"active":5,"crests":[1,4,0,5,3,2],"treasures":[3,11,0,10,6,4,5],"money":350,"xp":[0,0,0,0,0,0,0,0,0],"kills":305,"owned":[0,3,1,2,4],"muted":false,"weapon":4,"ranks":[20,20,20,20,20,20,20,20,20]}"#
    .utf8)
try v2bytes.write(to: v2)
let migrated = Arena(v3)
precondition(
  migrated.profile.money == 350 && migrated.profile.weapon == .twin
    && migrated.profile.crests.count == 6 && migrated.profile.owned.count == 5)
precondition(
  migrated.race == .human && migrated.profile.price == 100
    && migrated.profile.chance(.aether) == "1%")
tap(migrated, 5)
migrated.draw(99, consent: true)
step(migrated, 65)
tap(migrated, 53)
precondition(
  migrated.power == .aether && migrated.profile.ranks[9] == 1 && migrated.profile.money == 250)
for r in Race.allCases {
  precondition((0..<1000).filter { Race.draw($0) == r }.count == r.weight)
}
migrated.profile.money += 150
tap(migrated, 15)
tap(migrated, 22)
precondition(migrated.race == .human)
migrated.draw(960)
precondition(migrated.race == .angel && Arena(v3).race == .angel && migrated.profile.money == 250)
tap(migrated, 53)
tap(migrated, 4)
tap(migrated, 36)
precondition(!migrated.challenge)
tap(migrated, 53)
for level in 1...19 {
  let need = migrated.profile.needed(.aether)
  precondition(need == 3 + level)
  for _ in 1..<need { precondition(!migrated.profile.earn(.aether)) }
  precondition(migrated.profile.earn(.aether) && migrated.profile.ranks[9] == level + 1)
}
precondition(migrated.profile.readyForTrial)
migrated.save()
tap(migrated, 4)
tap(migrated, 36)
precondition(migrated.challenge)
step(migrated, 120)
tap(migrated, 34)
precondition(
  !migrated.challenge && migrated.profile.readyForTrial && migrated.monsters.count == 105)
tap(migrated, 4)
tap(migrated, 36)
step(migrated, 2100)
precondition(migrated.mode == .fallen && !migrated.profile.progress.awakened)
tap(migrated, 36)
precondition(!migrated.challenge && migrated.profile.readyForTrial)
precondition(Arena(v3).profile.progress.rolls == 1)
let originalBytes = try Data(contentsOf: v2)
precondition(v2bytes == originalBytes)
print("OK • Price 100/150/200, migration, one race, increasing XP, boss lock, retreat, defeat")
for p in Power.allCases {
  let expected: [Int]
  switch p {
  case .sun, .raven: expected = [1, 50, 100, 200, 300, 400]
  case .aether, .aurora, .magma, .chrono, .wyrm: expected = [1, 100, 150, 250, 350, 450]
  default: expected = [1, 20, 40, 80, 120]
  }
  precondition(p.skillLevels == expected)
  precondition(Profile().skillUnlocks(p) == expected.prefix(p == .wyrm ? 6 : 4))
  if p == .wyrm { continue }
  for slot in 0..<4 {
    let sim = Arena()
    sim.profile.active = p
    sim.profile.ranks[p.i] = expected[slot] - 1
    sim.pos = V2(0, -32)
    tap(sim, skillKeys[slot])
    precondition(sim.special == nil && sim.casts.isEmpty)
    sim.profile.ranks[p.i] += 1
    tap(sim, skillKeys[slot])
    step(sim, 5)
    precondition(slot == 0 ? sim.special != nil : sim.cooldowns[slot] > 0)
    let cd = sim.cooldowns[slot]
    tap(sim, skillKeys[slot])
    precondition(sim.cooldowns[slot] == cd)
  }
}
for (slot, level) in [1, 100, 150, 250, 350].enumerated() {
  let sim = Arena()
  sim.profile.active = .aether
  sim.profile.ranks[9] = Profile.cap
  tap(sim, 17)
  precondition(sim.casts.isEmpty && sim.maxAbilities == 4)
  sim.profile.progress.awakened = true
  sim.profile.ranks[9] = level - 1
  tap(sim, skillKeys[slot])
  precondition(sim.casts.isEmpty && sim.cooldowns[slot] == 0 && sim.maxAbilities == 5)
  sim.profile.ranks[9] = level
  tap(sim, skillKeys[slot])
  precondition(sim.casts.first?.slot == slot && sim.cooldowns[slot] > 0)
}
print("OK • 72 base skills and five Aether Ω skills at their rarity thresholds")
func duel(_ sim: Arena, _ move: Bool) {
  tap(sim, 4)
  tap(sim, 36)
  sim.key(sim.attackKey)
  if move { sim.key(2) }
  var phases = Set<Int>()
  for i in 0..<5400 where sim.playing {
    if let raid = sim.trial { phases.insert(raid.phase) }
    if i % 10 == 0 {
      for key in [UInt16(6), 7, 9, 3] { tap(sim, key) }
      if sim.hp < 78 { tap(sim, 8) }
      if sim.profile.difficultyMode == .hard && sim.profile.journey5.potions[2] > 0
        && sim.potionCD == 0
      {
        tap(sim, 20)
      }
      if sim.hp < 45 && sim.profile.journey5.potions[0] > 0 { tap(sim, 18) }
      if move && i % 120 == 0 { tap(sim, 56) }
    }
    step(sim, 1)
  }
  print(
    "Duel", move, sim.mode, sim.hp, "HP", sim.monsters.first?.life ?? 0, "boss HP, phases",
    phases.sorted())
}
migrated.profile.difficultyMode = .hard
duel(migrated, false)
precondition(migrated.mode == .fallen)
tap(migrated, 36)
tap(migrated, 11)
tap(migrated, 19)
tap(migrated, 36)
tap(migrated, 53)
// Recheck the original balance, and fight the stronger guardian with endgame gear.
let champion = Arena()
champion.profile = migrated.profile
// The duel script keeps its distance, so equip an endgame bow.
champion.profile.owned.append(.falcon)
champion.equip(.falcon)
champion.profile.log.levels[Weapon.falcon.i] = 100
champion.profile.journey5.runes[Weapon.falcon.i] = 0
champion.profile.journey5.relic = 2
champion.profile.wardrobe.suits.insert(.solar)
champion.profile.wardrobe.active = .solar
champion.profile.journey5.potions = [2, 1, 1]
tap(champion, 19)
duel(champion, true)
precondition(champion.mode == .victory && champion.profile.difficultyMode == .hard)
tap(migrated, 35)
tap(migrated, 123)
precondition(migrated.profile.difficultyMode == .normal)
tap(migrated, 53)
// At level 20, rely on Aether basic attacks and Z while X, C and V are locked.
if migrated.useWeapon { tap(migrated, 21) }
precondition(!migrated.useWeapon && migrated.profile.ranks[9] == 20)
duel(migrated, true)
precondition(migrated.mode == .victory)
let asc = Arena(v3)
precondition(
  asc.profile.evolved(.aether)
    && asc.profile.ranks == Array(repeating: 20, count: 9) + [81] + Array(repeating: 0, count: 9))
precondition(
  asc.profile.owned.count == 6 && asc.profile.owned.contains(.brand) && asc.profile.money == 300
    && asc.profile.progress.rolls == 1)
tap(asc, 17)
precondition(asc.casts.isEmpty)
asc.profile.ranks[9] = 350
tap(asc, 17)
precondition(asc.casts.first?.slot == 4)
tap(asc, 15)
tap(asc, 22)
asc.draw(990, consent: true)
tap(asc, 53)
precondition(Arena(v3).race == .divine)
for k in skillKeys.prefix(4) { tap(asc, k) }
precondition(asc.casts.count == 5 && !asc.profile.readyForTrial)
print("OK • Aether Ω reset, new skills, divine race and save integrity")

// Migrate an actual v3 JSON shape (without the optional chronicles field).
let root = directory.appendingPathComponent("v4")
let previous = root.appendingPathComponent("ascension.json")
var veteran = asc.profile
veteran.chronicles = nil
veteran.kills = 520
veteran.money = 3200
veteran.ranks[9] = 11
veteran.progress.rolls = 25
try veteran.save(previous)
let beforeMigration = try Data(contentsOf: previous)
let play = Arena()
try play.configureSlots(root)
precondition(play.mode == .slots && play.slot == -1 && play.previews.compactMap { $0 }.count == 1)
tap(play, 53)
tap(play, 122)
precondition(play.mode == .slots)
tap(play, 18)
precondition(
  play.race == .divine && play.profile.progress.rolls == 25 && play.profile.money == 3200)
precondition(play.profile.kills == 520 && play.profile.ranks[9] == 11)
tap(play, 37)
tap(play, 19)
precondition(
  play.slot == 1 && play.profile.kills == 0 && play.profile.money == 1000 && play.race == .human)
tap(play, 122)
for k: UInt16 in [18, 26, 26, 36, 36] { tap(play, k) }
precondition(play.profile.money == 1000)
for k: UInt16 in [26, 26, 26, 36, 36] { tap(play, k) }
precondition(play.profile.money == 11000)
for k: UInt16 in [89, 89, 89, 76] { tap(play, k) }
precondition(play.profile.money == 21000)
tap(play, 53)
tap(play, 35)
for k in numberKeys.prefix(9) { tap(play, k) }
tap(play, 35)
precondition(
  !play.opts.showHits && !play.opts.vibrant && play.opts.frames == 120 && play.opts.sky == 1)
tap(play, 37)
tap(play, 20)
precondition(
  play.slot == 2 && play.opts.showHits && play.opts.vibrant && play.profile.money == 1000)
tap(play, 5)
play.roll(24)
tap(play, 53)
precondition(play.profile.money == 900)
tap(play, 37)
tap(play, 19)
precondition(play.profile.money == 21000 && play.opts.sky == 1 && play.opts.frames == 120)
print("OK • Three files, v3 import, keyboard and keypad 777, wrong codes and settings isolation")

func visit(_ game: Arena, _ index: Int) {
  let q = Quest.all[index]
  game.pos = World.limit(q.pos)
  precondition(game.closestNPC?.i == index)
  tap(game, 36)
  precondition(game.mode == .talk && game.dialogue == index)
  tap(game, 36)
  precondition(game.mode == .battle)
}
func claim(_ game: Arena, _ index: Int) {
  let q = Quest.all[index]
  precondition(game.complete(q), "Incomplete quest \(index)")
  let old = game.profile.money
  visit(game, index)
  precondition(game.profile.log.quests[index].claimed && game.profile.money == old + q.coins)
  if let w = q.weapon { precondition(game.profile.weapon == w && game.profile.owned.contains(w)) }
  visit(game, index)
  precondition(game.profile.money == old + q.coins)
}
func reach(_ game: Arena, _ v: V2) {
  game.pos = World.limit(v)
  precondition(length(game.pos - v) < 1)
  game.questsTick(1 / 60)
}
for q in Quest.all {
  tap(play, 38)
  tap(play, numberKeys[q.i])
  tap(play, 36)
  precondition(play.trackedPoint == q.pos)
  visit(play, q.i)
  precondition(play.profile.log.quests[q.i].started)
}
tap(play, 34)
tap(play, 5)
play.roll(26)
tap(play, 53)
precondition(play.power == .fire)
for v in Quest.all[0].spots {
  reach(play, v)
  reach(play, v)
}
claim(play, 0)
tap(play, 11)
for i in 5...8 {
  tap(play, numberKeys[i])
  tap(play, 36)
  precondition(!play.profile.owned.contains(Weapon.allCases[i]))
}
for i in [2, 3, 1, 5, 6] {
  let weapon = Weapon.allCases[i]
  let m = play.profile.money
  tap(play, numberKeys[i])
  tap(play, 36)
  tap(play, 36)
  precondition(play.profile.weapon == weapon && play.profile.money == m - weapon.cost)
}
precondition(play.profile.owned.count == 6)
for i in 1...9 {
  let d = play.profile.weaponDamage
  let m = play.profile.money
  tap(play, 32)
  precondition(play.profile.level(.crossbow) == i + 1 && play.profile.money == m - 100 - i * 50)
  precondition(play.profile.weaponDamage > d)
}
let maxCash = play.profile.money
tap(play, 32)
precondition(
  play.profile.level(.crossbow) == 11 && play.profile.level(.sword) == 1
    && play.profile.money == maxCash - 600)
tap(play, 53)
claim(play, 1)
print("OK • Fusion requirements, no consumed items, nine upgrades, actual damage and cap")
let hpBefore = play.monsters[2].maxLife
play.monsters[2].life = hpBefore * 0.57
play.hit(1, 100000, .fire)
precondition(
  play.monsters[2].maxLife > hpBefore
    && abs(play.monsters[2].life / play.monsters[2].maxLife - 0.57) < 0.001)
play.pos = V2(0, -39)
play.hurt(20)
precondition(play.profile.attackFactor > 1)
precondition(
  abs(play.hp - (100 - 20 * play.profile.attackFactor * play.profile.trainedDefense)) < 0.001)
for i in 2...5 { play.hit(i, 100000, .fire) }
claim(play, 2)
for i in 0..<6 {
  let j = play.monsters.firstIndex { $0.kind == World.regions[i].boss }!
  play.hit(j, 999999, .fire)
}
claim(play, 3)
for v in Quest.all[4].spots { reach(play, v) }
claim(play, 4)
let course = Quest.all[5].spots
reach(play, course[0])
play.questsTick(31)
precondition(play.timer == 0 && play.nextArch == 0 && play.profile.log.quests[5].points == 0)
for pt in course { reach(play, pt) }
claim(play, 5)
let puzzle = Quest.all[6].spots
for i in [0, 2] {
  reach(play, puzzle[i])
  tap(play, 36)
}
precondition(play.profile.log.quests[6].points == 0)
for v in puzzle {
  reach(play, v)
  tap(play, 36)
}
claim(play, 6)
claim(play, 7)
precondition(
  play.profile.completed == 8 && play.profile.owned.count == 9 && play.profile.owned.contains(.twin)
)
for i in 0..<6 {
  reach(play, Quest.shrine(i))
  precondition(play.profile.log.shrines.contains(i))
  tap(play, 34)
  tap(play, 46)
  tap(play, UInt16(200 + i))
  precondition(play.playing && length(play.pos - Quest.shrine(i)) < 4 && play.safe > 0)
}
let loaded = Arena()
try loaded.configureSlots(root)
tap(loaded, 19)
precondition(
  loaded.profile.completed == 8 && loaded.profile.level(.crossbow) == play.profile.level(.crossbow))
precondition(loaded.profile.weapon == .scythe && loaded.profile.log.shrines.count == 6)
tap(loaded, 37)
tap(loaded, 20)
precondition(loaded.profile.completed == 0 && loaded.profile.money == 900 && loaded.opts.sky == 0)
tap(loaded, 37)
tap(loaded, 18)
precondition(loaded.profile.money == 3200 && loaded.race == .divine && loaded.profile.kills == 520)
let afterMigration = try Data(contentsOf: previous)
precondition(beforeMigration == afterMigration)
print(
  "OK • Eight quests, timeout, altar reset, unique rewards, six portals, enemy scaling and reloading"
)
let corrupt = GameFiles(directory: root).path(2)
try Data("bad data".utf8).write(to: corrupt)
tap(loaded, 37)
tap(loaded, 20)
let protected = try Data(contentsOf: corrupt)
precondition(
  loaded.mode == .slots && loaded.lockedSlots.contains(2) && protected == Data("bad data".utf8))
print("OK • Invalid save blocked without overwriting it")
for w: Weapon in [.axe, .crossbow, .spear, .scythe] {
  let test = Arena()
  test.monsters = []
  test.profile.active = .wind
  test.profile.ranks[0] = 1
  test.profile.weapon = w
  test.hp = 50
  test.pos = V2(0, -24)
  test.addFoe(.king, V2(0, -27))
  test.addFoe(.brute, V2(0, -29))
  test.addFoe(.brute, V2(3, -27))
  test.weaponImpact(0)
  precondition(test.monsters[1].life < test.monsters[1].maxLife)
  let splash = test.monsters[2].life < test.monsters[2].maxLife
  precondition(splash == (w == .axe || w == .scythe))
  precondition((test.monsters[0].ice > 0) == (w == .spear))
  precondition((test.hp > 50) == (w == .scythe))
}
print("OK • Axe splash, bolt piercing, frost spear and scythe healing")

let v5root = directory.appendingPathComponent("five")
let saves5 = GameFiles(directory: v5root)
var v4sample = Profile()
v4sample.active = .aether
v4sample.progress.awakened = true
v4sample.ranks[9] = 14
v4sample.money = 1250
v4sample.weapon = .bow
v4sample.owned.append(.bow)
v4sample.log.levels = [10, 3, 1, 1, 1, 1, 1, 1, 10]
try v4sample.save(saves5.path(0))
let five = Arena()
try five.configureSlots(v5root)
tap(five, 18)
precondition(five.profile.level(.bow) == 3 && five.profile.level(.fan) == 1)
let normalLife = Breed.king.life
precondition(five.monsters[0].life == normalLife && five.profile.difficultyMode == .normal)
tap(five, 35)
tap(five, 3)
precondition(five.monsters[0].life == normalLife * 4 && five.profile.difficultyMode == .hard)
tap(five, 123)
precondition(five.monsters[0].life == normalLife)
tap(five, 45)
five.editHero("Șoimul 🦊")
tap(five, 36)
tap(five, 29)
tap(five, 53)
precondition(five.profile.hero == "Șoimul 🦊" && five.locked)
five.key(2)
five.key(14)
step(five, 14)
precondition(five.cam > 0 && five.cam == five.facing)
tap(five, 34)
tap(five, 122)
for k: UInt16 in [26, 26, 26, 36] { tap(five, k) }
precondition(
  five.profile.ranks[9] == 19 && five.profile.level(.bow) == 8 && five.profile.level(.staff) == 10)
for k: UInt16 in [26, 26, 26, 36, 53] { tap(five, k) }
precondition(
  five.profile.ranks[9] == 24 && five.profile.level(.bow) == 13 && five.profile.money == 21250)
tap(five, 16)
for i in 0..<4 {
  tap(five, numberKeys[i])
  tap(five, 36)
}
let balance5 = five.profile.money
tap(five, 36)
tap(five, 25)
tap(five, 36)
precondition(five.profile.relic == nil && five.profile.money == balance5 && five.profile.rune == 0)
tap(five, 53)
five.hp = 20
tap(five, 18)
tap(five, 19)
precondition(five.hp == 85 && five.profile.journey5.potions == [0, 1, 1])
step(five, 245)
tap(five, 19)
precondition(five.fury > 0)
let sigils = five.profile.crests
for land in Realm.all.prefix(3) {
  tap(five, 31)
  tap(five, 48)
  tap(five, numberKeys[land.i])
  tap(five, 36)
  precondition(five.trackedPoint == land.door && length(land.door - World.limit(land.door)) < 1.5)
  five.pos = land.door
  tap(five, 36)
  precondition(five.realm?.i == land.i && !five.inTown && five.nearStore)
  five.pos = land.shrine
  tap(five, 36)
  precondition(!five.expedition!.fighting)
  for pt in land.locks {
    five.pos = pt
    step(five, 1)
  }
  five.pos = land.cache
  tap(five, 36)
  precondition(five.profile.weapon == land.prize && five.profile.rune == nil)
  five.pos = land.shrine
  tap(five, 36)
  let j = five.monsters.firstIndex(where: { $0.kind.guardian })!
  five.safe = 15
  step(five, 235)
  precondition(five.expedition!.pattern >= 2)
  five.hit(j, 999999, .aether)
  precondition(five.profile.relic == land.i && five.profile.crests == sigils)
  tap(five, 34)
  precondition(five.inTown && five.monsters.count == 105)
  tap(five, 31)
  tap(five, 48)
  tap(five, numberKeys[land.i])
  tap(five, 36)
  precondition(five.realm?.i == land.i)
  tap(five, 34)
}
tap(five, 11)
for k in 9...11 {
  tap(five, weaponKeys[k])
  tap(five, 36)
  precondition(five.profile.weapon.i == k)
}
tap(five, 53)
tap(five, 37)
tap(five, 19)
precondition(five.profile.journey5.defeated.isEmpty && !five.locked && five.profile.hero == "Kitsu")
tap(five, 37)
tap(five, 18)
precondition(
  five.profile.hero == "Șoimul 🦊" && five.locked && five.profile.journey5.opened.count == 3)
precondition(
  five.profile.journey5.defeated.count == 3 && five.profile.relic == 2
    && five.profile.journey5.runes[1] == 0)
print(
  "OK • V4 migration, name, Shift Lock, 777 levels, 4× balance, consumables, three guardians, prizes and saving"
)

// The two draws use independent odds, prices and a separate consent step.
for r in Race.allCases {
  precondition((0..<1000).filter { Race.draw($0) == r }.count == r.weight)
}
let rollAway = Arena()
rollAway.profile.active = .aether
rollAway.profile.ranks[9] = 16
rollAway.profile.xp[9] = 3
rollAway.profile.progress.awakened = true
rollAway.profile.progress.race = .divine
tap(rollAway, 5)
tap(rollAway, 18)
tap(rollAway, 15)
precondition(rollAway.mode == .risk && rollAway.power == .aether)
tap(rollAway, 53)
precondition(
  rollAway.mode == .gacha && rollAway.profile.money == 1000 && rollAway.profile.progress.rolls == 0)
rollAway.draw(0, consent: true)
precondition(
  rollAway.power == .wind && rollAway.profile.ranks[9] == 16 && rollAway.profile.xp[9] == 3)
step(rollAway, 61)
rollAway.draw(99)
precondition(rollAway.etherUp && rollAway.profile.xp[9] == 7 && rollAway.profile.money == 800)
step(rollAway, 61)
tap(rollAway, 15)
tap(rollAway, 36)
tap(rollAway, 15)
precondition(rollAway.profile.money == 700 && rollAway.profile.progress.rolls == 3)
tap(rollAway, 53)
tap(rollAway, 15)
tap(rollAway, 18)
tap(rollAway, 15)
precondition(rollAway.race == .divine && rollAway.mode == .risk)
tap(rollAway, 53)
precondition(rollAway.mode == .races && rollAway.profile.money == 700)
tap(rollAway, 15)
tap(rollAway, 36)
tap(rollAway, 15)
precondition(rollAway.profile.money == 550 && rollAway.profile.progress.rolls == 3)
let beginner = Arena()
beginner.profile.money = 249
tap(beginner, 15)
tap(beginner, 15)
precondition(beginner.profile.money == 249)
tap(beginner, 53)
tap(beginner, 32)
tap(beginner, 19)
tap(beginner, 36)
precondition(beginner.profile.money == 249 && beginner.profile.suit == .linen)
print(
  "OK • Race odds, paid replacement, warnings, cancellation, XP, awakening and first-roll reserve")

let armory = Arena()
try armory.configureSlots(directory.appendingPathComponent("new"))
tap(armory, 18)
armory.profile.active = .fire
armory.profile.ranks[1] = 10
armory.profile.money = 10000
let baseHit = armory.profile.dmg(.fire)
for k: UInt16 in [32, 23, 36, 25, 36, 3, 36] { tap(armory, k) }
precondition(armory.mode == .abyss && !armory.apex && armory.profile.money == 10000)
for k: UInt16 in [53, 21, 36, 22, 36, 53] { tap(armory, k) }
precondition(
  armory.profile.money == 4400 && armory.profile.suit == .solar && armory.profile.seal == .ward)
precondition(armory.profile.dmg(.fire) > baseHit)
armory.pos = V2(0, 20)
armory.hurt(20)
precondition(abs(armory.hp - (100 - 20 * armory.profile.difficulty * 0.6 * 0.82)) < 0.001)
tap(armory, 34)
for k: UInt16 in [32, 19, 36, 28, 36, 36, 36, 21, 36, 53] { tap(armory, k) }
precondition(armory.profile.money == 2750 && armory.profile.seal == .ward)
for k: UInt16 in [37, 19] { tap(armory, k) }
precondition(armory.profile.suit == .linen && armory.profile.wardrobe.crests.isEmpty)
for k: UInt16 in [37, 18, 32, 19, 36, 53] { tap(armory, k) }
precondition(armory.profile.money == 2750 && armory.profile.seal == .bloom)
armory.pos = V2(0, 20)
armory.safe = 2
armory.hp = 40
step(armory, 60)
precondition(abs(armory.hp - 44) < 0.001)
print("OK • Armor stats, combat, seal swapping, costs, per-suit sockets and isolated saves")

tap(armory, 34)
armory.profile.journey5.defeated = Set(0..<3)
armory.profile.kills = 620
func throne(_ g: Arena) {
  tap(g, 32)
  tap(g, 3)
  tap(g, 36)
  precondition(g.apex && g.monsters.count == 1 && g.monsters[0].kind == .nadir)
}
throne(armory)
precondition(
  armory.monsters[0].life == Breed.giant.life * armory.profile.healthFactor
    * armory.profile.difficulty * 20)
armory.hurt(9999)
precondition(armory.mode == .fallen)
tap(armory, 36)
throne(armory)
tap(armory, 34)
precondition(
  armory.monsters.count == 105 && armory.profile.wardrobe.victories == 0
    && armory.profile.money == 2750)
for victory in 1...2 {
  throne(armory)
  let beforeRank = armory.profile.ranks[1]
  let beforeWeapon = armory.profile.level(armory.profile.weapon)
  for phase in 1...4 {
    precondition(armory.trial?.phase == phase)
    armory.hit(0, 9_999_999, .fire)
    if phase == 4 { break }
    step(armory, 1)
    let beforeShield = armory.monsters[0].life
    precondition(armory.trial?.stars.count == 2)
    for _ in 0..<2 {
      armory.hit(0, 9999, .fire)
      precondition(armory.monsters[0].life == beforeShield)
      armory.pos = armory.trial!.stars.first!
      step(armory, 1)
    }
    armory.hit(0, 100, .fire)
    precondition(armory.monsters[0].life == beforeShield - 300)
  }
  armory.claimThrone()
  precondition(
    armory.profile.ranks[1] == beforeRank + 200
      && armory.profile.level(armory.profile.weapon) == beforeWeapon + 200)
  precondition(armory.mode == .victory && armory.profile.wardrobe.victories == victory)
  precondition(armory.profile.money == (victory == 1 ? 52750 : 62750))
  tap(armory, 36)
  tap(armory, 37)
  tap(armory, 18)
  precondition(armory.profile.suit == .abyss && armory.profile.seal == .zenith && armory.inTown)
}
print(
  "OK • Nadir unlock, retreat, defeat, 20× HP, every shield and triple damage, first and repeat rewards"
)
throne(armory)
armory.hit(0, 9_999_999, .fire)
step(armory, 1)
let firstStars = armory.trial!.stars
armory.trial!.starTime = 0.005
step(armory, 1)
precondition(armory.hp < 100 && armory.trial!.stars.count == 2 && armory.trial!.stars != firstStars)
tap(armory, 34)
let hero = Arena()
hero.profile.kills = 620
hero.profile.ranks[9] = 20
hero.profile.progress.awakened = true
hero.profile.active = .aether
hero.profile.progress.race = .divine
hero.profile.owned.append(.cleaver)
hero.profile.weapon = .cleaver
hero.profile.log.levels[11] = 10
hero.profile.journey5.runes[11] = 0
hero.profile.journey5.defeated = Set(0..<3)
hero.profile.journey5.potions = [50, 50, 50]
hero.profile.journey5.relic = 0
hero.profile.journey5.lock = true
hero.profile.wardrobe.suits.insert(.solar)
hero.profile.wardrobe.active = .solar
hero.profile.wardrobe.crests.insert(.bloom)
hero.profile.wardrobe.sockets[3] = .bloom
throne(hero)
hero.key(hero.attackKey)
var elapsed = 0
for frame in 0..<(60 * 600) where hero.playing {
  elapsed = frame
  if let star = hero.trial?.stars.min(by: { length($0 - hero.pos) < length($1 - hero.pos) }) {
    hero.cam = yaw(star - hero.pos)
    hero.key(13)
    hero.key(2, false)
  } else {
    hero.cam = yaw(hero.monsters[0].pos - hero.pos)
    hero.key(13, false)
    hero.key(2)
  }
  if frame % 10 == 0 {
    for k in skillKeys + [3] { tap(hero, k) }
    if hero.hp < 55 { tap(hero, 18) }
    if hero.ward < 1 { tap(hero, 20) }
    if hero.fury < 1 { tap(hero, 19) }
  }
  step(hero, 1)
}
print(
  "Nadir", elapsed / 60, "s", hero.mode, "life", hero.hp, "phase", hero.trial?.phase ?? 0, "boss",
  hero.monsters.first?.life ?? 0, "potions", hero.profile.journey5.potions)
precondition(hero.mode == .victory && hero.profile.wardrobe.victories == 1)

let minePath = directory.appendingPathComponent("seven")
let mines = Arena()
try mines.configureSlots(minePath)
let suite = "ro.kitsu.test." + UUID().uuidString
let preferences = UserDefaults(suiteName: suite)!
defer { preferences.removePersistentDomain(forName: suite) }
mines.languageChanged = { Language.write(preferences) }
let initial = Quest.all[1].title
precondition(initial == "Două tăișuri")
tap(mines, 17)
Language.english = false
Language.read(preferences)
precondition(
  Language.english && World.regions[0].name == "Maple Valley" && Quest.all[1].title == "Two blades")
precondition(
  Power.aether.name == "Aether" && Suit.solar.title == "Solar Fire" && Race.human.name == "Human")
tap(mines, 18)
tap(mines, 35)
tap(mines, 17)
precondition(!Language.english && Quest.all[1].title == initial && Quest.switches[1] == "Lună")
tap(mines, 53)
tap(mines, 11)
tap(mines, 12)
tap(mines, 36)
precondition(mines.selected == .brand && mines.profile.weapon == .staff && !mines.canBuy)
tap(mines, 53)
for o in Ore.allCases {
  tap(mines, 46)
  tap(mines, [UInt16(12), 13, 14][o.i])
  precondition(mines.minedTarget?.mineral == o)
}
mines.monsters = []
for i in 0..<6 {
  tap(mines, 46)
  tap(mines, UInt16(250 + i))
  precondition(mines.minedTarget?.zone == i)
  for v in Vein.all where v.zone == i {
    let behind = v.pos + World.lateral(i) * (v.id.isMultiple(of:2) ? 2.45 : -2.45)
    precondition(length(World.limit(behind)-v.pos) > 1.7)
    let approach = v.pos - World.lateral(i) * (v.id % 2 == 0 ? 2.25 : -2.25)
    mines.pos = World.limit(approach)
    precondition(mines.nearestVein?.id == v.id)
    let n = mines.profile.stock[v.mineral.i]
    if !mines.holdingPick {tap(mines,11)}
    precondition(mines.holdingPick)
    mines.shoot(true)
    mines.shoot(false)
    step(mines, 24)
    precondition(mines.rockLife(v)==v.capacity-mines.profile.pick.damage)
    mines.key(13)
    step(mines, 1)
    mines.key(13,false)
    precondition(mines.extraction==nil && mines.profile.stock[v.mineral.i]==n)
    mines.pos=approach
    mines.shoot(true)
    for _ in 0..<13000 {
      mines.tick(1/60)
      if mines.oreCooldown[v.id]>0 {break}
    }
    mines.shoot(false)
    step(mines,20)
    precondition(mines.extraction==nil && mines.profile.stock[v.mineral.i]>=n+v.coreCount)
    precondition((8...10).contains(mines.digging.haul.values.reduce(0,+)-v.coreCount))
  }
}
precondition(mines.profile.mine.broken==12)
mines.profile.stock = [8,8,8] // Fixed starting inventory for the recipe tests.
tap(mines, 34)
tap(mines, 11)
for w in [Weapon.brand, .fists, .reaver] {
  let stock = mines.profile.stock
  tap(mines, weaponKeys[w.i])
  tap(mines, 36)
  tap(mines, 36)
  precondition(mines.profile.weapon == w && mines.forgeFlash > 0)
  step(mines, 90)
  tap(mines, 36)
  for o in Ore.allCases {
    precondition(mines.profile.stock[o.i] == stock[o.i] - w.recipe[o.i])
  }
}
precondition(mines.profile.stock == [2, 2, 4] && mines.profile.money == 1000)
tap(mines, 32)
precondition(mines.profile.level(.reaver) == 2)
tap(mines, 53)
tap(mines, 37)
tap(mines, 19)
precondition(mines.profile.stock == [0, 0, 0] && mines.profile.owned == [.staff])
tap(mines, 37)
tap(mines, 18)
precondition(
  mines.profile.stock == [2, 2, 4] && mines.profile.weapon == .reaver
    && mines.profile.level(.reaver) == 2)
let forgeDuel = Arena()
forgeDuel.monsters = []
forgeDuel.pos = V2(0, -31)
forgeDuel.addFoe(.brute, V2(0, -34))
forgeDuel.addFoe(.brute, V2(0, -39))
forgeDuel.monsters[0].life = 10000
forgeDuel.profile.active = .wind
forgeDuel.profile.ranks[0] = 1
forgeDuel.profile.weapon = .brand
let baseJade = forgeDuel.profile.weaponDamage
forgeDuel.weaponImpact(0)
precondition(forgeDuel.monsters[0].life == 10000 - baseJade - (baseJade * 0.65).rounded())
forgeDuel.profile.weapon = .fists
forgeDuel.hp = 48
for _ in 0..<3 { forgeDuel.weaponImpact(0) }
precondition(forgeDuel.hp == 54 && forgeDuel.punches == 0)
forgeDuel.profile.weapon = .reaver
forgeDuel.weaponImpact(0)
precondition(
  forgeDuel.monsters[1].ice > 1 && forgeDuel.monsters[1].life < forgeDuel.monsters[1].maxLife)
print(
  "OK • Language switching and restore, 6 mines, 12 veins, crafting, forge stats, inventory and upgrades"
)

precondition(
  Weapon.allCases.count == 24 && Power.allCases.count == 19 && Race.allCases.count == 18
    && Realm.all.count == 6)
let duel8 = Arena()
duel8.monsters = []
duel8.pos = V2(0, -28)
duel8.addFoe(.king, V2(0, -34))
duel8.monsters[0].life = 100000
duel8.monsters[0].maxLife = 100000
precondition(duel8.useWeapon)
duel8.equip(.bow)
tap(duel8, duel8.attackKey)
step(duel8, 1)
precondition(duel8.bolts.first?.weapon == .bow && duel8.bolts.first?.hostile == false)
step(duel8, 12)
precondition(duel8.monsters[0].life == 100000 - duel8.profile.weaponDamage)
duel8.profile.active = .wyrm
duel8.profile.ranks[15] = 20
duel8.profile.weaponMode = false
let basicPower = duel8.profile.dmg(.wyrm)
let interval = duel8.attackInterval
duel8.profile.weapon = .zenith
duel8.profile.log.levels[20] = 10
duel8.profile.journey5.runes[20] = 0
precondition(duel8.profile.dmg(.wyrm) == basicPower && duel8.attackInterval == interval)
let axeDamage = duel8.profile.weaponDamage
duel8.profile.ranks[15] = 1
precondition(duel8.profile.weaponDamage == axeDamage)
duel8.profile.ranks[15] = 20
duel8.shoot(true)
var comboSeen = false
for _ in 0..<82 {
  step(duel8, 1)
  if duel8.bolts.contains(where: { $0.finisher && $0.power == .wyrm && $0.weapon == nil }) {
    comboSeen = true
  }
}
duel8.shoot(false)
precondition(comboSeen)
tap(duel8, 21)
precondition(duel8.useWeapon && duel8.attackRange == Weapon.zenith.range && duel8.power == .wyrm)
tap(duel8, 6)
precondition(duel8.dragon.grab?.id == duel8.monsters.first?.id && duel8.dragon.grab != nil)
tap(duel8, 34)
tap(duel8, 15)
tap(duel8, 48)
tap(duel8, 22)
precondition(duel8.choice == .oracle)
tap(duel8, 48)
tap(duel8, 20)
precondition(duel8.choice == .kitsune)
tap(duel8, 48)
precondition(duel8.choice == .human)
tap(duel8, 53)
tap(duel8, 5)
tap(duel8, 48)
precondition(duel8.powerOffset == 0)
tap(duel8, 48)
tap(duel8, 22)
precondition(duel8.preview == .wyrm)
tap(duel8, 53)
let legendsSave = directory.appendingPathComponent("six-gates.json")
let pilgrim = Arena(legendsSave)
pilgrim.profile.money = 100000
for land in Realm.all {
  let w = land.signature
  precondition(!w.crafted && w.secret && w.cost > 0 && w.vendor?.i == land.i)
  tap(pilgrim, 11)
  if pilgrim.weaponOffset == 0 { tap(pilgrim, 48) }
  tap(pilgrim, numberKeys[land.i])
  precondition(pilgrim.selected == w && !pilgrim.canBuy)
  tap(pilgrim, 36)
  precondition(!pilgrim.profile.owned.contains(w))
  tap(pilgrim, 53)
  tap(pilgrim, 31)
  tap(pilgrim, 48)
  if land.i >= 3 { tap(pilgrim, 48) }
  tap(pilgrim, numberKeys[land.i % 3])
  tap(pilgrim, 36)
  precondition(pilgrim.trackedPoint == land.door)
  pilgrim.pos = World.limit(land.door)
  precondition(pilgrim.nearDoor?.i == land.i)
  tap(pilgrim, 36)
  precondition(pilgrim.realm?.i == land.i)
  precondition(length(land.limit(land.stall) - land.stall) < 0.15)
  pilgrim.trade()
  precondition(!pilgrim.profile.owned.contains(w))
  pilgrim.pos = land.limit(land.stall)
  tap(pilgrim, 36)
  precondition(pilgrim.mode == .merchant && pilgrim.nearVendor?.i == land.i)
  let money = pilgrim.profile.money
  pilgrim.profile.money = w.cost - 1
  tap(pilgrim, 36)
  precondition(pilgrim.mode == .merchant && !pilgrim.profile.owned.contains(w))
  pilgrim.profile.money = money
  tap(pilgrim, 36)
  precondition(
    pilgrim.profile.money == money - w.cost && pilgrim.profile.weapon == w && pilgrim.useWeapon)
  tap(pilgrim, 36)
  tap(pilgrim, 36)
  precondition(
    pilgrim.profile.money == money - w.cost && pilgrim.profile.owned.filter { $0 == w }.count == 1)
  pilgrim.monsters = []
  for point in land.locks {
    pilgrim.pos = land.limit(point)
    step(pilgrim, 1)
  }
  pilgrim.pos = land.shrine
  tap(pilgrim, 36)
  precondition(pilgrim.monsters.first?.kind == land.boss)
  pilgrim.safe = 10
  step(pilgrim, 98)
  precondition(pilgrim.expedition!.pattern > 0)
  pilgrim.profile.active = .prism
  pilgrim.profile.ranks[12] = 5
  if pilgrim.useWeapon { tap(pilgrim, 21) }
  let baseHP = pilgrim.monsters[0].life
  tap(pilgrim, 23)
  let hitOne = pilgrim.monsters[0].life
  precondition(hitOne < baseHP)
  tap(pilgrim, 23)
  precondition(pilgrim.monsters[0].life == hitOne)
  tap(pilgrim, 22)
  precondition(
    pilgrim.monsters[0].life < hitOne && pilgrim.weaponTimers.allSatisfy { $0 > 0 }
      && !pilgrim.useWeapon)
  precondition(pilgrim.trails.count == 2)
  pilgrim.hit(0, 5_000_000, nil)
  precondition(pilgrim.expedition!.won && pilgrim.profile.journey5.defeated.contains(land.i))
  if land.i >= 3 { precondition(pilgrim.profile.relic == 2) }
  tap(pilgrim, 34)
  tap(pilgrim, 11)
  precondition(pilgrim.selected == w && pilgrim.canBuy)
  tap(pilgrim, 32)
  precondition(pilgrim.profile.level(w) == 2 + land.boss.levels)
  tap(pilgrim, 36)
  tap(pilgrim, 53)
  precondition(Arena(legendsSave).useWeapon)
}
tap(pilgrim, 21)
let restored8 = Arena(legendsSave)
precondition(!restored8.useWeapon && restored8.profile.journey5.defeated.count == 6)
precondition(restored8.profile.owned.filter { $0.vendor != nil }.count == 6)
print(
  "OK • Separate attacks without a power, combo, page controls, six real gates, all exclusive purchases, 12 skills, upgrades and 6 guardians"
)

let frontierFile = directory.appendingPathComponent("frontier.json")
let frontier = Arena(frontierFile)
frontier.profile.money = 80000
frontier.profile.active = .chrono
frontier.profile.ranks[Power.chrono.i] = 20
let races = (0..<1000).map(Race.draw)
for r in Race.allCases { precondition(races.filter { $0 == r }.count == r.weight) }
tap(frontier, 35)
tap(frontier, 48)
precondition(frontier.mode == .camera)
tap(frontier, 124)
tap(frontier, 313)
tap(frontier, 315)
tap(frontier, 321)
precondition(
  frontier.opts.lens.sensitivity == 110 && frontier.opts.lens.zoom == 105
    && frontier.opts.lens.field == 54 && frontier.opts.lens.invert)
precondition(Arena(frontierFile).opts.lens.effective == -1.1)
tap(frontier, 53)
for d in Domain.allCases {
  tap(frontier, 31)
  precondition(frontier.mode == .worlds)
  tap(frontier, numberKeys[d.i])
  tap(frontier, 36)
  precondition(frontier.inTown && frontier.land == d && frontier.monsters.count >= 50)
  for v in d.stations + d.camps + d.locals {
    let delta = length(d.limit(v) - v)
    precondition(delta < 2.9, "\(d.name) \(v) blocked by \(delta)")
  }
  for p in d.peaks {
    precondition(d.elevation(p.position) > 25)
  }
  for j in 0..<8 {
    tap(frontier, 46)
    tap(frontier, numberKeys[j])
    precondition(frontier.playing && frontier.trackedPoint == (d.stations + d.camps)[j])
  }
  frontier.pos = d.throne
  tap(frontier, 36)
  precondition(!frontier.monsters.contains { $0.kind == d.enemy })
  tap(frontier, 34)
  tap(frontier, 38)
  if d == .kitsu { tap(frontier, 48) }
  precondition(frontier.mode == .contracts)
  tap(frontier, 36)
  precondition(frontier.trackedPoint == d.locals[0])
  frontier.pos = d.limit(d.locals[0])
  tap(frontier, 36)
  tap(frontier, 36)
  precondition(frontier.trackedPoint == d.stations[0])
  for p in d.peaks {
    frontier.pos = d.limit(p.position)
    let cash = frontier.profile.money
    tap(frontier, 36)
    tap(frontier, 36)
    precondition(frontier.profile.money == cash + 550)
  }
  precondition(frontier.done(0))
  for i in frontier.monsters.indices.filter({ !frontier.monsters[$0].kind.boss }).prefix(
    frontier.huntQuota)
  {
    frontier.hit(i, 1e8, nil)
  }
  precondition(frontier.done(1))
  frontier.pos = d.limit(d.throne)
  tap(frontier, 36)
  tap(frontier, 36)
  precondition(frontier.monsters.filter { $0.kind == d.enemy }.count == 1)
  frontier.safe = 10
  step(frontier, 110)
  precondition(!frontier.fieldHazards.isEmpty)
  frontier.hit(frontier.monsters.firstIndex { $0.kind == d.enemy }!, 1e8, nil)
  precondition(frontier.done(2))
  tap(frontier, 34)
  for k in 0...2 {
    frontier.pos = d.limit(d.locals[k])
    tap(frontier, 36)
    precondition(frontier.mode == .contracts && frontier.boardChoice == k)
    tap(frontier, 36)
    precondition(frontier.profile.saga.claimed.contains(frontier.contractID(k)))
  }
  precondition(frontier.profile.weapon == d.trophy && frontier.profile.owned.contains(d.trophy))
  tap(frontier, 40)
  tap(frontier, 48)
  tap(frontier, numberKeys[d.i])
  precondition(frontier.mode == .awaken)
  if d == .coral { precondition(frontier.requirement(1) != nil) }
  frontier.profile.log.levels[d.trophy.i] = 10
  let price = frontier.awakeningCost
  let balance = frontier.profile.money
  tap(frontier, 36)
  precondition(
    frontier.playing && frontier.profile.money == balance - price && frontier.profile.awakened(d.i))
  let restored = Arena(frontierFile)
  precondition(restored.land == d && restored.profile.awakened(d.i))
  precondition(restored.dawn)
  for peak in 0...2 {
    tap(frontier, 46)
    tap(frontier, UInt16(340 + peak))
    precondition(
      frontier.playing && frontier.safe > 0 && length(frontier.pos - d.peaks[peak].position) < 6)
  }
  frontier.pos = d.camps[2]
  frontier.monsters = []
  frontier.addFoe(.brute, frontier.pos + V2(0, 4))
  let testTarget = frontier.monsters.count - 1
  frontier.monsters[testTarget].life = 1e6
  frontier.monsters[testTarget].maxLife = 1e6
  let oldLife = frontier.monsters.last!.life
  frontier.hp = 33
  tap(frontier, numberKeys[6 + d.i])
  precondition(frontier.awakeningTimers[d.i] > 0)
  precondition(d.i == 0 ? frontier.hp == 78 : frontier.monsters.last!.life < oldLife)
  tap(frontier, 23)
  tap(frontier, 22)
  precondition(frontier.weaponTimers.allSatisfy { $0 > 0 })
}
precondition(Arena(frontierFile).profile.saga.claimed.count == 9)
print(
  "OK • 3 cities, 9 quests, 24 routes, 3 new weapon kits and awakenings, rare rolls, camera settings and dimension saves"
)
func landscapeArea(_ rim: (V2) -> Float) -> Double {
  let samples = 4096
  var sum = 0.0
  for i in 0..<samples {
    let r = Double(rim(dir(tau * Float(i) / Float(samples))))
    sum += r * r
  }
  return Double.pi * sum / Double(samples)
}
let oldMapArea = landscapeArea { v in
  let a = yaw(v)
  return 132 + 6 * sin(7 * a) + 4 * cos(13 * a)
}
for d in Domain.allCases {
  let factor = landscapeArea(d.rim) / oldMapArea
  precondition(factor > 1.65)
  print("Area relative to version 8", d.name, factor)
}
let reloaded9 = Arena(frontierFile)
reloaded9.profile.weapon = .coral
precondition(
  reloaded9.profile.ascRace && reloaded9.profile.ascArm && reloaded9.profile.ascSpell(.chrono))
reloaded9.profile.weapon = .staff
reloaded9.profile.progress.race = .leviathan
precondition(
  !reloaded9.profile.ascRace && !reloaded9.profile.ascArm && !reloaded9.profile.ascSpell(.aurora))
tap(reloaded9, 35)
tap(reloaded9, 48)
tap(reloaded9, 28)
tap(reloaded9, 36)
precondition(reloaded9.opts.lens.effective == 1 && reloaded9.opts.lens.field == 52)
tap(reloaded9, 53)
tap(reloaded9, 31)
tap(reloaded9, 48)
tap(reloaded9, 36)
precondition(reloaded9.atHome && reloaded9.gatePin != nil)

// 9.1: enumerate every ticket for each rarity floor, including simultaneous guarantees.
let raceFloors: [(Int, Tier, Int)] = [
  (1, .common, 1000), (49, .common, 1000), (50, .mythic, 139), (100, .mythic, 139),
  (150, .divine, 19), (151, .common, 1000), (300, .celestial, 9), (500, .cosmic, 4),
  (750, .supreme, 1), (1500, .supreme, 1),
]
for (number, floor, count) in raceFloors {
  var sample = Profile()
  sample.ledger.raceRolls = number - 1
  let pool = sample.racePool
  precondition(pool.total == count)
  let draws = (0..<pool.total).map { pool.pick($0) }
  for r in Race.allCases {
    let allowed = r.tier.rawValue >= floor.rawValue
    precondition(draws.filter { $0 == r }.count == (allowed ? r.weight : 0))
    precondition((pool.chance(r) == "0%") == !allowed)
  }
}
let powerFloors: [(Int, Tier, Int)] = [
  (1, .common, 100), (49, .common, 100), (50, .mythic, 10), (100, .mythic, 10), (150, .divine, 5),
  (151, .common, 100), (300, .divine, 5), (450, .divine, 5),
]
for (number, floor, count) in powerFloors {
  var sample = Profile()
  sample.progress.rolls = number - 1
  sample.money = 200000
  let pool = sample.powerPool
  precondition(pool.total == count)
  var tally = [Power: Int]()
  for t in 0..<pool.total {
    var trial = sample
    let item = trial.roll(t)!
    precondition(trial.progress.rolls == number && trial.money == sample.money - sample.price)
    tally[item, default: 0] += 1
  }
  for item in Power.allCases {
    precondition(tally[item, default: 0] == (item.tier.rawValue >= floor.rawValue ? item.odds : 0))
  }
}
let updateFolder = directory.appendingPathComponent("solar91")
let solar = Arena()
try solar.configureSlots(updateFolder)
tap(solar, 18)
solar.profile.progress.rolls = 149
solar.profile.active = .fire
solar.profile.ranks[1] = 4
solar.profile.progress.race = .angel
solar.profile.ledger.raceRolls = 749
solar.profile.money = 0
tap(solar, 5)
tap(solar, 15)
precondition(solar.profile.progress.rolls == 149 && solar.power == .fire)
solar.profile.money = 20000
let balance91 = solar.profile.money - solar.profile.price
solar.draw(0)
precondition(
  solar.power?.tier == .divine && solar.profile.progress.rolls == 150
    && solar.profile.money == balance91)
solar.draw(0, consent: true)
precondition(solar.profile.progress.rolls == 150 && solar.profile.ledger.raceRolls == 749)
tap(solar, 53)
tap(solar, 15)
tap(solar, 15)
precondition(solar.mode == .risk)
tap(solar, 53)
precondition(solar.profile.money == balance91 && solar.profile.ledger.raceRolls == 749)
tap(solar, 15)
tap(solar, 36)
precondition(solar.race == .primordial && solar.profile.money == balance91 - 150)
tap(solar, 53)
tap(solar, 37)
tap(solar, 19)
precondition(solar.profile.ledger.raceRolls == 0 && solar.profile.progress.rolls == 0)
tap(solar, 37)
tap(solar, 18)
precondition(solar.profile.ledger.raceRolls == 750 && solar.profile.progress.rolls == 150)
solar.sail(.solar)
solar.profile.saga.hunted[2] = solar.huntQuota
solar.profile.saga.beacons.formUnion([6, 7, 8])
solar.profile.wardrobe.suits.insert(.abyss)
solar.profile.wardrobe.active = .abyss
solar.profile.wardrobe.crests.insert(.zenith)
solar.profile.wardrobe.sockets[4] = .zenith
func solarRematch() {
  solar.pos = Domain.solar.throne
  tap(solar, 36)
  let boss = solar.monsters.firstIndex { $0.kind == .emperor && $0.life > 0 }!
  solar.hit(boss, 100_000_000, nil)
  solar.hit(boss, 100_000_000, nil)
  tap(solar, 34)
}
solarRematch()
precondition(solar.profile.ledger.cores == 0 && !solar.profile.ascArmor)
tap(solar, 40)
tap(solar, 48)
tap(solar, 21)
tap(solar, 36)
precondition(solar.mode == .awaken && !solar.profile.ascArmor)
tap(solar, 53)
tap(solar, 37)
tap(solar, 19)
tap(solar, 37)
tap(solar, 18)
solarRematch()
precondition(solar.profile.ledger.cores == 1)
let oldDefense = solar.profile.protection
let oldCoins = solar.profile.money
tap(solar, 32)
tap(solar, 48)
precondition(solar.mode == .awaken && solar.boardChoice == 3)
tap(solar, 36)
precondition(solar.playing && solar.profile.ascArmor && solar.profile.ledger.cores == 0)
precondition(solar.profile.seal == .zenith && solar.profile.money == oldCoins)
precondition(abs(solar.profile.protection - oldDefense * 0.75) < 0.0001)
solar.pos = V2(0, -36)
tap(solar, 29)
solar.hurt(30)
let blocked91 = solar.shieldHP
precondition(blocked91 > 0 && blocked91 < 75 && solar.hp == 100)
tap(solar, 29)
precondition(solar.shieldHP == blocked91)
solar.safe = 0
solar.hurt(
  (blocked91 + 10)
    / (solar.profile.difficulty * solar.profile.attackFactor * solar.profile.protection * 0.60))
precondition(abs(solar.hp - 90) < 0.01 && solar.shieldHP == 0)
tap(solar, 34)
tap(solar, 29)
solar.shieldTick(8)
precondition(solar.shieldHP == 0 && solar.shieldTime == 0)
solarRematch()
precondition(solar.profile.ledger.cores == 1)
tap(solar, 40)
tap(solar, 48)
tap(solar, 21)
tap(solar, 36)
precondition(solar.mode == .awaken && solar.profile.ledger.cores == 1)
tap(solar, 53)
tap(solar, 32)
tap(solar, 18)
tap(solar, 36)
tap(solar, 53)
precondition(!solar.profile.ascArmor)
tap(solar, 37)
tap(solar, 19)
precondition(
  !solar.profile.ascArmor && solar.profile.ledger.cores == 0
    && solar.profile.ledger.awakened.isEmpty)
tap(solar, 37)
tap(solar, 18)
precondition(solar.profile.ledger.cores == 1 && solar.profile.ledger.awakened == [.abyss])
print(
  "OK • 9.1 exact pity pools, price, cancellation, rematches, cores, armor, shield absorption and save isolation"
)

// 10.0 • Exercise real input paths, a pre-update save, and the independent character slots.
do {
  let files = GameFiles(directory: directory.appendingPathComponent("heroes"))
  var old = Profile()
  old.hero10 = nil
  old.kills = 42
  old.money = 5000
  old.active = .aether
  old.ranks[9] = 20
  old.progress.awakened = true
  old.progress.race = .primordial
  try old.save(files.path(0))
  let game = Arena()
  try game.configureSlots(files.directory)
  tap(game, 18)
  precondition(game.profile.training.level == 1 && game.profile.training.available == 15)
  precondition(game.profile.training.races.count == 3 && game.profile.training.powers.count == 3)
  tap(game, 24)
  precondition(game.mode == .hero)
  tap(game, 1)
  tap(game, 21)
  tap(game, 1)
  tap(game, 405)
  tap(game, 419)
  precondition(
    game.profile.training.stats == [0, 15, 0, 0, 0, 0] && game.profile.training.available == 0)
  tap(game, 53)
  tap(game, 15)
  game.draw(0, consent: true)
  step(game, 65)
  tap(game, 53)
  tap(game, 5)
  game.draw(0, consent: true)
  step(game, 65)
  tap(game, 53)
  precondition(game.race == .human && game.power == .wind)
  let money = game.profile.money
  tap(game, 120)
  tap(game, 18)
  tap(game, 1)
  precondition(game.replacing)
  tap(game, 53)
  precondition(game.profile.training.races[0] == .primordial)
  tap(game, 36)
  tap(game, 21)
  tap(game, 36)
  precondition(game.etherUp && game.race == .primordial && !game.useWeapon)
  precondition(
    game.profile.money == money && game.profile.progress.rolls == 1
      && game.profile.ledger.raceRolls == 1)
  tap(game, 24)
  tap(game, 37)
  tap(game, 19)
  precondition(game.profile.training.races[0] == nil && game.profile.training.powers[0] == nil)
  tap(game, 37)
  tap(game, 18)
  precondition(
    game.race == .primordial && game.etherUp && game.profile.training.powers[0] == .aether)
  game.pos = game.land.locals[0]
  tap(game, 36)
  precondition(game.mode == .contracts)
  tap(game, 3)
  precondition(game.profile.training.hunt?.quota == 10)
  game.pos = V2(0, -28)
  game.monsters = []
  for n in 0..<10 {
    game.addFoe(.oni, V2(0, -31))
    game.hit(n, 100000, .aether)
    if n == 4 { precondition(files.valid(0)?.training.hunt?.progress == 5) }
  }
  precondition(game.profile.training.level == 1 && game.profile.training.hunt?.done == true)
  game.pos = game.land.locals[1]
  tap(game, 36)
  tap(game, 3)
  precondition(game.profile.training.level == 6 && game.profile.training.available == 75)
  precondition(game.profile.training.rank(.primordial) == 3 && game.profile.training.hunt == nil)
  tap(game, 36)
  tap(game, 3)
  precondition(game.profile.training.hunt?.quota == 15 && game.profile.training.hunt?.progress == 0)
  precondition(files.valid(0)?.training.level == 6)
  game.profile.training.level = 999
  game.questReward(1250, "")
  precondition(game.profile.training.level == 1000 && game.profile.training.xp == 0)
  precondition(game.profile.training.available == 14985)
  let before = game.profile.weaponDamage
  let spell = game.profile.dmg(.aether)
  precondition(game.profile.training.spend(.melee, 6000))
  precondition(!game.profile.training.spend(.melee, 1))
  precondition(game.profile.weaponDamage > before && game.profile.dmg(.aether) == spell)
  precondition(game.profile.training.spend(.stamina, 5000))
  game.retry()
  precondition(game.stamina == 25100 && game.profile.staminaRate == 45)
  var bad = game.profile
  bad.training.races.removeLast()
  try bad.save(files.path(2))
  precondition(files.valid(2) == nil)
  bad = game.profile
  bad.training.stats[0] = 5001
  try bad.save(files.path(2))
  precondition(files.valid(2) == nil)
  print(
    "OK • Legacy save, loadouts, gacha, free equips, hunt persistence, XP, point and level caps")
}

do {
  for w in Weapon.allCases {
    let game = Arena()
    game.monsters = []
    game.equip(w)
    game.pos = V2(0, -30)
    let ranged = [Weapon.bow, .crossbow, .hourglass, .falcon].contains(w)
    // Leave space for a launched arrow to remain in flight for more than one frame.
    game.addFoe(.brute, V2(0, ranged ? -42 : -32))
    game.monsters[0].life = 50000
    game.monsters[0].maxLife = 50000
    tap(game, game.attackKey)
    step(game, 1)
    if ranged {
      precondition(!w.melee && game.bolts.first?.weapon == w)
    } else {
      precondition(w.melee && game.bolts.isEmpty && game.stamina < 100)
      precondition(game.monsters[0].life == 50000 && game.pendingStrike != nil)
    }
    step(game, 20)
    precondition(game.monsters[0].life < 50000, w.name)
  }
  let game = Arena()
  game.equip(.sword)
  game.pos = V2(0, -30)
  game.monsters = []
  game.addFoe(.oni, V2(0, -39))
  game.addFoe(.oni, V2(0, -28))
  game.addFoe(.oni, V2(0, -32))
  tap(game, game.attackKey)
  step(game, 1)
  game.monsters[2].pos = V2(0, -40)
  step(game, 15)
  precondition(game.monsters.allSatisfy { $0.life == $0.maxLife })
  game.stamina = 0
  game.shot = 0
  tap(game, 56)
  tap(game, game.attackKey)
  step(game, 1)
  precondition(game.dash <= 0 && game.pendingStrike == nil)
  step(game, 105)
  precondition(game.stamina >= 20)
  let prior = game.stamina
  tap(game, 56)
  precondition(game.dash > 0 && game.stamina == prior - 20)
  print("OK • 20 melee weapons, four ranged weapons, reach, timing, stamina, recovery and dodge")
}

do {
  let game = Arena()
  game.profile.training.level = 500
  let inactiveAttack = game.profile.dmg(.fire)
  precondition(game.profile.training.spend(.attack, 5000))
  precondition(game.profile.dmg(.fire) == 2 * inactiveAttack)
  game.profile.training.level = 1000
  game.equip(.bow)
  let arrowDamage = game.profile.weaponDamage
  precondition(game.profile.training.spend(.melee, 5000))
  precondition(game.profile.weaponDamage == arrowDamage)
  precondition(game.profile.training.spend(.defense, 5000))
  game.pos = V2(0, -32)
  game.hurt(10)
  precondition(abs(game.hp - 95.5) < 0.01)
  game.profile.training.bonusPoints = 5000
  precondition(game.profile.training.spend(.race, 5000))
  precondition(game.profile.dmg(.fire) == 3 * inactiveAttack)
  game.retry()
  game.profile.training = HeroProgress()
  let q = Quest.all[0]
  game.pos = q.pos
  game.profile.log.quests[0].started = true
  game.profile.log.quests[0].points = q.count
  for _ in 0..<2 {
    tap(game, 36)
    tap(game, 36)
  }
  precondition(game.profile.training.level == 2 && game.profile.training.xp == 50)
  game.profile.saga.hunted[0] = game.huntQuota
  game.pos = game.land.locals[1]
  for _ in 0..<2 {
    tap(game, 36)
    tap(game, 36)
  }
  precondition(game.profile.training.level == 8 && game.profile.training.xp == 50)
  game.profile.training.races[0] = .primordial
  tap(game, 24)
  tap(game, 1)
  precondition(game.replacing)
  tap(game, 36)
  precondition(!game.replacing && game.profile.training.races[0] == .human)
  print(
    "OK • Attack, melee and ranged separation, defense, race mastery, non-repeatable XP, slot replacement"
  )
}

do {
  func arena11(_ points: [V2] = []) -> Arena {
    let a = Arena()
    a.profile.active = .wyrm
    a.profile.ranks[15] = 450
    a.monsters = []
    a.pos = V2(28, -78)
    a.safe = 100
    for point in points {
      a.addFoe(.brute, a.pos + point)
      a.monsters[a.monsters.count - 1].life = 1e7
      a.monsters[a.monsters.count - 1].maxLife = 1e7
      a.monsters[a.monsters.count - 1].ice = 30
    }
    return a
  }
  precondition(DragonSkill.allCases.map(\.level) == [1, 100, 150, 250, 350, 450])
  for s in DragonSkill.allCases where s != .flight {
    let a = arena11([V2(0, -5)])
    a.profile.ranks[15] = s.level - 1
    tap(a, skillKeys[s.rawValue])
    precondition(a.cooldowns[s.rawValue] == 0 && !a.dragon.active)
    a.profile.ranks[15] = s.level
    tap(a, skillKeys[s.rawValue])
    let remaining = a.cooldowns[s.rawValue]
    precondition(remaining == s.recovery && a.dragon.active)
    tap(a, skillKeys[s.rawValue])
    precondition(a.cooldowns[s.rawValue] == remaining && (s != .alpha || a.hybrid))
  }
  let fly = arena11()
  fly.profile.ranks[15] = 449
  tap(fly, 3)
  precondition(!fly.flight && fly.nova == 0 && fly.stamina == 100)
  fly.profile.ranks[15] = 450
  tap(fly, 3)
  step(fly, 65)
  precondition(fly.flight && fly.dragonLift == 7 && fly.stamina < 94)
  fly.key(30)
  fly.key(13)
  step(fly, 67)
  fly.clearInput()
  precondition((15...16).contains(fly.dragonLift) && fly.pos.y < -97)
  fly.key(33)
  step(fly, 32)
  fly.clearInput()
  precondition(fly.dragonLift < 12)
  tap(fly, 3)
  step(fly, 90)
  precondition(!fly.flight && fly.dragonLift == 0)
  tap(fly, 3)
  fly.stamina = 0.1
  step(fly, 8)
  precondition(!fly.flight)
  let toss = arena11([V2(0, -8), V2(0, 5)])
  tap(toss, 6)
  step(toss, 48)
  precondition(toss.altitude(of: toss.monsters[0]) > 10 && toss.altitude(of: toss.monsters[1]) == 0)
  step(toss, 52)
  precondition(
    toss.dragon.grab == nil && toss.monsters[0].life < 1e7 && toss.monsters[1].life == 1e7)
  let barrage = arena11([V2(0, -10), V2(0, 6)])
  tap(barrage, 7)
  step(barrage, 31)
  precondition(barrage.dragon.shots.count >= 4 && barrage.dragon.barrage > 0)
  step(barrage, 110)
  let projectileDamage = (barrage.dragonDamage * 1.12).rounded()
  precondition(barrage.dragon.shots.isEmpty && barrage.dragon.barrage == 0)
  precondition(
    barrage.monsters[0].life == 1e7 - 12 * projectileDamage && barrage.monsters[1].life == 1e7)
  let rush = arena11([V2(0, -3), V2(2, -8), V2(-3, -16), V2(1, 4), V2(10, -12)])
  tap(rush, 8)
  step(rush, 22)
  precondition(rush.pos.y < -94 && rush.dragon.hitIDs.count == 3)
  precondition(
    rush.monsters.prefix(3).allSatisfy { $0.life == 1e7 - (rush.dragonDamage * 4.7).rounded() })
  precondition(rush.monsters.suffix(2).allSatisfy { $0.life == 1e7 })
  let breath = arena11([V2(0, -7), V2(0, -32), V2(9, -8)])
  tap(breath, 9)
  step(breath, 19)
  precondition(!breath.dragon.fire && breath.monsters.allSatisfy { $0.life == 1e7 })
  step(breath, 51)
  precondition(
    breath.dragon.fire && breath.monsters[0].life < 1e7 && breath.monsters[1].life < 1e7
      && breath.monsters[2].life == 1e7)
  breath.cam = pi / 4
  step(breath, 105)
  precondition(breath.dragon.beam == 0 && breath.monsters[2].life < 1e7)
  let alpha = arena11([V2(-3, -3), V2(2, -7), V2(0, 4)])
  alpha.equip(.sword)
  tap(alpha, 17)
  step(alpha, 65)
  precondition(alpha.alpha && !alpha.useWeapon && alpha.dragon.size == 1)
  alpha.shoot(true)
  step(alpha, 1)
  alpha.shoot(false)
  precondition(alpha.dragon.cuts.count == 1 && alpha.bolts.isEmpty && alpha.pendingStrike == nil)
  precondition(
    alpha.monsters.prefix(2).allSatisfy { $0.life < 1e7 } && alpha.monsters[2].life == 1e7)
  tap(alpha, 17)
  step(alpha, 31)
  precondition(!alpha.alpha && alpha.dragon.size == 0)
  tap(alpha, 3)
  tap(alpha, 7)
  step(alpha, 5)
  tap(alpha, 34)
  precondition(!alpha.dragon.active && alpha.inTown)
  print(
    "OK • Dragon skill gates, flight, stamina, toss, 12 impacts, rush, aimed beam, Alpha claws and reset"
  )
}
do {
  let root11 = directory.appendingPathComponent("11")
  try FileManager.default.createDirectory(at: root11, withIntermediateDirectories: true)
  let files11 = GameFiles(directory: root11)
  let a = Arena()
  try a.configureSlots(root11)
  a.loadSlot(0)
  a.profile.active = .fire
  a.profile.ranks[1] = 20
  a.profile.kills = 4
  a.monsters = []
  a.addFoe(.wing, V2(0, -25))
  a.addFoe(.drake, V2(0, -35))
  a.hit(0, 1e8, nil)
  precondition(a.profile.drops.contains(.wind) && a.profile.owned.contains(.bow))
  precondition(a.profile.ranks[1] == 23 && a.profile.level(.staff) == 4)
  a.hit(1, 1e8, nil)
  precondition(a.profile.drops.contains(.wyrm) && a.profile.owned.contains(.axe))
  precondition(a.profile.ranks[1] == 43 && a.profile.level(.staff) == 24)
  precondition(files11.valid(0)?.drops == [.wind, .wyrm])
  tap(a, 5)
  tap(a, 48)
  tap(a, 22)
  precondition(a.preview == .wyrm)
  tap(a, 14)
  precondition(a.confirmDrop == .wyrm && a.power == .fire)
  tap(a, 14)
  precondition(a.power == .wyrm && !a.useWeapon && a.profile.ranks[15] == 1)
  precondition(files11.valid(0)?.drops == [.wind] && a.profile.progress.rolls == 0)
  let base = a.profile.weaponDamage
  let power = a.profile.dmg(.wyrm)
  a.battleReward(.nadir)
  precondition(a.profile.ranks[15] == 201 && a.profile.level(.staff) == 224)
  precondition(a.profile.weaponDamage > base && a.profile.dmg(.wyrm) > power)
  for _ in 0..<2 { a.battleReward(.nadir) }
  a.profile.money = 90000
  tap(a, 11)
  tap(a, 32)
  precondition(a.profile.money == 90000)
  a.save()
  let check = files11.valid(0)!
  precondition(check.ranks[15] == 500 && check.level(.staff) == 500 && check.xp[15] == 0)
  precondition(!files11.exists(1))
  if let path = ProcessInfo.processInfo.environment["KITSU_TEST_PROFILE"] {
    try FileManager.default.copyItem(at: URL(fileURLWithPath: path), to: files11.path(1))
    let rawSave = try JSONDecoder().decode(Profile.self, from: Data(contentsOf: files11.path(1)))
    let old = files11.valid(1)!
    let b = Arena()
    try b.configureSlots(root11)
    b.loadSlot(1)
    precondition(b.profile.training.stats == old.training.stats && b.profile.kills == old.kills)
    precondition(b.profile.ranks == old.ranks && b.profile.weapon == old.weapon)
    if let hero = rawSave.hero10, hero.stats == [5000, 5000, 5000, 5000, 5000] {
      precondition(b.profile.training.available == hero.available)
      precondition(b.hp == 25100 && b.stamina == 25100)
      precondition(b.profile.training.stats == [5000, 5000, 5000, 5000, 5000, 5000])
    }
    if b.isDragon && old.ranks[15] >= DragonSkill.alpha.level {
      tap(b, 17)
      precondition(b.alpha)
      step(b, 7)
      tap(b, 17)
      precondition(b.hybrid)
      tap(b, 3)
      step(b, 71)
      precondition(b.hybrid && b.flight == (old.ranks[15] >= DragonSkill.flight.level))
    }
    b.save()
    let reloaded = files11.valid(1)!
    precondition(reloaded.training.powers == old.training.powers && reloaded.ranks == old.ranks)
    precondition(reloaded.saga.powers == old.saga.powers && reloaded.saga.races == old.saga.races)
    precondition(
      reloaded.saga.weapons == old.saga.weapons && reloaded.ledger.awakened == old.ledger.awakened)
    precondition(reloaded.owned == old.owned && reloaded.wardrobe.suits == old.wardrobe.suits)
    precondition(reloaded.difficultyMode == old.difficultyMode)
    for mode in Difficulty.allCases {
      let check = Arena()
      check.profile = old
      check.profile.difficultyMode = mode
      check.profile.saga.home = Domain.solar.i
      let hp = check.profile.healthLimit
      check.hp = hp
      check.monsters = []
      check.pos = V2(0, -40)
      check.fieldHazards = [Danger(center: check.pos, radius: 2, delay: 0)]
      check.frontierTick(0.01)
      let aurex = hp - check.hp
      check.retry()
      check.trial = Trial(saved: [], nadir: true, stars: [V2(12, 0)], starTime: 0)
      check.addFoe(.nadir, V2(0, -10))
      check.nadirTick(0.01)
      let nova = hp - check.hp
      precondition(
        abs(aurex - min(hp, check.profile.enemyDamage(38, boss: true, trial: false))) < 0.01)
      precondition(
        abs(nova - min(hp, check.profile.enemyDamage(145, boss: true, trial: true))) < 0.01)
      print("Balance", mode.rawValue, "HP", hp, "Aurex area hit", aurex, "Nadir nova", nova)
    }
    if old.active == .wyrm && old.ranks[Power.wyrm.i] == Profile.cap {
      for reduction: Float in [0, 0.9, 0.55] {
        let sim = Arena()
        sim.profile = old
        sim.profile.saga.home = Domain.solar.i
        sim.retry()
        sim.pos = V2(0, -44)
        sim.monsters = []
        let hp = sim.hp
        let raw = sim.profile.enemyDamage(38, boss: true, trial: false)
        if reduction > 0 { tap(sim, 17) }
        if reduction == 0.55 { tap(sim, 17) }
        sim.fieldHazards = [Danger(center: sim.pos, radius: 2, delay: 0)]
        sim.frontierTick(0.01)
        precondition(abs(hp - sim.hp - min(hp, raw * (1 - reduction))) < 0.01)
        print("Aurex hit", sim.transformed ? sim.dragon.form.name : "base", hp - sim.hp)
      }
      if old.weapon == .sunfall {
        let sim = Arena()
        sim.profile = old
        sim.retry()
        sim.pos = V2(0, -44)
        sim.monsters = []
        sim.equip(old.weapon)
        sim.addFoe(.brute, sim.pos + V2(0, -3))
        sim.monsters[0].ice = 30
        sim.monsters[0].maxLife = 12_000_000
        sim.monsters[0].life = 12_000_000
        print("Sundown at level", old.level(old.weapon), "old base", old.weaponTechniqueDamage)
        for n in 1...3 {
          let before = sim.monsters[0].life
          tap(sim, sim.attackKey)
          step(sim, 30)
          let damage = before - sim.monsters[0].life
          print("Sundown hit", n, damage)
          precondition(damage == old.weaponDamage * (n == 3 ? 2 : 1))
        }
      }
    }
    print("OK • Existing profile copy loaded, played and reloaded •", old.kills, "kills")
  }
  print("OK • Normal / boss drops, two-step claim, active levels, 500 cap, save and reload")
}
do {
  let game = Arena()
  game.profile.training.level = 1000
  precondition(game.hp == 100 && game.stamina == 100)
  game.hp = 73
  game.stamina = 45
  tap(game, 24)
  tap(game, 126)
  precondition(game.statRow == Attribute.health.rawValue)
  tap(game, 123)
  tap(game, 49)
  precondition(game.hp == 78 && game.profile.healthLimit == 105 && game.stamina == 45)
  tap(game, 125)
  precondition(game.statRow == 0)
  tap(game, 408)
  precondition(game.stamina == 50 && game.profile.staminaLimit == 105)
  tap(game, 423)
  tap(game, 411)
  precondition(game.profile.healthLimit == 25100 && game.profile.staminaLimit == 25100)
  precondition(game.hp == 25073 && game.stamina == 25045 && game.profile.training.available == 5000)
  tap(game, 423)
  precondition(game.profile.training.available == 5000)
  tap(game, 53)
  step(game, 6)
  precondition(game.hp > 25073 && game.hp < 25100)
  game.profile.journey5.potions[0] = 2
  game.drink(0)
  precondition(game.hp == 25100 && game.profile.journey5.potions[0] == 1)
  game.potionCD = 0
  game.drink(0)
  precondition(game.profile.journey5.potions[0] == 1)
  game.pos = V2(0, -40)
  game.hurt(10)
  precondition(game.hp == 25090)
  game.heal(1)
  precondition(game.hp == 25091)
  game.profile.progress.race = .phoenix
  game.hp = 12549
  game.monsters = []
  step(game, 60)
  precondition(game.hp == 12550)
  tap(game, 34)
  precondition(game.hp == 25100 && game.stamina == 25100)
  let saved = directory.appendingPathComponent("v111.json")
  try game.profile.save(saved)
  let loaded = Arena(saved)
  precondition(
    loaded.hp == 25100 && loaded.stamina == 25100 && loaded.profile.training.available == 5000)
  var legacy = Profile()
  legacy.training.stats = [0, 0, 10, 0, 0]
  try legacy.save(saved)
  let legacyGame = Arena(saved)
  precondition(legacyGame.profile.training.stats == [0, 0, 10, 0, 0, 0])
  precondition(
    legacyGame.stamina == 150 && legacyGame.hp == 100 && legacyGame.profile.training.available == 5)
  legacy.training.stats = [5000, 5000, 5000, 5000, 5000]
  legacy.training.bonusPoints = 24985
  try legacy.save(saved)
  let maxed = Arena(saved)
  precondition(maxed.hp == 25100 && maxed.stamina == 25100 && maxed.profile.training.available == 0)
  try maxed.profile.save(saved)
  let twice = Arena(saved)
  precondition(
    twice.profile.training.bonusPoints == 29985 && twice.profile.training.stats.count == 6)
  print("OK • Health and stamina per point, HUD actions, healing, limits, respawn and migration")
}

do {
  func drake() -> Arena {
    let g = Arena()
    g.profile.active = .wyrm
    g.profile.ranks[15] = 450
    g.monsters = []
    g.pos = V2(0, -33)
    return g
  }
  let solo = drake()
  let pair = drake()
  for a in [solo, pair] {
    tap(a, 17)
    step(a, 9)
    precondition(a.alpha && !a.hybrid)
    if a === pair { tap(a, 17) }
    step(a, 61)
    precondition(a.transformed && !a.useWeapon && a.dragon.size == 1)
    tap(a, 3)
    a.key(13)
    step(a, 76)
    a.clearInput()
  }
  precondition(solo.alpha && pair.hybrid && !pair.alpha)
  precondition(solo.playerVelocity == pair.playerVelocity && solo.pos == pair.pos)
  precondition(pair.stamina == solo.stamina && pair.dragonLift == solo.dragonLift)
  precondition(length(pair.playerVelocity) > 24.9 && pair.dragonLift == 7)
  precondition(length(xz(pair.muzzle) - pair.pos) < 2 && pair.muzzle.y > 11)
  pair.addFoe(.oni, pair.pos + V2(0, -6))
  pair.monsters[0].life = 1e6
  pair.monsters[0].maxLife = 1e6
  pair.shoot(true)
  step(pair, 1)
  pair.shoot(false)
  precondition(pair.monsters[0].life < 1e6 && pair.dragon.cuts.count == 1 && pair.bolts.isEmpty)
  tap(pair, 9)
  step(pair, 34)
  precondition(pair.dragon.fire && pair.flight && pair.hybrid)
  tap(pair, 17)
  step(pair, 27)
  precondition(pair.flight && !pair.transformed && pair.dragon.size == 0)
  step(pair, 44)
  tap(pair, 17)
  step(pair, 22)
  tap(pair, 17)
  precondition(pair.alpha && !pair.hybrid)
  step(pair, 44)
  tap(pair, 17)
  step(pair, 6)
  tap(pair, 17)
  precondition(pair.hybrid && pair.flight)
  tap(pair, 34)
  precondition(!pair.transformed && !pair.flight && !pair.dragon.active)
  let locked = drake()
  locked.profile.ranks[15] = 349
  tap(locked, 17)
  tap(locked, 17)
  precondition(!locked.transformed)
  let paused = drake()
  tap(paused, 17)
  tap(paused, 53)
  tap(paused, 53)
  tap(paused, 17)
  precondition(paused.alpha && !paused.hybrid)
  print(
    "OK • Single T, rapid TT, pause, late taps, level gate, equal flight, claws, beam, midair swaps and reset"
  )
}

do {
  let root = directory.appendingPathComponent("difficulty")
  let storage = GameFiles(directory: root)
  var legacy = Profile()
  legacy.journey5.hard = true
  try legacy.save(storage.path(0))
  legacy.journey5.hard = false
  try legacy.save(storage.path(1))
  precondition(storage.valid(0)?.difficultyMode == .hard)
  precondition(storage.valid(1)?.difficultyMode == .normal)
  let game = Arena()
  try game.configureSlots(root)
  game.loadSlot(2)
  precondition(game.profile.difficultyMode == .normal)
  let life = game.monsters[0].maxLife
  game.monsters[0].life = life * 0.375
  tap(game, 35)
  let cycle: [(Difficulty, Float)] = [
    (.hard, 4), (.hardcore, 8), (.doomsday, 20), (.baby, 0.5), (.normal, 1),
  ]
  for (mode, scale) in cycle {
    tap(game, 3)
    let p = game.profile
    precondition(p.difficultyMode == mode && p.difficulty == scale)
    precondition(p.autoAim == (mode == .baby))
    precondition(storage.valid(2)?.difficultyMode == mode)
    precondition(abs(game.monsters[0].maxLife - life * scale) < 0.002)
    precondition(abs(game.monsters[0].life - life * scale * 0.375) < 0.002)
    precondition(p.enemyDamage(12, boss: false, trial: false) == 12 * scale)
    precondition(p.enemyDamage(35, boss: true, trial: true) == 35 * scale)
    precondition(p.nadirLife == 900000 * scale)
    game.addFoe(.king, V2(0, -35))
    precondition(game.monsters.removeLast().life == Breed.king.life * scale)
  }
  tap(game, 123)
  precondition(game.profile.autoAim)
  tap(game, 124)
  tap(game, 123)
  tap(game, 53)
  game.pos = V2(0, -32)
  tap(game, 35)
  for key: UInt16 in [3, 123, 124] { tap(game, key) }
  precondition(game.profile.autoAim)
  precondition(
    storage.valid(0)?.difficultyMode == .hard && storage.valid(1)?.difficultyMode == .normal)
  let reload = Arena()
  try reload.configureSlots(root)
  reload.loadSlot(2)
  precondition(reload.profile.autoAim && reload.monsters[0].maxLife == life / 2)
  print(
    "OK • Five settings, legacy switches, HP ratios, respawns, input, town lock and slot isolation")
}

do {
  let game = Arena()
  game.pos = V2(0, -42)
  game.monsters = []
  var lastFraction: Float = 1
  var lastDamage: Float = 0
  for points in [0, 1, 100, 1000, 2500, 5000] {
    game.profile.training.stats[Attribute.health.rawValue] = points
    let limit = game.profile.healthLimit
    game.hp = limit
    game.safe = 0
    game.hurt(27, from: .king)
    let loss = limit - game.hp
    precondition(loss > lastDamage && loss / limit < lastFraction)
    lastFraction = loss / limit
    lastDamage = loss
    game.hp = limit
    game.safe = 0
    game.hurt(27, from: .brute)
    precondition(game.hp == limit - 27)
  }
  precondition(abs(lastDamage - 3064.5) < 0.01)
  let limit = game.profile.healthLimit
  // A boss and a mob shoot together, then despawn before their projectiles arrive.
  for kind in [Breed.drake, .wing] {
    game.addFoe(kind, game.pos + V2(0, -5))
    game.monsters[0].wind = 0.01
    game.monsters[0].focus = game.pos
    game.monstersTick(0.02)
    game.monsters = []
  }
  precondition(game.bolts.count == 6)
  let shots = game.bolts
  for kind in [Breed.drake, .wing] {
    game.bolts = [shots.first(where: { $0.source == kind })!]
    game.bolts[0].pos = xyz(game.pos, 1)
    game.hp = limit
    game.safe = 0
    game.projectiles(0.01)
    precondition(limit - game.hp == (kind == .drake ? 1362 : 12))
  }
  game.hp = limit
  game.safe = 0
  game.ward = 3
  game.shieldHP = 75
  game.hurt(12, from: .drake)
  precondition(abs(limit - game.hp - (1362 * 0.45 - 75)) < 0.01)
  let left = game.hp
  game.hurt(145, from: .nadir)
  precondition(game.hp == left && game.shieldHP == 0)
  game.ward = 0
  game.safe = 0
  game.hp = limit
  game.fieldHazards = [Danger(center: game.pos, radius: 2, delay: 0)]
  game.frontierTick(0.01)
  precondition(limit - game.hp == 2724)
  game.hp = limit
  game.safe = 0
  game.trial = Trial(saved: [])
  game.addFoe(.aster, game.pos + V2(0, -6))
  game.trial!.hazards = [Danger(center: game.pos, radius: 2, delay: 0)]
  game.trialTick(0.01)
  precondition(abs(limit - game.hp - 3972.5) < 0.01)
  print("OK • Boss damage at 100–25,100 HP, mixed projectiles, ward, shield, iframes and hazards")
}

do {
  func practice(_ mode: Difficulty = .baby, _ offset: V2 = V2(0, 2)) -> Arena {
    let a = Arena()
    a.profile.difficultyMode = mode
    a.profile.journey5.lock = true
    a.profile.active = .wyrm
    a.profile.ranks[15] = 500
    a.pos = V2(0, -50)
    a.cam = 0
    a.monsters = []
    a.addFoe(.brute, a.pos + offset)
    a.monsters[0].ice = 20
    a.monsters[0].life = 1e7
    a.monsters[0].maxLife = 1e7
    return a
  }
  for mode in Difficulty.allCases {
    let a = practice(mode)
    a.equip(.sword)
    tap(a, a.attackKey)
    step(a, 24)
    precondition((a.monsters[0].life < 1e7) == (mode == .baby))
    precondition(a.cam == 0 && a.locked)
    let toss = practice(mode)
    tap(toss, 6)
    precondition((toss.dragon.grab != nil) == (mode == .baby))
    let claw = practice(mode)
    tap(claw, 17)
    tap(claw, claw.attackKey)
    step(claw, 1)
    precondition((claw.monsters[0].life < 1e7) == (mode == .baby))
  }
  let rush = practice(.baby, V2(0, 10))
  tap(rush, 8)
  step(rush, 22)
  precondition(rush.pos.y > -40 && rush.monsters[0].life < 1e7)
  let beam = practice(.baby, V2(0, 28))
  tap(beam, 9)
  step(beam, 40)
  precondition(beam.monsters[0].life < 1e7 && beam.aimID == beam.monsters[0].id)
  beam.monsters[0].pos = beam.pos + V2(26, 0)
  let before = beam.monsters[0].life
  step(beam, 14)
  precondition(beam.monsters[0].life < before && beam.cam == 0)
  let barrage = practice(.baby, V2(0, 12))
  tap(barrage, 7)
  step(barrage, 2)
  precondition(xz(barrage.dragon.shots.first!.end) == barrage.monsters[0].pos)
  let ranged = practice(.baby, V2(0, 10))
  ranged.equip(.bow)
  ranged.addFoe(.oni, ranged.pos + V2(0, -11))
  step(ranged, 1)
  precondition(ranged.bolts.isEmpty && ranged.aimID == ranged.monsters[0].id)
  tap(ranged, ranged.attackKey)
  step(ranged, 1)
  precondition(ranged.bolts.first?.target == ranged.monsters[0].id)
  ranged.monsters[0].life = 0
  step(ranged, 1)
  precondition(ranged.aimID == ranged.monsters[0].id)
  ranged.pos = World.spawn
  step(ranged, 1)
  precondition(ranged.aimID == nil)
  print(
    "OK • Baby Mode auto-aim, melee contact, Shift Lock, bows, both-direction claw and skill targeting"
  )
}

do {
  let powers = Power.allCases
  for (index, p) in (powers + [.aether]).enumerated() {
    var build = Profile()
    build.progress.awakened = index == powers.count
    let other: Power = p == .fire ? .wind : .fire
    build.ranks[other.i] = 55
    let fixedDamage = build.dmg(other)
    var last: Float = 0
    var at20: Float = 0
    for rank in 1...Profile.cap {
      build.ranks[p.i] = rank
      let damage = build.dmg(p)
      precondition(damage > last && build.dmg(other) == fixedDamage)
      if rank == 20 { at20 = build.masteryMultiplier(p) }
      last = damage
    }
    precondition(abs(build.masteryMultiplier(p) / at20 - 5.8) < 0.0001)
  }
  print("OK • Independent damage growth for every rank of", powers.count, "powers plus Aether Ω")
}

do {
  let curve: [(Int, Float, Float, Float)] = [
    (350, 0.25, 0.75, 0), (425, 0.4, 0.825, 0.15), (500, 0.55, 0.9, 0.3),
  ]
  for (rank, hybrid, alpha, bonus) in curve {
    for form in [DragonForm.alpha, .hybrid] {
      let a = Arena()
      a.profile.active = .wyrm
      a.profile.ranks[Power.wyrm.i] = rank
      a.profile.saga.powers.insert(Power.wyrm.i)
      a.monsters = []
      a.pos = V2(0, -42)
      let base = a.profile.dmg(.wyrm)
      precondition(a.dragonReduction == 0 && a.dragonDamage == base)
      tap(a, 17)
      if form == .hybrid { tap(a, 17) }
      let reduction = form == .hybrid ? hybrid : alpha
      precondition(a.dragon.form == form && abs(a.dragonReduction - reduction) < 0.0001)
      precondition(abs(a.dragonDamage / base - 1.65 * (1 + bonus)) < 0.0001)
      precondition(a.powerDamage(.wind) == a.profile.dmg(.wind))
      a.hurt(80, from: .king)
      precondition(abs(a.hp - (100 - 80 * (1 - reduction))) < 0.001)
      let hp = a.hp
      a.safe = 0
      a.shieldHP = 90
      a.hurt(80, from: .brute)
      precondition(a.hp == hp && abs(a.shieldHP - (90 - 80 * (1 - reduction))) < 0.001)
      a.addFoe(.brute, a.pos + V2(0, -4))
      a.monsters[0].life = 1e7
      a.monsters[0].maxLife = 1e7
      a.monsters[0].ice = 10
      tap(a, a.attackKey)
      step(a, 1)
      let after = a.monsters[0].life
      precondition(1e7 - after == (a.dragonDamage * 1.34).rounded())
      a.invoke(2)
      precondition(after - a.monsters[0].life == (a.dragonDamage * 19).rounded())
      step(a, 65)
      tap(a, 17)
      precondition(!a.transformed && a.dragonReduction == 0 && a.dragonDamage == base)
    }
  }
  print(
    "OK • Alpha and Hybrid at 350, 425 and 500, bosses, shield order, claw, awakening and revert")
}

do {
  let swords: [Weapon] = [.sword, .cleaver, .brand, .petals, .zenith, .coral, .sunfall]
  for w in Weapon.allCases {
    let a = Arena()
    a.equip(w)
    let sword = swords.contains(w)
    precondition(
      a.profile.weaponDamage == (a.profile.weaponTechniqueDamage * (sword ? 1.5 : 1)).rounded())
    guard sword else { continue }
    a.pos = V2(0, -42)
    a.monsters = []
    for side: Float in [0, 0.4] {
      a.addFoe(.brute, a.pos + V2(side, -w.range))
      a.monsters[a.monsters.count - 1].ice = 30
      a.monsters[a.monsters.count - 1].maxLife = 1e6
      a.monsters[a.monsters.count - 1].life = 1e6
    }
    var first: Float = 0
    for n in 1...3 {
      let before = a.monsters[0].life
      tap(a, a.attackKey)
      step(a, 30)
      let dealt = before - a.monsters[0].life
      if n == 1 { first = dealt }
      precondition(dealt > 0 && a.combo == n % 3)
      precondition(abs(dealt - first * (n == 3 ? 2 : 1)) <= 1)
    }
    precondition(a.monsters[1].life < 1e6)
    tap(a, a.attackKey)
    step(a, 30)
    precondition(a.combo == 1)
    let foes = a.monsters
    a.monsters = []
    tap(a, a.attackKey)
    step(a, 30)
    precondition(a.combo == 1)
    step(a, 108)
    precondition(a.combo == 0)
    a.monsters = foes
    tap(a, a.attackKey)
    step(a, 30)
    precondition(a.combo == 1)
    a.equip(.bow)
    precondition(a.combo == 0)
  }
  print(
    "OK • Seven swords, damage, multi-target strikes, finisher, misses, timeout and weapon switch")
}

do {
  func practiceDragon(_ form: DragonForm, _ points: [V2] = []) -> Arena {
    let a = Arena()
    a.profile.active = .wyrm
    a.profile.ranks[Power.wyrm.i] = 500
    a.monsters = []
    a.pos = V2(0, -44)
    a.safe = 50
    tap(a, 17)
    if form == .hybrid { tap(a, 17) }
    step(a, 65)
    for offset in points {
      a.addFoe(.brute, a.pos + offset)
      let j = a.monsters.count - 1
      a.monsters[j].ice = 30
      a.monsters[j].life = 1e7
      a.monsters[j].maxLife = 1e7
    }
    return a
  }
  for form in [DragonForm.alpha, .hybrid] {
    let center = V2(0, -10)
    let r: Float = form == .alpha ? 18 : 15
    let a = practiceDragon(form, [center, center + V2(r - 0.5, 0), center + V2(-r - 0.5, 0)])
    let power = a.dragonDamage
    tap(a, 7)
    let rain = a.dragon.shower!
    precondition(a.cooldowns[1] == 8 && rain.center == a.monsters[0].pos && rain.radius == r)
    precondition(a.dragon.barrage == 0 && a.dragon.shots.isEmpty)
    step(a, 12)
    precondition(a.monsters.allSatisfy { $0.life == 1e7 })
    a.cam = pi
    tap(a, 17)
    tap(a, 7)
    precondition(!a.transformed && a.dragon.barrage == 0 && a.cooldowns[1] < 8)
    step(a, 220)
    let waves: Float = form == .alpha ? 7 : 6
    let drops = waves * (power * (form == .alpha ? 2.15 : 2)).rounded()
    let total = drops + (power * (form == .alpha ? 4.8 : 4)).rounded()
    precondition(a.monsters.prefix(2).allSatisfy { $0.life == 1e7 - total })
    precondition(a.monsters[2].life == 1e7 && a.dragon.shower == nil)

    let b = practiceDragon(form, [center])
    tap(b, 6)
    let slam = b.dragon.slam!
    precondition(b.cooldowns[0] == 5 && b.dragon.grab == nil)
    precondition(slam.radius == (form == .alpha ? 14 : 11))
    step(b, 13)
    precondition(b.dragon.diving && b.dragonLift > 5 && b.monsters[0].life == 1e7)
    tap(b, 8)
    tap(b, 17)
    precondition(b.currentForm == form && b.dragon.rush == 0)
    b.monsters[0].ice = 0.55
    while b.dragon.diving && b.t < 3 { step(b, 1) }
    let remaining = 1e7 - (power * (form == .alpha ? 9 : 7)).rounded()
    precondition(length(b.pos - slam.land) < 0.001 && b.dragonLift == 0)
    precondition(b.monsters[0].life == remaining && b.monsters[0].ice > 1.5)
    step(b, 42)
    precondition(b.dragon.slam == nil && b.monsters[0].life == remaining)
    tap(b, 17)
    tap(b, 6)
    precondition(b.dragon.grab == nil && !b.transformed)

    let flying = practiceDragon(form)
    tap(flying, 3)
    step(flying, 70)
    tap(flying, 7)
    tap(flying, 6)
    precondition(flying.dragon.shower != nil && flying.dragon.diving)
    precondition(flying.dragon.slam?.initialHeight == 7)
    step(flying, 100)
    precondition(flying.flight && flying.dragonLift == 7 && flying.dragon.slam == nil)
    tap(flying, 34)
    precondition(!flying.dragon.active && flying.inTown)

    let baby = practiceDragon(form, [V2(0, 8)])
    baby.profile.difficultyMode = .baby
    tap(baby, 7)
    tap(baby, 6)
    precondition(baby.dragon.shower!.center == baby.monsters[0].pos)
    precondition(baby.dragon.slam!.land.y > baby.pos.y)
    tap(baby, 34)
    precondition(!baby.dragon.active)
    tap(baby, 17)
    baby.cooldowns = Array(repeating: 0, count: 5)
    tap(baby, 7)
    tap(baby, 6)
    precondition(
      baby.dragon.shower == nil && baby.dragon.slam == nil && baby.cooldowns[0] == 0
        && baby.cooldowns[1] == 0)
  }
  let combo = practiceDragon(.hybrid, [V2(0, -8), V2(-3, -12), V2(3, -12)])
  tap(combo, 7)
  step(combo, 20)
  tap(combo, 6)
  step(combo, 75)
  precondition(combo.dragon.shower?.landed == 5 && combo.dragon.slam == nil)
  for foe in combo.monsters {
    let total = combo.messages.filter { $0.foe == foe.id }
    precondition(total.count == 1 && Int(total[0].value) == Int(foe.maxLife - foe.life))
  }
  let farming = practiceDragon(.alpha, [V2(0, -8), V2(-7, -11), V2(7, -11)])
  farming.profile.training.hunt = Hunt(job: 2)
  for j in farming.monsters.indices { farming.monsters[j].life = 1 }
  tap(farming, 7)
  step(farming, 220)
  precondition(farming.profile.kills == 3 && farming.profile.training.hunt?.progress == 3)
  let raid = practiceDragon(.alpha)
  raid.pos = V2(0, 8)
  raid.trial = Trial(saved: [], nadir: true, stars: [V2(10, 3)], starTime: 6)
  raid.addFoe(.nadir, V2(0, -1))
  let hp = raid.monsters[0].life
  tap(raid, 7)
  tap(raid, 6)
  step(raid, 205)
  precondition(raid.monsters[0].life == hp && !raid.trial!.stars.isEmpty)
  print(
    "OK • Fire Shower rings, fixed damage, Dragon Slam impact, flight, cooldowns, town, Baby Mode and Nadir shield"
  )
}

do {
  let root = directory.appendingPathComponent("detail-options")
  try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
  let a = Arena()
  try a.configureSlots(root)
  a.loadSlot(0)
  precondition(a.opts.detailedMeshes)
  let colors = a.opts.vibrant
  tap(a, 35)
  tap(a, 5)
  precondition(a.mode == .settings && !a.opts.detailedMeshes && a.opts.vibrant == colors)
  let other = Arena()
  try other.configureSlots(root)
  other.loadSlot(1)
  precondition(other.opts.detailedMeshes)
  other.openSlots()
  other.loadSlot(0)
  precondition(!other.opts.detailedMeshes && other.opts.frames == 60)
  tap(other, 35)
  tap(other, 5)
  tap(other, 53)
  let check = GameFiles(directory: root)
  precondition(check.valid(0)?.log.options.detailedMeshes == true)
  other.monsters = []
  other.pos = V2(0, -50)
  other.addFoe(.roc, V2(0, -65))
  other.monsters[0].ice = 20
  step(other, 1)
  precondition(other.guardianView > 0 && other.guardianView < 0.2)
  step(other, 65)
  precondition(other.guardianView > 0.99)
  other.monsters = []
  step(other, 60)
  precondition(other.guardianView < 0.01)
  other.retry()
  precondition(other.guardianView == 0)
  print(
    "OK • Detailed meshes default, per-slot persistence, color independence and smooth camera transition"
  )
}

do {
  func field() -> Arena {
    let a = Arena()
    a.monsters = []
    a.pos = V2(28, -78)
    a.safe = 0
    return a
  }
  func fire(_ a: Arena, _ y: Float) {
    a.bolts = [Bolt(pos: xyz(a.pos, y), velocity: .zero, target: -1, power: nil)]
    a.projectiles(1 / 60)
    a.bolts = []
  }
  let a = field()
  precondition(a.attackKey == 50 && a.jumpKey == 49)
  tap(a, 49)
  precondition(a.stamina == 92 && !a.attackTap)
  step(a, 22)
  precondition((1.89...1.96).contains(a.motion.height))
  fire(a, 1.1)
  precondition(a.hp == 100)
  let previous = a.stamina
  tap(a, 49)
  tap(a, 59)
  precondition(a.stamina == previous && a.motion.slide == 0)
  step(a, 22)
  tap(a, 49)
  step(a, 9)
  precondition(a.motion.speedY > 0 && a.motion.buffered == 0)
  step(a, 52)
  precondition(!a.motion.jumping && a.motion.landing > 0)
  fire(a, 1.1)
  precondition(a.hp < 100)

  let b = field()
  let initial = b.pos
  tap(b, 59)
  precondition(b.stamina == 90)
  step(b, 10)
  precondition(b.motion.crouch > 0.99 && length(b.pos-initial) > 2)
  fire(b, 1.1)
  precondition(b.hp == 100)
  fire(b, 0.85)
  precondition(b.hp < 100)
  tap(b, 49)
  precondition(b.motion.slide == 0 && b.motion.launch > 0 && b.motion.speedY > 10)
  step(b, 6)
  precondition(length(b.playerVelocity) > 10)
  tap(b, 56)
  step(b, 4)
  precondition(b.dash > 0 && b.motion.jumping && b.safe > 0)
  b.key(2)
  step(b, 5)
  precondition(b.dashVector.x > 0.2)
  tap(b, 34)
  precondition(!b.motion.jumping && b.dash == 0 && b.motion.slide == 0)
  b.stamina = 7
  for key: UInt16 in [49, 59, 56] { tap(b, key) }
  precondition(b.stamina == 7 && !b.motion.jumping && b.motion.slide == 0 && b.dash == 0)

  for rate in [30, 60, 120] {
    let a = field()
    tap(a, 56)
    var excess: Float = 0
    while a.dash > 0 {
      let dt = 1 / Float(rate)
      a.travel(dt, .zero)
      excess += (length(a.playerVelocity)-10) * dt
    }
    precondition(abs(excess - 16 * Traversal.dashDuration) < 0.001)
  }
  let root = directory.appendingPathComponent("jump-control")
  try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
  try a.configureSlots(root)
  a.loadSlot(0)
  tap(a, 35)
  tap(a, 49)
  tap(a, 53)
  let other = Arena()
  try other.configureSlots(root)
  other.loadSlot(0)
  precondition(other.attackKey == 49 && other.jumpKey == 50)
  tap(other, 50)
  precondition(other.motion.jumping)
  other.openSlots()
  other.loadSlot(1)
  precondition(!other.motion.jumping && other.jumpKey == 49)
  print("OK • Jump, landing buffer, slide, dodge heights, directional dash at 30/60/120 Hz and per-slot controls")

  for taps in 0...2 {
    let flyer = field()
    flyer.profile.active = .wyrm
    flyer.profile.ranks[Power.wyrm.i] = 500
    for _ in 0..<taps { tap(flyer, 17) }
    step(flyer, 60)
    tap(flyer, 3)
    step(flyer, 64)
    precondition(flyer.flight && flyer.dragonLift == 7)
    flyer.lookVertical(-600)
    step(flyer, 67)
    precondition(flyer.dragonLift > 18 && flyer.dragon.wings.climb > 0.95)
    flyer.key(2)
    step(flyer, 12)
    flyer.key(2,false)
    precondition(flyer.dragon.wings.bank > 0.1 && flyer.muzzle.y.isFinite)
    step(flyer, 615)
    precondition(flyer.dragonLift == 400)
    flyer.lookVertical(810)
    step(flyer, 54)
    precondition(flyer.dragonLift < 365 && flyer.dragon.wings.dive > 0.95)
    let height = flyer.dragonLift
    tap(flyer, flyer.jumpKey)
    step(flyer, 45)
    precondition(flyer.dragonLift == height && flyer.dragon.wings.dive < 0.02)
    flyer.lookVertical(600)
    flyer.stamina = 100
    step(flyer, 460)
    precondition(flyer.dragonLift == 3)
    tap(flyer, 3)
    step(flyer, 20)
    precondition(!flyer.flight && flyer.bodyLift == 0)
    tap(flyer, 49)
    step(flyer, 14)
    if taps > 0 {
      let jumpHeight = flyer.bodyLift
      tap(flyer, 6)
      precondition(flyer.dragon.slam?.initialHeight == jumpHeight && !flyer.motion.jumping)
    }
    tap(flyer, 34)
    precondition(flyer.bodyLift == 0 && flyer.dragon.wings.target == 0)
  }
  print("OK • Winged fox, Alpha and Hybrid climb, banking, dive, altitude limits, level flight, landing and jump into Slam")
}

do {
  let coastalSave = directory.appendingPathComponent("hidden-tides.json")
  let a = Arena(coastalSave)
  func press(_ k:UInt16){tap(a,k)}
  func move(_ p:V2){
    a.playerVelocity = .zero
    a.motion = Traversal()
    a.dash = 0
    a.pos = p
    step(a,1)
  }
  for d in Domain.allCases {
    let factor = landscapeArea(d.rim)/landscapeArea(d.oldRim)
    precondition(abs(factor-10) < 0.002)
    a.sail(d)
    a.safe=5000
    for i in 0..<3 {
      let v=Domain.shrines[i]
      precondition(length(a.coastalMove(v)-v)>22.9 && length(a.flyLimit(v)-v)>22.9)
      precondition(!a.openVault(i) && !a.emptied(i))
    }
    precondition(!a.met(3))
    press(46);press(25);press(21);press(36)
    precondition(a.trackedPoint == d.guides[0] && a.playing)
    for i in 0..<4 {
      let home=d.guides[i]
      for n in i*3..<i*3+3 {
        move(home)
        let job=d.job(n)
        precondition(a.jobCount(n)==0 && !a.jobTaken(n))
        press(36)
        precondition(a.mode == .map && a.trailPage && a.trailSelection == i)
        press(36)
        precondition(a.jobTaken(n) && a.trackedPoint==job.points[0])
        for (k,p) in job.points.enumerated() {
          move(p)
          switch job.action {
          case .use: press(36)
          case .hunt:
            let j=a.monsters.indices.filter{length(a.monsters[$0].home-p)<15 && a.monsters[$0].life>0}
            precondition(j.count==4)
            for index in j {a.hit(index,1e9,nil)}
          case .jump: a.stamina=100;press(a.jumpKey);step(a,14)
          case .slide: a.stamina=100;press(59);step(a,6)
          case .dash: a.stamina=100;a.dashCD=0;press(56);step(a,1)
          case .swim: precondition(a.swimming)
          case .race:
            if k==0 {
              a.trailTick(19)
              precondition(a.jobCount(n)==0)
              step(a,1)
            }
          }
          precondition(a.jobCount(n)==(job.action == .hunt ? 4 : k+1),"Missed task \(n) point \(k)")
        }
        precondition(a.trackedPoint == home && a.jobCount(n)==job.total)
        move(home)
        let coins=a.profile.money
        press(36);press(36)
        precondition(a.jobDone(n) && a.profile.money==coins+a.questGold(n))
      }
      if i>0 {
        let c=Domain.shrines[i-1]
        precondition(a.openVault(i-1) && a.coastalMove(c)==c && a.flyLimit(c)==c)
        move(c)
        let coins=a.profile.money
        press(36);press(36)
        precondition(a.emptied(i-1) && a.profile.money==coins+8000)
      }
    }
    a.retry()
    press(46);press(25);press(21);press(3)
    precondition(a.playing && a.nearGuide==3)
    let check=Arena(coastalSave)
    precondition(check.land==d && check.met(3) && (0..<12).allSatisfy(check.jobDone))
    precondition((0..<3).allSatisfy(check.emptied))
    print("OK •",d.name,"area ratio",factor,"12 side quests, 3 sealed treasures, fast travel, save and reload")
  }
  for d in Domain.allCases {
    a.sail(d)
    let edge=Domain.shorelines[d.i].max { $0.x < $1.x }!
    move(edge+V2(999,0))
    precondition(a.swimming && abs(a.voyage.offshore-999)<0.002)
    let shore=a.voyage.beach
    move(edge+V2(1001,0))
    precondition(!a.swimming && a.pos==shore && length(a.pos) < d.rim(a.pos))
    a.pos=V2(d.rim(V2(1,0))-4,0)
    a.cam=pi/2
    a.key(13)
    step(a,94)
    a.key(13,false)
    precondition(a.swimming && a.voyage.dip>0.9)
    press(34)
    precondition(a.inTown && !a.swimming && a.voyage.dip==0)
  }
  print("OK • Crossing each beach, nearest coast distance, swimming to 999 m, rescue and reset")
}

do {
  let path = directory.appendingPathComponent("outposts.json")
  var oldProfile = Profile()
  oldProfile.treasures.insert(2)
  oldProfile.voyagesLog.plundered.insert(1)
  try oldProfile.save(path)
  let g = Arena(path)
  var ids = Set<Int>()
  for d in Domain.allCases {
    g.sail(d)
    let sites = d.outposts
    let loot = sites.flatMap { $0.loot }
    let coins = g.profile.money
    print("Survey", d.name, sites.count, loot.count, loot.map { $0.coins }.reduce(0,+))
    precondition(sites.count == 48 && loot.count == 60)
    precondition(sites.filter { $0.kind == .village }.count == 6)
    precondition(sites.filter { $0.kind == .watch }.count == 12)
    tap(g,46)
    tap(g,29)
    precondition(g.playing && g.outpostCourse != nil)
    for site in sites {
      if site.kind.charted {
        tap(g,46)
        tap(g,Outpost.keyStart + UInt16(site.id))
        precondition(g.playing && g.trackedPoint == site.center && g.trackedName == site.title)
        g.pos = site.center
        step(g,1)
        precondition(g.course == nil)
      }
      for b in site.buildings {
        precondition(length(g.coastalMove(b.position) - b.position) > b.radius - 0.01)
        g.pos = b.position + dir(b.angle) * (b.radius + 3)
        precondition(g.clearView(-dir(b.angle), 7) < 3.1)
        precondition(length(b.position) + b.radius < d.rim(b.position))
      }
      for c in site.loot {
        precondition(ids.insert(c.id).inserted && (250...3000).contains(c.coins))
        precondition(length(c.position) + 8 < d.rim(c.position))
        precondition(g.coastalMove(c.position) == c.position)
        // Approach from the street using the same input path as normal play.
        g.pos = site.point(0, site.kind == .village && c.id % 10 > 0 ? 0 : 13)
        g.playerVelocity = .zero
        g.safe = 100
        g.key(13)
        for _ in 0..<150 {
          if length(g.pos - c.position) < 2.6 { break }
          g.cam = yaw(c.position - g.pos)
          g.tick(1/60)
        }
        g.key(13,false)
        g.motion.height = 4
        precondition(g.nearbyChest == nil)
        g.motion.height = 0
        precondition(g.nearbyChest?.id == c.id && g.newPrompt != nil)
        let before = g.profile.money
        tap(g,36)
        tap(g,36)
        precondition(g.profile.money == before + c.coins && g.nearbyChest == nil && g.playing)
      }
      precondition(g.remaining(site) == 0)
    }
    let check = Arena(path)
    precondition(check.land == d && check.profile.outdoorLoot == ids)
    precondition(check.profile.treasures == [2] && check.profile.voyagesLog.plundered == [1])
    precondition(check.profile.money == coins + loot.map { $0.coins }.reduce(0,+))
    tap(g,46)
    tap(g,29)
    precondition(g.playing && g.outpostCourse == nil)
    print("OK •",d.name,"48 sites, 60 chests, map tracking, collision, payouts, repeat input, reload")
  }
  let fresh = Arena()
  precondition(ids.count == 180 && fresh.land.outposts.allSatisfy { fresh.remaining($0) == $0.loot.count })
}

do {
  let url = directory.appendingPathComponent("jade.json")
  let g = Arena(url)
  g.profile.active = .wyrm
  g.profile.ranks[Power.wyrm.i] = 500
  g.retry()
  g.safe = 0
  g.pos = Domain.haven + V2(0,-2.2)
  g.profile.voyagesLog.discovered.insert(g.trailID(3))
  tap(g,46)
  tap(g,8)
  precondition(g.playing && g.trackedPoint == Jade.door)
  g.key(13)
  for _ in 0..<510 {
    if length(g.pos - Jade.door) < 3 { break }
    g.cam = yaw(Jade.door - g.pos)
    g.tick(1/60)
  }
  g.key(13,false)
  step(g,14)
  precondition(g.caveDoor)
  let count = g.monsters.count
  tap(g,36)
  precondition(g.inCave && g.monsters.isEmpty && !g.surface)
  for k:UInt16 in [18,19,20] {
    tap(g,46)
    precondition(g.mode == .map)
    tap(g,k)
    precondition(g.playing && g.caveTarget == (k == 20 ? Jade.exit : Jade.veins[Int(k-18)].pos))
  }
  g.profile.mine.picks.insert(.eclipse)
  g.profile.mine.selected = .eclipse
  tap(g,11)
  for v in Jade.veins {
    g.pos=v.pos+V2(2.2,0)
    precondition(g.nearestVein?.id==v.id)
    g.shoot(true)
    for _ in 0..<3000 {
      g.tick(1/60)
      if g.oreCooldown[v.id]>0 {break}
    }
    g.shoot(false)
    step(g,22)
    precondition(g.oreCooldown[v.id]>34 && g.extraction==nil)
  }
  tap(g,11)
  let ore=g.profile.stock
  precondition(g.profile.mine.broken==12 && ore[0]>=12 && ore[2]>=12 && Arena(url).profile.stock==ore)
  g.pos = Jade.center
  tap(g,3)
  g.lookVertical(-600)
  step(g,300)
  precondition(g.flight && g.dragonLift == Jade.ceiling)
  tap(g,3)
  step(g,140)
  g.pos = Jade.exit - V2(4,0)
  tap(g,36)
  precondition(!g.inCave && g.monsters.count == count && g.flightCap == 400,"state \(g.inCave) \(g.monsters.count) \(count) \(g.bodyLift)")
  g.pos = Jade.door + V2(3,0)
  tap(g,36)
  tap(g,34)
  precondition(!g.inCave && g.surface && g.profile.stock == ore)
  for d in Domain.allCases {
    for r in d.rivers {
      for t in stride(from:r.start, to:r.end, by:Float(1)) {
        precondition(r.level(t+1) <= r.level(t))
        precondition(abs(d.elevation(r.point(t))-r.level(t)) < 0.35,"\(d) \(r.source) at \(t) \(d.elevation(r.point(t))) vs \(r.level(t))")
      }
    }
    for path in Domain.ascents {
      let route = path.course
      for i in 1..<route.count {
        precondition(abs(d.elevation(route[i-1])-d.elevation(route[i])) < 6)
      }
    }
  }
  print("OK • Walk from Senka, cave map, 12 deposits, reload, Dragon flight, exit, spawn, 9 rivers and mountain paths")
}

do {
  let url=directory.appendingPathComponent("workshop.json")
  let g=Arena(url)
  g.profile=Profile()
  let target=Vein.all[0]
  g.retry()
  g.monsters=[]
  g.profile.money=2000000
  tap(g,11)
  precondition(g.mode == .shop)
  tap(g,53)
  g.pos=target.pos+World.lateral(0)*2.25
  tap(g,11)
  g.shoot(true)
  step(g,8)
  g.shoot(false)
  precondition(g.rockLife(target)==10000)
  g.key(13)
  step(g,1)
  g.key(13,false)
  precondition(g.extraction==nil)
  g.shoot(true)
  g.shoot(false)
  step(g,60)
  precondition(g.rockLife(target)==9775 && g.bolts.isEmpty && g.pendingStrike==nil)
  tap(g,11)
  precondition(Arena(url).rockLife(target)==9775)
  let original=g.profile.money
  tap(g,43)
  tap(g,22)
  tap(g,36);tap(g,36)
  precondition(g.profile.pick == .iron && g.profile.money==original)
  tap(g,53)
  g.pos=Smithy.forge-V2(3,0)
  tap(g,36)
  precondition(g.mode == .workshop && g.nearForge && !g.displayedPicks.contains(.tiger))
  tap(g,22);tap(g,36)
  precondition(g.profile.money==original)
  tap(g,36)
  precondition(g.profile.pick == .eclipse && g.profile.money==original-Pick.eclipse.cost)
  tap(g,36)
  precondition(g.profile.money==original-Pick.eclipse.cost)
  var table=[Mineral:Int]()
  for i in 0..<10000 {table[Mineral.draw(i),default:0]+=1}
  precondition(table.count==10 && table[.stone]==5000 && table[.paw]==10)
  for m in Mineral.allCases {precondition(table[m]==m.weight)}
  g.profile.addOre(.jade,9)
  tap(g,48);tap(g,22)
  let balance=g.profile.money
  tap(g,36)
  precondition(g.profile.money==balance+2000 && g.profile.units(.jade)==8)
  tap(g,0);tap(g,0)
  precondition(g.profile.money==balance+18000 && g.profile.units(.jade)==0)
  g.profile.addOre(.paw,2)
  tap(g,29);tap(g,0);tap(g,0)
  precondition(g.profile.units(.paw)==2)
  tap(g,48)
  let dmg=g.profile.weaponDamage, delay=g.attackInterval
  tap(g,36);tap(g,36)
  precondition(g.profile.units(.paw)==1 && g.profile.weaponDamage==dmg*1.5 && abs(g.attackInterval*1.5-delay)<0.0001)
  tap(g,36);tap(g,36)
  precondition(g.profile.units(.paw)==1)
  g.profile.active = .fire
  g.profile.weaponMode=false
  let magic=g.attackInterval
  g.equip(.sword)
  precondition(g.profile.tigerBonus==1)
  for w in Weapon.allCases {
    g.profile.weapon=w
    g.profile.mine.imbued=[]
    let base=g.profile.weaponDamage, speed=g.attackInterval
    g.profile.mine.imbued.insert(w.i)
    precondition(g.profile.weaponDamage==base*1.5 && abs(g.attackInterval*1.5-speed)<0.0001)
  }
  g.profile.weaponMode=false
  precondition(g.attackInterval==magic)
  g.profile.weapon = .staff
  g.profile.mine.imbued=[Weapon.staff.i]
  tap(g,53)
  g.sail(.solar)
  g.pos=Smithy.hidden-V2(3,0)
  tap(g,36)
  precondition(g.mode == .workshop && g.digging.tab==3)
  tap(g,610);tap(g,36);tap(g,36)
  precondition(!g.profile.mine.picks.contains(.tiger))
  tap(g,613);tap(g,36)
  precondition(g.profile.mine.progress==0)
  tap(g,53)
  for (i,s) in TigerTrial.steps.enumerated() {
    precondition(g.profile.mine.progress==i)
    let old=g.profile.mine
    g.advanceTiger(.offering(.paw))
    precondition(g.profile.mine.count==old.count && g.profile.mine.progress==i)
    g.profile.difficultyMode = .hardcore
    switch s.goal {
    case .quarry,.ember,.titan,.eclipse:
      let v=Vein.all[i==3 ? 2:5]
      for _ in 0..<s.total {g.advanceTiger(.rock(v))}
    case .galleries:
      for v in Vein.all {g.advanceTiger(.rock(v))}
    case .tribute(let item):
      g.sail(.kitsu)
      g.pos=Smithy.forge-V2(3,0)
      tap(g,36);tap(g,613)
      g.profile.addOre(item,s.total)
      tap(g,36);tap(g,36)
      precondition(g.profile.units(item)==0)
      tap(g,53)
    case .trade:g.advanceTiger(.sale(75000))
    case .bosses:
      g.sail(.kitsu)
      for zone in World.regions {g.advanceTiger(.defeat(zone.boss))}
    case .cavern,.jade:
      g.sail(.kitsu)
      g.pos=Jade.door+V2(4,0)
      tap(g,36)
      if i==8 {for v in Jade.veins {g.advanceTiger(.rock(v))}}
      else {for _ in 0..<s.total {g.advanceTiger(.rock(Jade.veins[6]))}}
      tap(g,34)
    case .seals:
      for d in Domain.allCases {
        g.sail(d)
        g.pos=Domain.needle.position
        tap(g,36)
      }
    case .kraken:g.sail(.coral);g.advanceTiger(.defeat(.kraken))
    case .army:
      g.sail(.solar)
      for _ in 0..<s.total {g.advanceTiger(.defeat(.oni))}
    case .guardians:
      for b:Breed in [.ray,.ray,.moth,.giant] {g.advanceTiger(.defeat(b))}
    case .rulers:for d in Domain.allCases {g.sail(d);g.advanceTiger(.defeat(d.enemy))}
    case .nadir:g.advanceTiger(.defeat(.nadir))
    case .emperor:
      g.advanceTiger(.defeat(.emperor))
      precondition(g.profile.mine.progress==20)
      g.profile.difficultyMode = .doomsday
      g.monsters=[]
      g.addFoe(.emperor,g.pos+V2(4,0))
      g.hit(0,g.monsters[0].maxLife*5,nil)
    }
    precondition(g.profile.mine.progress==i+1,"Trial \(i+1) did not advance")
    g.save()
    precondition(Arena(url).profile.mine.progress==i+1)
  }
  precondition(g.profile.mine.progress==21 && g.profile.mine.valid)
  g.pos=Smithy.hidden-V2(3,0)
  g.profile.money=1199999
  tap(g,36);tap(g,36);tap(g,36)
  precondition(!g.profile.mine.picks.contains(.tiger))
  g.profile.money+=1
  tap(g,36);tap(g,36)
  precondition(g.profile.pick == .tiger && g.profile.money==0)
  let loaded=Arena(url)
  precondition(loaded.profile.pick.damage==1150 && loaded.profile.mine.valid && loaded.profile.tigerBonus==1.5)
  print("OK • Pick timing and interruption, 10 weighted drops, sales, statue on all weapons, 21 trials, hidden price, reload")
}
