import AppKit
import MetalKit

extension Controller {
  func snap(_ name: String, _ w: Int = 1584, _ h: Int = 960) {
    let d = MTLTextureDescriptor.texture2DDescriptor(
      pixelFormat: .bgra8Unorm, width: w, height: h, mipmapped: false)
    d.usage = [.renderTarget, .shaderRead]
    d.storageMode = .shared
    let texture = renderer.device.makeTexture(descriptor: d)!
    let frame = renderer.frame(texture, game)
    frame.commit()
    frame.waitUntilCompleted()
    precondition(frame.error == nil)
    var arr = [UInt8](repeating: 0, count: w * h * 4)
    texture.getBytes(&arr, bytesPerRow: 4 * w, from: MTLRegionMake2D(0, 0, w, h), mipmapLevel: 0)
    let cg = CGImage(
      width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4,
      space: CGColorSpace(name: CGColorSpace.sRGB)!,
      bitmapInfo: [
        .byteOrder32Little, CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue),
      ], provider: CGDataProvider(data: Data(arr) as CFData)!, decode: nil, shouldInterpolate: true,
      intent: .defaultIntent)!
    if name.hasPrefix("Scenic") {
      png(cg, CommandLine.arguments.last! + "/" + name + ".png")
      return
    }
    let preview = image(w, h) { ctx in
      let size = CGSize(width: w, height: h)
      ctx.draw(cg, in: Rect(origin: .zero, size: size))
      hud.render(ctx, size)
    }
    png(preview, CommandLine.arguments.last! + "/" + name + ".png")
  }
  func send(_ code: UInt16, _ down: Bool = true) {
    let e = NSEvent.keyEvent(
      with: down ? .keyDown : .keyUp, location: .zero, modifierFlags: [], timestamp: 0,
      windowNumber: window.windowNumber, context: nil, characters: "",
      charactersIgnoringModifiers: "", isARepeat: false, keyCode: code)!
    if down { view.keyDown(with: e) } else { view.keyUp(with: e) }
  }
  // Run in --verify mode with KITSU_RENDER_BENCH=1. Use a fresh arena and the
  // same continuous camera sweep at a fixed resolution on each run.
  func measureGraphics(_ detailed: Bool, label: String) {
    let g = game!
    g.profile = Profile()
    g.retry()
    g.profile.active = .wyrm
    g.profile.ranks[Power.wyrm.i] = 500
    g.profile.log.options.vibrant = true
    g.safe = 1000
    g.profile.log.options.experimentalMeshes = detailed
    let d = MTLTextureDescriptor.texture2DDescriptor(
      pixelFormat: .bgra8Unorm, width: 1920, height: 1164, mipmapped: false)
    d.usage = [.renderTarget, .shaderRead]
    let tex = renderer.device.makeTexture(descriptor: d)!
    func run(_ scene: String) {
      g.cam = -0.6
      var t0 = CACurrentMediaTime()
      var commands = [MTLCommandBuffer]()
      for n in -20..<180 {
        if n == 0 { t0 = CACurrentMediaTime() }
        g.cam += 0.007
        g.tick(1 / 60)
        let cmd = renderer.frame(tex, g)
        cmd.commit()
        if n >= 0 { commands.append(cmd) }
        if n == -1 || n == 179 { cmd.waitUntilCompleted() }
      }
      let elapsed = (CACurrentMediaTime() - t0) * 1000 / 180
      precondition(commands.allSatisfy { $0.status == .completed })
      let gpu = commands.map { ($0.gpuEndTime - $0.gpuStartTime) * 1000 }.sorted()
      print(
        label, scene, "ms/frame", elapsed, "GPU median", gpu[90], "p95", gpu[171],
        "dynamic triangles", renderer.dynamic.vertices.count / 3)
    }
    run("village")
    g.pos = V2(0, -57)
    g.dragonAction(.alpha)
    run("dragon")
    g.pos = V2(42, -84)
    g.dragonAction(.flight)
    g.dragonAction(.barrage)
    run("fire")
  }
  func checkMovement() {
    let g = game!
    func step(_ n: Int) { for _ in 0..<n { g.tick(1 / 60) } }
    func tap(_ k: UInt16) {
      send(k)
      send(k, false)
    }
    Language.english = true
    g.profile = Profile()
    g.retry()
    g.profile.active = .wyrm
    g.profile.ranks[Power.wyrm.i] = 500
    g.profile.weaponMode = false
    g.profile.log.options.vibrant = true
    g.monsters = []
    g.noticeTime = 0
    precondition(g.opts.detailedMeshes)
    snap("EmberVillage")
    g.change(.pause)
    snap("EmberPause")
    g.change(.battle)
    g.change(.settings)
    tap(49)
    precondition(g.attackKey == 49)
    tap(49)
    snap("EmberSettings")
    g.change(.battle)
    func stage() {
      g.retry()
      g.monsters = []
      g.pos = V2(0, -44)
      g.cam = 1.24
      g.facing = 0
      g.safe = 0
      g.noticeTime = 0
    }
    stage()
    g.pos = V2(0,-31)
    g.cam = 1.37
    snap("GallerySide")
    stage()
    tap(g.jumpKey)
    step(21)
    precondition(g.motion.height > 1.7)
    snap("Jump")
    step(40)
    tap(59)
    step(14)
    precondition(g.motion.crouch > 0.8)
    snap("Slide")
    tap(56)
    step(6)
    snap("Dash")
    tap(g.jumpKey)
    step(15)
    snap("Vault")
    stage()
    g.cam = 0
    tap(3)
    step(64)
    g.lookVertical(-135)
    step(40)
    g.noticeTime = 0
    snap("FoxFlight")
    for hybrid in [false, true] {
      stage()
      g.cam = 0
      g.dragonAction(.alpha)
      if hybrid { g.dragonAction(.alpha) }
      step(65)
      g.dragonAction(.flight)
      step(62)
      g.noticeTime = 0
      g.lookVertical(-145)
      send(13)
      step(58)
      let name = hybrid ? "Hybrid" : "Dragon"
      print(name, "climb", g.dragonLift, g.dragon.wings.climb)
      precondition(g.dragonLift > 10 && g.dragon.wings.climb > 0.35)
      let climbView = Scene(g, 1.65)
      snap(name + "Climb")
      g.lookVertical(325)
      step(24)
      print(name, "dive", g.dragonLift, g.dragon.wings.dive)
      precondition(g.dragon.wings.dive > 0.35)
      let diveView = Scene(g, 1.65)
      precondition(climbView.forward.y - diveView.forward.y > 0.6)
      snap(name + "Dive")
      send(13, false)
      g.cam = 1.1
      snap("Scenic" + name, 1920, 1080)
      tap(g.jumpKey)
      step(30)
      snap(name + "Glide")
      g.cam = 2.36
      g.profile.log.options.sky = 1
      snap("Scenic" + name + "Sunset", 1920, 1080)
      g.profile.log.options.sky = 0
    }
  }

  func checkCoast() {
    let g=game!
    Language.english=true
    g.profile=Profile()
    g.profile.active = .wyrm
    g.profile.ranks[Power.wyrm.i]=500
    g.profile.weaponMode=false
    g.retry()
    g.safe=500
    func step(_ n:Int) { for _ in 0..<n {g.tick(1/60)} }
    func tap(_ k:UInt16){send(k);send(k,false)}
    func frame(_ name:String){
      g.noticeTime=0
      snap(name)
      print(name,g.pos,g.dragonLift,g.voyage.offshore)
    }
    frame("NewTown")
    tap(46)
    frame("Continent")
    tap(25)
    precondition(g.trailPage)
    frame("SideQuests")
    tap(36)
    precondition(g.trackedPoint==g.land.guides[0])
    g.pos=g.land.guides[0]+V2(0,2)
    step(3)
    tap(36)
    frame("MeetRen")
    tap(36)
    precondition(g.jobTaken(0))
    for v in g.land.job(0).points {
      g.pos=v
      step(2)
      tap(36)
    }
    precondition(g.jobCount(0)==3 && g.met(3))
    g.course=nil
    g.cam=0
    g.pos=Domain.haven+V2(0,2.5)
    step(2)
    frame("HiddenVillage")
    g.profile.log.options.sky=1
    g.pos=Domain.haven+V2(12,0)
    g.cam = -pi/2
    step(3)
    frame("ScenicSenka")
    g.profile.log.options.sky=0
    g.pos=g.land.harbor+V2(7,7)
    g.cam=0
    step(4)
    frame("Windward")
    tap(46)
    tap(25)
    tap(19)
    frame("BeachGuide")
    tap(46)
    g.pos=g.land.harbor+V2(55,0)
    g.cam = -pi/2
    send(13)
    step(58)
    send(13,false)
    precondition(g.swimming)
    frame("Swimming")
    g.cam=pi/2
    frame("OpenWater")
    g.pos=Domain.shrines[0]+V2(0,30)
    g.cam=0
    step(10)
    frame("Sealed")
    for i in 0..<3 {
      g.profile.voyagesLog.finished.insert(g.taskKey(5+3*i))
      g.pos=Domain.shrines[i]+V2(0,9)
      step(2)
      frame("Sanctuary"+String(i))
    }
    g.pos=Domain.haven+V2(0,7)
    g.cam=0
    g.dragonAction(.alpha)
    step(80)
    g.dragonAction(.flight)
    step(60)
    g.lookVertical(-500)
    step(94)
    tap(g.jumpKey)
    step(28)
    frame("MountainFlight")
    g.lookVertical(-500)
    step(558)
    precondition(g.dragonLift==400)
    tap(g.jumpKey)
    step(50)
    g.cam=pi*0.73
    frame("Sky400")
    g.lookVertical(600)
    step(19)
    frame("Dive400")
    g.retry()
    g.showTrails(3)
    Language.english=false
    frame("Misiuni")
  }
  func checkTreasure() {
    let g = game!
    g.profile = Profile()
    Language.english = true
    let l = Layout(hud.bounds.size)
    func hit(_ p: Pt) -> UInt16? {
      hud.action(Pt(x: p.x*l.scale, y: (l.h-p.y)*l.scale))
    }
    func tap(_ k: UInt16) { send(k); send(k, false) }
    for d in Domain.allCases {
      g.sail(d)
      g.profile.log.options.vibrant = true
      g.profile.log.options.sky = d.i % 2
      g.monsters = []
      g.safe = 0
      g.noticeTime = 0
      tap(46)
      precondition(hit(Pt(x:l.searchSites.midX,y:l.searchSites.midY)) == 29)
      for s in d.outposts where s.kind.charted {
        precondition(hit(l.chartPoint(s.center,g.atlasScale)) == Outpost.keyStart + UInt16(s.id))
      }
      if d == .kitsu { snap("TreasureMap") }
      if d == .solar { Language.english = false; snap("HartaTurnuri"); Language.english = true }
      tap(29)
      precondition(g.playing && g.outpostCourse != nil)
      g.course = nil
      for kind in OutpostKind.allCases {
        let s = d.outposts.first { $0.kind == kind }!
        let distance: Float = kind == .village ? 44 : kind == .watch ? 38 : kind == .grove ? 3 : 7
        g.pos = s.point(0,distance)
        g.cam = s.angle + pi
        g.facing = g.cam
        g.profile.log.options.lens.tilt = -8
        g.profile.log.options.lens.field = kind.charted ? 69 : 58
        g.tick(1/60)
        snap("Scenic\(kind)\(d.i)")
        if kind == .village {
          g.pos = s.point(1.83,9.35)
          g.profile.log.options.lens = CameraSettings()
          g.tick(1/60)
          let before = g.profile.money
          let c = s.loot[0]
          precondition(g.nearbyChest?.id == c.id)
          snap("Chest\(d.i)")
          tap(36)
          for _ in 0..<23 { g.tick(1/60) }
          precondition(g.collected(c) && g.profile.money == before + c.coins)
          snap("Payout\(d.i)")
          g.pos = s.point(0,21.2)
          g.profile.log.options.lens.tilt = -8
          g.profile.log.options.lens.field = 66
          g.profile.log.options.sky = 1
          snap("ScenicGate\(d.i)")
          g.profile.log.options.sky = 0
          g.pos = s.point(0,3)
          snap("ScenicPlaza\(d.i)")
        }
      }
      print(d.name,"outpost map clicks, full 3D scene, input and payout OK",renderer.landscape(g).count)
    }
  }
  func checkJade() {
    let g=game!
    g.profile=Profile()
    g.profile.active = .wyrm
    g.profile.ranks[Power.wyrm.i]=500
    g.profile.log.options.vibrant=true
    g.profile.log.options.lens.tilt = -8
    g.profile.log.options.lens.field = 66
    Language.english=true
    g.retry()
    g.safe=0
    g.monsters=[]
    func tap(_ k:UInt16) {send(k);send(k,false)}
    func see(_ p: V2, _ to: V2,_ name:String) {
      g.pos=p
      g.cam=yaw(to-p)
      g.facing=g.cam
      g.noticeTime=0
      g.tick(1/60)
      snap(name)
    }
    g.profile.voyagesLog.discovered.insert(g.trailID(3))
    tap(46)
    snap("RiversMap")
    tap(8)
    precondition(g.course==22)
    see(Domain.haven+V2(-23,0),Jade.door,"ScenicGate")
    see(Jade.door+V2(4,0),Jade.door,"CaveGate")
    tap(36)
    precondition(g.inCave)
    let c=Jade.center
    see(g.pos,c,"ScenicJade")
    tap(46)
    precondition(g.mode == .map)
    snap("CavernMap")
    tap(18)
    precondition(g.caveTarget != nil)
    see(Jade.veins[0].pos+V2(2,0),Jade.veins[0].pos,"Crystals")
    see(c+V2(34,0),c+V2(-55,0),"ScenicCavern")
    see(c+V2(36,-18),c+V2(0,-43),"ScenicFalls")
    see(c+V2(-19,3),c+V2(-55,0),"ScenicMonolith")
    see(c+V2(-5,61),c+V2(-43,-19),"ScenicPond")
    see(Jade.exit-V2(4,0),Jade.exit,"Exit")
    tap(36)
    precondition(!g.inCave)
    for (j,r) in g.land.rivers.enumerated() {
      let t:Float = r.start + r.descent + 26
      see(r.point(t,7),r.point(t-42),"ScenicRiver\(j)")
      see(r.point(r.start+15),r.point(t),"ScenicSource\(j)")
    }
    for (j,path) in Domain.ascents.enumerated() {
      see(path.point(0.56),path.point(0.49),"ScenicAscent\(j)")
      see(path.point(0.97),path.point(0.85),"ScenicTrail\(j)")
    }
    print("Jade mountain entry, navigation, exit and terrain OK")
  }
  func checkMining() {
    let g=game!
    g.profile=Profile()
    g.profile.active = .wyrm
    g.profile.ranks[Power.wyrm.i]=500
    g.profile.log.options.vibrant=true
    g.profile.log.options.lens.field=60
    Language.english=true
    g.retry()
    g.monsters=[]
    g.profile.money=2130500
    func tap(_ n:UInt16){send(n);send(n,false)}
    func step(_ n:Int){for _ in 0..<n {g.tick(1/60)}}
    func visit(_ p:V2,_ point:V2){
      g.pos=p;g.cam=yaw(point-p);g.facing=g.cam;g.noticeTime=0
      step(2)
    }
    visit(World.spawn,.zero)
    snap("Village")
    visit(Smithy.forge-V2(5.1,0),Smithy.forge)
    snap("ScenicForgery")
    visit(Smithy.forge-V2(3,0),Smithy.forge)
    snap("Forgery")
    precondition(length(World.limit(Smithy.forge-V2(3,0))-Smithy.forge)<4.7)
    tap(36)
    precondition(g.mode == .workshop)
    let l=Layout(hud.bounds.size)
    func hit(_ r: Rect)->UInt16? {
      hud.action(Pt(x:r.midX*l.scale,y:(l.h-r.midY)*l.scale))
    }
    precondition(hit(l.smithTab(3))==613 && hit(l.smithRow(4))==23 && hit(l.smithAction)==36)
    tap(23)
    snap("Tools")
    tap(36);tap(36)
    precondition(g.profile.pick == .storm)
    g.profile.addOre(.jade,43)
    g.profile.addOre(.paw,1)
    tap(48);tap(22)
    snap("Minerals")
    tap(48)
    snap("Statue")
    tap(36);tap(36)
    precondition(g.profile.tigerBonus==1.5)
    tap(48)
    snap("TrialHint")
    tap(53)
    let small=Vein.all[0]
    visit(small.pos-World.lateral(0)*2.45,small.pos)
    tap(11);step(42)
    g.shoot(true);step(10);snap("TunnelMine")
    g.shoot(false);step(21);tap(11)
    g.pos=Jade.door+V2(4,0)
    tap(36)
    precondition(g.inCave)
    let v=Jade.veins[0]
    visit(v.pos+V2(2.4,-0.4),v.pos)
    tap(11);step(32)
    snap("PickReady")
    g.shoot(true)
    step(9)
    snap("Windup")
    snap("ScenicRaise")
    step(7)
    snap("Contact")
    step(120)
    snap("Cracking")
    step(220)
    g.shoot(false)
    precondition(g.oreCooldown[v.id]>0)
    snap("Drops")
    let b=Jade.veins[6]
    visit(b.pos+V2(2.7,1.3),b.pos)
    step(305)
    snap("TitanOre")
    g.sail(.solar)
    g.monsters=[]
    visit(Smithy.hidden-V2(7,0),Smithy.hidden)
    snap("ScenicRai")
    visit(Smithy.hidden-V2(3.4,0),Smithy.hidden)
    tap(36);tap(36)
    precondition(g.profile.mine.progress==0)
    snap("Trials")
    g.profile.mine.progress=21
    tap(36)
    snap("Tigerfang")
    tap(36);tap(36)
    precondition(g.profile.pick == .tiger)
    Language.english=false
    snap("Colt")
    print("Pickaxe shop, statue, mining, rocks, Rai and Tigerfang OK")
  }
  func check() {
    if ProcessInfo.processInfo.environment["KITSU_MINING"]=="1" {
      checkMining()
      NSApp.terminate(nil)
      return
    }
    if ProcessInfo.processInfo.environment["KITSU_JADE"] == "1" {
      checkJade()
      NSApp.terminate(nil)
      return
    }
    if ProcessInfo.processInfo.environment["KITSU_TREASURE"] == "1" {
      checkTreasure()
      NSApp.terminate(nil)
      return
    }
    if ProcessInfo.processInfo.environment["KITSU_COAST"] == "1" {
      checkCoast()
      NSApp.terminate(nil)
      return
    }
    if ProcessInfo.processInfo.environment["KITSU_MOTION"] == "1" {
      checkMovement()
      NSApp.terminate(nil)
      return
    }
    if ProcessInfo.processInfo.environment["KITSU_RENDER_BENCH"] == "1" {
      measureGraphics(false, label: "Standard")
      measureGraphics(true, label: "Detailed")
      NSApp.terminate(nil)
      return
    }
    precondition(audio?.music != nil && audio!.bank.values.allSatisfy { $0.count == 2 })
    let g = game!
    print("Drawable", view.drawableSize, "Triangles", renderer.staticCount / 3)
    func step(_ n: Int) { for _ in 0..<n { g.tick(1 / 60) } }
    func tap(_ k: UInt16) {
      send(k)
      send(k, false)
    }
    snap("Sat")
    tap(5)
    precondition(g.mode == .gacha && g.profile.money == 1000)
    g.roll(25)
    tap(15)
    step(73)
    precondition(g.power == .fire && g.profile.money == 900)
    snap("Gacha")
    tap(53)
    tap(11)
    tap(19)
    snap("Arme")
    tap(36)
    precondition(g.profile.weapon == .bow && g.profile.money == 700)
    tap(53)
    tap(46)
    precondition(g.mode == .map)
    snap("Harta")
    tap(48)
    tap(18)
    precondition(g.targetZone == 0)
    g.profile.ranks[Power.fire.i] = 5
    send(13)
    step(193)
    send(13, false)
    precondition(g.pos.y < -21 && !g.inTown)
    step(13)
    snap("Vale")
    tap(6)
    step(42)
    precondition(g.special?.p == .fire)
    snap("Ciclon")
    send(g.attackKey)
    step(140)
    send(g.attackKey, false)
    precondition(g.profile.kills > 0 && g.profile.money == 700 + 50 * g.profile.kills)
    tap(34)
    precondition(g.inTown && g.pos == World.spawn && g.bolts.isEmpty && g.special == nil)
    step(155)
    snap("Spawn")
    for i in 0..<6 {
      g.pos = World.axis(i) * 92
      g.cam = Float(i) * pi / 3
      g.facing = g.cam
      g.profile.weapon = Weapon.allCases[i % 5]
      g.profile.active = Power(rawValue: i)
      g.profile.ranks[i] = 5
      g.targetZone = nil
      g.noticeTime = 0
      step(12)
      snap("Boss" + String(i + 1))
      tap(34)
    }
    tap(53)
    snap("Pauza")
    tap(53)
    g.pos = V2(0, -39)
    g.hurt(1000)
    precondition(g.mode == .fallen)
    snap("Reincercare")
    tap(36)
    precondition(g.hp == 100 && g.inTown)
    g.profile.kills = 305
    g.profile.crests = Set(0..<6)
    g.profile.ranks = Array(repeating: 20, count: 9) + Array(repeating: 0, count: 10)
    g.profile.active = .fire
    tap(15)
    tap(23)
    snap("Rase")
    g.draw(960)
    step(65)
    tap(53)
    precondition(g.race == .angel)
    tap(40)
    snap("Abilitati")
    tap(40)
    g.profile.ranks[Power.fire.i] = 80
    g.pos = V2(0, -30)
    g.cam = 0
    g.facing = 0
    g.noticeTime = 0
    tap(7)
    tap(8)
    tap(9)
    step(15)
    snap("Eruptie")
    tap(34)
    step(156)
    g.profile.money = 3000
    snap("SatNou")
    tap(5)
    g.draw(99, consent: true)
    step(71)
    precondition(g.power == .aether)
    snap("Eter")
    g.profile.progress.rolls = 10
    snap("Roll11")
    g.draw(99, consent: true)
    step(66)
    precondition(g.profile.money == 2750 && g.profile.price == 200)
    tap(53)
    g.profile.ranks[9] = 20
    tap(4)
    snap("Portal")
    tap(36)
    precondition(g.challenge && !g.inTown)
    step(111)
    snap("Asterion")
    g.monsters[0].life = 13200
    step(46)
    snap("Eclipsa")
    g.monsters[0].life = 1
    tap(7)
    precondition(g.challenge && g.cooldowns[1] == 0)
    g.profile.ranks[Power.aether.i] = 100
    tap(7)
    precondition(g.mode == .victory && g.profile.ranks[9] == 81 && g.profile.progress.awakened)
    snap("Victorie")
    tap(36)
    tap(40)
    snap("Trezire")
    tap(40)
    tap(17)
    precondition(g.casts.isEmpty)
    g.profile.ranks[Power.aether.i] = 350
    tap(17)
    precondition(g.casts.first?.slot == 4)
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try! g.profile.save(directory.appendingPathComponent("ascension.json"))
    try! g.configureSlots(directory)
    precondition(g.mode == .slots && g.previews[0]?.progress.awakened == true)
    let layout = Layout(hud.bounds.size)
    func clickKey(_ rect: Rect, _ code: UInt16) {
      let center = Pt(x: rect.midX * layout.scale, y: hud.bounds.height - rect.midY * layout.scale)
      precondition(hud.action(center) == code)
    }
    for i in 0..<3 { clickKey(layout.slotCard(i), numberKeys[i]) }
    snap("Salvari")
    tap(18)
    precondition(g.slot == 0 && g.inTown)
    tap(122)
    tap(26)
    tap(26)
    tap(26)
    snap("Secret")
    let balance = g.profile.money
    tap(36)
    precondition(g.profile.money == balance + 10000)
    snap("Boost")
    tap(53)
    tap(11)
    tap(22)
    clickKey(layout.improve, 32)
    for i in 0..<9 { clickKey(layout.arm(i), numberKeys[i]) }
    tap(20)
    tap(36)
    tap(21)
    tap(36)
    tap(22)
    precondition(g.canBuy)
    snap("Fierar")
    tap(36)
    tap(32)
    tap(53)
    step(150)
    snap("Topor")
    tap(11)
    tap(28)
    tap(53)
    tap(11)
    tap(26)
    tap(36)
    tap(53)
    precondition(g.profile.weapon == .crossbow)
    step(6)
    snap("Arbaleta")
    tap(11)
    tap(53)
    tap(38)
    tap(23)
    for i in 0..<8 { clickKey(layout.entry(i), numberKeys[i]) }
    snap("Jurnal")
    tap(36)
    g.pos = Quest.all[4].pos
    tap(36)
    precondition(g.mode == .talk)
    snap("Yuki")
    tap(36)
    for pt in Quest.all[4].spots {
      g.pos = pt
      step(1)
    }
    g.pos = Quest.all[4].pos
    step(1)
    tap(36)
    tap(36)
    precondition(g.profile.weapon == .spear && g.profile.log.quests[4].claimed)
    tap(34)
    tap(11)
    tap(32)
    snap("Sulita")
    tap(53)
    tap(35)
    for i in 0..<9 { clickKey(layout.setting(i), numberKeys[i]) }
    tap(19)
    tap(53)
    step(165)
    snap("Apus")
    tap(35)
    tap(19)
    snap("Setari")
    tap(53)
    step(165)
    snap("Noapte")
    tap(46)
    tap(48)
    snap("Atlas")
    for i in 0..<6 { clickKey(layout.travel(i), UInt16(200 + i)) }
    tap(202)
    precondition(g.mode == .battle && !g.inTown)
    step(15)
    snap("Ghetar")
    tap(34)
    tap(35)
    tap(18)
    tap(19)
    tap(53)
    precondition(!g.opts.vibrant && g.opts.sky == 3)
    step(12)
    snap("Clasic")
    tap(35)
    tap(18)
    tap(19)
    tap(19)
    tap(19)
    tap(53)
    g.pos = Quest.all[6].pos
    tap(36)
    tap(36)
    g.pos = Quest.all[6].spots[0] - World.axis(4) * 7
    g.cam = 4 * pi / 3
    g.facing = g.cam
    g.noticeTime = 0
    step(5)
    snap("Altar")
    tap(37)
    tap(19)
    precondition(g.slot == 1 && g.profile.money == 1000 && g.power == nil)
    tap(37)
    tap(18)
    precondition(g.profile.weapon == .spear && g.opts.sky == 2 && g.profile.level(.spear) == 2)
    tap(35)
    tap(45)
    for ch in "Vulpea de Jad" {
      let input = NSEvent.keyEvent(
        with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0,
        windowNumber: window.windowNumber, context: nil, characters: String(ch),
        charactersIgnoringModifiers: String(ch), isARepeat: false, keyCode: 0)!
      view.keyDown(with: input)
    }
    snap("Nume")
    tap(36)
    tap(29)
    snap("Setari")
    tap(53)
    precondition(g.profile.hero == "Vulpea de Jad" && g.locked)
    let previous = g.cam
    let movement = CGEvent(
      mouseEventSource: nil, mouseType: .mouseMoved, mouseCursorPosition: .zero, mouseButton: .left)!
    movement.setIntegerValueField(.mouseEventDeltaX, value: 45)
    view.mouseMoved(with: NSEvent(cgEvent: movement)!)
    step(1)
    precondition(g.cam != previous && g.cam == g.facing)
    tap(34)
    tap(16)
    tap(18)
    tap(36)
    tap(19)
    tap(36)
    tap(20)
    tap(36)
    snap("Alchimie")
    tap(22)
    tap(36)
    snap("Rune")
    tap(53)
    tap(19)
    for land in Realm.all.prefix(3) {
      tap(31)
      tap(48)
      tap(numberKeys[land.i])
      if land.i == 0 { snap("Lumi") }
      tap(36)
      precondition(g.trackedPoint == land.door)
      g.pos = World.limit(land.door - World.axis(land.zone) * 9)
      g.cam = yaw(land.door - g.pos)
      g.noticeTime = 0
      step(1)
      if land.i == 0 { snap("Poarta") }
      g.pos = World.limit(land.door)
      tap(36)
      precondition(g.realm?.i == land.i)
      g.noticeTime = 0
      step(8)
      snap("Insula" + String(land.i + 1))
      if land.i == 0 {
        tap(46)
        snap("HartaInsulei")
        tap(46)
      }
      g.pos = land.cache
      tap(36)
      precondition(g.profile.weapon == land.prize)
      for p in land.locks {
        g.pos = p
        step(1)
      }
      g.pos = land.shrine
      tap(36)
      g.pos = land.shrine + V2(0, 7)
      step(13)
      g.noticeTime = 0
      snap("Gardian" + String(land.i + 1))
      let j = g.monsters.firstIndex { $0.kind == land.boss }!
      g.hit(j, 999999, .aether)
      precondition(g.profile.relic == land.i)
      tap(34)
      precondition(g.realm == nil && g.inTown)
    }
    tap(11)
    snap("Lama")
    tap(53)
    tap(16)
    tap(25)
    snap("Relicve")
    tap(53)
    tap(37)
    snap("SalvariNoi")
    tap(19)
    tap(37)
    tap(18)
    precondition(
      g.profile.journey5.defeated.count == 3 && g.locked && g.profile.hero == "Vulpea de Jad")
    print("Names, 3 worlds, chests, guardians, Shift Lock, alchemy, relics and loading OK")
    tap(5)
    tap(15)
    precondition(g.mode == .risk)
    clickKey(layout.cancel, 53)
    snap("RollAway")
    tap(53)
    tap(53)
    tap(15)
    g.draw(990, consent: true)
    step(65)
    tap(15)
    precondition(g.mode == .risk && g.race == .divine)
    snap("Divin")
    tap(53)
    tap(53)
    tap(32)
    clickKey(layout.invasion, 3)
    for i in 0..<9 { clickKey(layout.plate(i), numberKeys[i]) }
    tap(21)
    snap("Armuri")
    tap(36)
    tap(28)
    snap("Sigilii")
    tap(36)
    precondition(g.profile.suit == .solar && g.profile.seal == .bloom)
    tap(3)
    snap("Nadir")
    tap(36)
    step(30)
    snap("Tron")
    g.profile.log.options.experimentalMeshes = true
    snap("DetailedNadir")
    g.profile.log.options.experimentalMeshes = false
    precondition(g.apex)
    for phase in 1...4 {
      g.hit(0, 9_000_000, .aether)
      if phase < 4 {
        step(1)
        if phase == 1 {
          step(52)
          snap("Scut")
        }
        for _ in 0..<2 {
          g.pos = g.trial!.stars.first!
          step(1)
        }
      }
    }
    precondition(g.mode == .victory && g.profile.seal == .zenith)
    snap("Regal")
    tap(36)
    step(160)
    snap("Mantia")
    tap(32)
    tap(23)
    snap("Premiu")
    tap(53)
    print("Roll away, armor, seals, four phases and Nadir rewards OK")
    tap(37)
    clickKey(layout.languageButton(false), 17)
    tap(17)
    precondition(Language.english && window.title.contains("Tiger Forgery"))
    snap("English")
    tap(18)
    tap(35)
    clickKey(layout.languageButton(true), 17)
    snap("SettingsEN")
    precondition(g.inTown && g.profile.difficultyMode == .normal)
    clickKey(layout.difficultyArrow(true), 123)
    clickKey(layout.difficultyArrow(false), 3)
    tap(123)
    precondition(g.profile.autoAim)
    snap("BabyMode")
    tap(123)
    precondition(g.profile.difficultyMode == .doomsday)
    snap("Doomsday")
    tap(17)
    snap("Apocalipsa")
    tap(17)
    tap(123)
    snap("Hardcore")
    tap(123)
    snap("Hard")
    tap(123)
    precondition(g.profile.difficultyMode == .normal)
    tap(17)
    snap("Limba")
    tap(17)
    tap(53)
    tap(38)
    snap("QuestsEN")
    tap(53)
    tap(5)
    snap("GachaEN")
    tap(53)
    tap(32)
    snap("ArmorEN")
    tap(53)
    g.profile.log.options.sky = 0
    g.profile.log.options.vibrant = true
    g.profile.log.active = nil
    g.noticeTime = 0
    g.profile.log.options.experimentalMeshes = false
    snap("Village")
    let normalCount = renderer.dynamic.vertices.count
    let classic = renderer.staticCount
    precondition(renderer.visibleCount < classic && renderer.shadowCount < classic)
    print(
      "Village vertices", classic, "visible", renderer.visibleCount, "shadow", renderer.shadowCount)
    tap(35)
    precondition(!g.opts.detailedMeshes)
    clickKey(layout.meshSetting, 5)
    tap(5)
    precondition(g.opts.detailedMeshes)
    snap("MeshSettings")
    tap(17)
    snap("Modele")
    tap(17)
    tap(53)
    snap("DetailedVillage")
    precondition(
      renderer.dynamic.vertices.count > normalCount && renderer.landscape(g).count > classic)
    tap(35)
    tap(5)
    tap(53)
    precondition(!g.opts.detailedMeshes)
    tap(46)
    tap(48)
    snap("Mines")
    tap(12)
    precondition(g.minedTarget?.mineral == .jade)
    tap(46)
    tap(250)
    g.pos = V2(0, -16)
    g.noticeTime = 0
    snap("Gallery")
    for zone in [1, 2] {
      g.pos = World.gallery(zone) + World.axis(zone) * 23
      g.cam = Float(zone) * pi / 3
      g.facing = g.cam
      g.pin = nil
      snap(zone == 1 ? "LavaMine" : "IceMine")
    }
    for i in 0..<6 {
      for v in Vein.all where v.zone == i {
        g.pos = World.limit(
          v.pos - World.axis(i) * 2.25 - World.lateral(i) * (v.id % 2 == 0 ? 1.2 : -1.2))
        g.cam = Float(i) * pi / 3
        g.safe = 30
        if !g.holdingPick {tap(11)}
        g.profile.mine.selected = .eclipse
        g.profile.mine.picks.insert(.eclipse)
        g.shoot(true)
        step(1)
        precondition(g.extraction?.vein.id == v.id)
        step(26)
        if v.id == 0 { snap("Pickaxe") }
        if v.id == 3 { snap("Ember") }
        for _ in 0..<2400 where g.oreCooldown[v.id]<=0 {step(1)}
        g.shoot(false)
        step(26)
        precondition(g.oreCooldown[v.id]>0)
      }
    }
    precondition(g.profile.mine.broken==12)
    g.profile.stock=[8,8,8]
    tap(34)
    tap(11)
    for w in [Weapon.brand, .fists, .reaver] {
      clickKey(layout.arm(w.i), weaponKeys[w.i])
      tap(weaponKeys[w.i])
      snap("Armory" + String(w.i))
      tap(36)
      precondition(g.profile.weapon == w)
      step(15)
      if w == .brand { snap("Smith") }
      step(68)
      tap(53)
      g.noticeTime = 0
      g.pos = V2(0, -19)
      g.cam = 0
      g.facing = 0
      snap("Gear" + String(w.i))
      send(g.attackKey)
      step(7)
      snap("Strike" + String(w.i))
      send(g.attackKey, false)
      tap(34)
      tap(11)
    }
    tap(53)
    tap(35)
    tap(17)
    tap(53)
    precondition(!Language.english)
    g.noticeTime = 0
    snap("Forja")
    tap(11)
    snap("Arsenal")
    tap(53)
    tap(46)
    tap(48)
    snap("Mine")
    tap(46)
    g.pos = V2(0, -15.8)
    g.facing = 0
    g.cam = 0
    snap("Galerie")
    tap(56)
    step(6)
    snap("Dash")
    tap(34)
    print("RO/EN picker, settings, localized scenes, mining, forging and weapon animations OK")
    g.profile.money = 85000
    g.profile.progress.race = .kitsune
    g.profile.active = .wyrm
    g.profile.ranks[Power.wyrm.i] = 20
    g.profile.weaponMode = false
    g.profile.journey5.lock = false
    tap(5)
    precondition(g.powerOffset == 10)
    snap("PuterileNoi")
    clickKey(layout.flip(.gacha), 48)
    tap(48)
    precondition(g.powerOffset == 0)
    tap(53)
    tap(15)
    snap("RaseNoi")
    tap(53)
    tap(11)
    tap(48)
    tap(22)
    precondition(g.selected == .zenith && !g.canBuy)
    snap("ArmeSecrete")
    tap(53)
    tap(31)
    tap(48)
    tap(48)
    snap("Porti")
    tap(53)
    for land in Realm.all {
      g.enterRealm(land)
      g.noticeTime = 0
      g.cam = 0
      step(9)
      if land.i >= 3 { snap("Insula" + String(land.i + 1)) }
      g.pos = land.stall - unit(land.stall) * 3.3
      g.cam = yaw(land.stall - g.pos)
      g.facing = g.cam
      step(3)
      if land.i == 3 { snap("Sahir") }
      tap(36)
      precondition(g.mode == .merchant)
      if land.i >= 3 { snap("Vanzator" + String(land.i)) }
      clickKey(layout.resume, 36)
      tap(36)
      precondition(g.profile.weapon == land.signature && g.useWeapon && g.power == .wyrm)
      step(15)
      if land.i >= 3 {
        tap(46)
        snap("Harta" + String(land.i))
        tap(46)
        for p in land.locks {
          g.pos = p
          step(1)
        }
        g.pos = land.shrine
        tap(36)
        g.pos = land.shrine + V2(0, 5)
        g.cam = 0
        g.facing = 0
        g.noticeTime = 0
        step(48)
        snap("Gardian" + String(land.i + 1))
        tap(23)
        tap(22)
        tap(21)
        step(8)
        precondition(!g.useWeapon && g.weaponTimers.allSatisfy { $0 > 0 })
        tap(6)
        g.shoot(true)
        step(36)
        g.shoot(false)
        snap("Furie" + String(land.i))
      }
      tap(34)
    }
    tap(35)
    tap(17)
    tap(53)
    tap(31)
    tap(48)
    tap(48)
    snap("GatesEN")
    tap(53)
    tap(11)
    snap("WeaponsEN")
    tap(53)
    tap(5)
    snap("PowersEN")
    tap(53)
    tap(35)
    tap(17)
    tap(53)
    precondition(!Language.english)
    print("6 gates, traders, 3D weapons, combat HUD, Dragon and all guardian models OK")
    g.sail(.kitsu)
    tap(31)
    clickKey(layout.land(2), 20)
    snap("Dimensiuni")
    tap(53)
    tap(35)
    tap(48)
    snap("Camera")
    tap(53)
    tap(15)
    tap(48)
    tap(48)
    g.choice = .primordial
    snap("Primordial")
    tap(53)
    g.profile.progress.race = .primordial
    g.profile.active = .chrono
    g.profile.ranks[Power.chrono.i] = 20
    g.profile.money = 95000
    g.profile.log.options.sky = 0
    g.profile.log.options.vibrant = true
    for d in Domain.allCases {
      tap(31)
      tap(numberKeys[d.i])
      tap(36)
      precondition(g.inTown && g.land == d)
      let tag = String(d.i)
      g.noticeTime = 0
      snap("Oras" + tag)
      tap(46)
      clickKey(layout.pointRow(0), 330)
      snap("HartaNoua" + tag)
      tap(53)
      g.pos = d.locals[0]
      tap(36)
      precondition(g.mode == .contracts)
      snap("Ghizi" + tag)
      tap(36)
      g.profile.saga.hunted[d.i] = g.huntQuota
      for q in d.peaks {
        g.pos = q.position
        tap(36)
      }
      g.cam = yaw(-g.pos)
      g.noticeTime = 0
      snap("Culme" + tag)
      g.cam = 0
      g.pos = d.throne
      tap(36)
      precondition(g.monsters.contains { $0.kind == d.enemy })
      g.pos += V2(0, 6)
      g.safe = 4
      step(33)
      g.noticeTime = 0
      snap("Suveran" + tag)
      g.hit(g.monsters.firstIndex { $0.kind == d.enemy }!, 50_000_000, nil)
      tap(34)
      for i in 0...2 {
        g.pos = d.locals[i]
        tap(36)
        tap(36)
      }
      tap(34)
      tap(11)
      snap("ArmaNoua" + tag)
      tap(53)
      g.profile.log.levels[d.trophy.i] = 10
      tap(40)
      tap(48)
      tap(numberKeys[d.i])
      precondition(g.mode == .awaken)
      snap("Sigiliu" + tag)
      tap(36)
      precondition(g.profile.awakened(d.i) && g.dawn)
      tap(46)
      clickKey(layout.peakButton(0), 340)
      snap("TrezireHarta" + tag)
      tap(340)
      precondition(length(g.pos - d.peaks[0].position) < 6 && g.playing)
      g.noticeTime = 0
      snap("Zori" + tag)
    }
    g.pos = V2(-72, -96)
    g.noticeTime = 0
    g.cam = yaw(g.land.stations[0] - g.pos)
    snap("Urcare")
    g.sail(.coral)
    g.pos = V2(-105, -57)
    g.cam = yaw(g.land.stations[0] - g.pos)
    g.noticeTime = 0
    snap("Recif")
    g.profile.log.options.experimentalMeshes = true
    snap("DetailedReef")
    g.profile.log.options.experimentalMeshes = false
    g.sail(.kitsu)
    g.profile.weapon = .coral
    g.pos = V2(36, -66)
    g.cam = yaw(-g.pos)
    g.noticeTime = 0
    snap("ToateTrezirile")
    tap(35)
    tap(17)
    tap(53)
    tap(40)
    tap(48)
    snap("AwakenEN")
    tap(53)
    tap(31)
    snap("VoyageEN")
    tap(53)
    tap(35)
    tap(17)
    tap(53)
    print("Continents, towns, mountain routes, rewards and awakening OK")
    g.sail(.solar)
    precondition(g.profile.ledger.cores == 0)
    g.pos = g.land.throne
    tap(36)
    g.hit(g.monsters.firstIndex { $0.kind == .emperor && $0.life > 0 }!, 50_000_000, nil)
    precondition(g.profile.ledger.cores == 1)
    tap(34)
    tap(32)
    clickKey(layout.armorTab, 48)
    snap("Fierarie91")
    tap(48)
    precondition(g.mode == .awaken && g.boardChoice == 3)
    clickKey(layout.board(3, .awaken), 21)
    snap("Armura91")
    tap(36)
    precondition(g.profile.ascArmor && g.profile.ledger.cores == 0)
    g.profile.weapon = .coral
    g.noticeTime = 0
    clickKey(layout.invoke(3), 29)
    tap(29)
    step(19)
    precondition(g.shieldHP == 75)
    g.noticeTime = 0
    snap("ScutSolar")
    tap(34)
    g.profile.progress.rolls = 149
    tap(5)
    snap("PityPuteri")
    tap(15)
    precondition(g.mode == .risk)
    snap("PityConfirmare")
    tap(36)
    step(70)
    precondition(g.power?.tier == .divine)
    snap("PityDivin")
    tap(53)
    g.profile.ledger.raceRolls = 749
    g.profile.progress.race = .zombie
    tap(15)
    tap(48)
    tap(48)
    snap("PityRase")
    tap(15)
    step(70)
    precondition(g.race == .primordial)
    snap("PityPrimordial")
    tap(53)
    tap(35)
    tap(17)
    tap(53)
    tap(40)
    tap(48)
    tap(21)
    snap("ArmorAwakeningEN")
    tap(53)
    g.profile.ledger.raceRolls = 299
    tap(15)
    snap("PityEN")
    tap(53)
    tap(35)
    tap(17)
    tap(53)
    print("9.1 • Solar rematch, armor awakening, shield input, pity and RO/EN UI OK")
    g.retry()
    g.profile.training.level = 779
    g.profile.training.stats = Array(repeating: 5000, count: Attribute.allCases.count)
    g.profile.training.bonusPoints = 30000 - 779 * 15
    g.profile.training.races = [.primordial, .leviathan, .seraph]
    g.profile.training.powers = [.aether, .magma, .wyrm]
    g.profile.progress.awakened = true
    g.profile.progress.race = .primordial
    g.profile.active = .aether
    for r in g.profile.training.races.compactMap({ $0 }) { g.profile.training.raceXP[r.i] = 3800 }
    for t in g.profile.training.powers.compactMap({ $0 }) { g.profile.ranks[t.i] = 20 }
    g.hp = g.profile.healthLimit
    g.stamina = g.profile.staminaLimit
    g.noticeTime = 0
    clickKey(layout.heroChip, 24)
    tap(24)
    precondition(g.mode == .hero)
    clickKey(layout.statButton(4, 3), 419)
    clickKey(layout.statButton(5, 3), 423)
    clickKey(layout.vault(3), 21)
    clickKey(layout.storeSlot, 1)
    clickKey(layout.useSlot, 36)
    snap("Erou")
    Language.english = true
    tap(21)
    snap("HeroEN")
    tap(53)
    g.pos = g.land.locals[0]
    tap(36)
    precondition(g.mode == .contracts)
    clickKey(layout.huntButton, 3)
    snap("HuntsEN")
    tap(3)
    precondition(g.profile.training.hunt?.quota == 10)
    snap("HuntHUD")
    g.monsters = []
    g.pos = V2(0, -30)
    g.addFoe(.brute, V2(0, -32.4))
    g.cam = 0.86
    g.facing = 0
    g.noticeTime = 0
    for weapon in Weapon.allCases {
      g.equip(weapon)
      g.swing = 1
      for t: Float in [0, 0.2, 0.47, 0.66, 0.9, 1] {
        g.cast = g.strikeDuration * (1 - t)
        var mesh = Mesh()
        mesh.fox(g)
        precondition(
          mesh.vertices.allSatisfy { $0.p.x.isFinite && $0.p.y.isFinite && $0.p.z.isFinite })
        if t == 0.47 && [Weapon.sunfall, .sword, .hammer, .bow].contains(weapon) {
          snap("Style" + String(weapon.i))
        }
      }
    }
    g.retry()
    Language.english = false
    print("10.0 • Hero, hunt, panel clicks and all weapon poses OK")
    g.sail(.kitsu)
    Language.english = true
    g.profile.active = .sun
    g.profile.ranks[Power.sun.i] = 50
    tap(40)
    snap("MythicSkills")
    tap(53)
    g.profile.active = .wyrm
    g.profile.ranks[Power.wyrm.i] = 345
    g.profile.weaponMode = false
    g.profile.drops = [.wyrm, .aether]
    g.cooldowns = Array(repeating: 0, count: 5)
    g.nova = 0
    g.monsters = []
    tap(5)
    snap("DragonDrop")
    clickKey(layout.dropClaim, 14)
    tap(14)
    precondition(g.playing && !g.profile.drops.contains(.wyrm))
    tap(40)
    snap("DragonBook")
    Language.english = false
    snap("DragonRO")
    Language.english = true
    tap(53)
    precondition(g.profile.ranks[Power.wyrm.i] == 350)
    g.pos = V2(0, -44)
    g.safe = 65
    tap(3)
    precondition(!g.flight && g.nova == 0)
    snap("FlightLocked")
    tap(53)
    snap("DragonPause")
    tap(53)
    g.profile.ranks[Power.wyrm.i] = Profile.cap
    tap(3)
    step(72)
    precondition(g.flight)
    snap("Wings")
    print("11.2 • Skill panels, Dragon drop to level 350 and flight lock OK")
    tap(9)
    step(60)
    snap("SmallBeam")
    g.retry()
    g.cooldowns = Array(repeating: 0, count: 5)
    g.nova = 0
    g.pos = V2(0, -44)
    g.safe = 65
    tap(17)
    step(72)
    precondition(g.alpha && g.dragon.size == 1)
    snap("AlphaMine")
    clickKey(layout.action(4), 17)
    g.pos = V2(5, -60)
    g.noticeTime = 0
    snap("Alpha")
    g.cam = 2.51
    snap("AlphaPortrait")
    g.profile.log.options.experimentalMeshes = true
    snap("AlphaDetailed")
    let geometry = renderer.dynamic.vertices
    precondition(
      geometry.allSatisfy { vert in
        let v = vert.surface
        return v.x.isFinite && v.y.isFinite && v.z.isFinite && vert.p.x.isFinite
          && vert.p.y.isFinite && vert.p.z.isFinite
      })
    g.profile.log.options.experimentalMeshes = false
    g.cam = 0
    for i in -1...1 {
      g.addFoe(.brute, g.pos + V2(Float(i) * 3, -8))
      g.monsters[g.monsters.count - 1].life = 1e8
      g.monsters[g.monsters.count - 1].maxLife = 1e8
    }
    tap(g.attackKey)
    step(8)
    snap("Claws")
    tap(6)
    step(46)
    snap("Toss")
    step(60)
    tap(3)
    step(44)
    precondition(g.flight && g.dragonLift > 5)
    snap("Flight")
    tap(7)
    step(31)
    snap("Barrage")
    step(100)
    tap(9)
    step(53)
    snap("Beam")
    precondition(g.dragon.fire)
    step(140)
    tap(3)
    step(60)
    tap(8)
    step(11)
    snap("Rush")
    g.retry()
    g.sail(.solar)
    g.profile.log.options.camera9 = CameraSettings(
      sensitivity: 70, zoom: 100, field: 68, tilt: 0, turnSpeed: 100, invert: false, chase: false)
    g.cooldowns = Array(repeating: 0, count: 5)
    g.nova = 0
    tap(17)
    step(70)
    precondition(abs(g.dragonReduction - 0.9) < 0.0001)
    snap("AlphaSolar")
    tap(40)
    snap("DragonMastery")
    tap(53)
    tap(3)
    send(13)
    step(142)
    send(13, false)
    g.cam = 2.76
    snap("SolarFlight")
    g.cam = 0
    tap(9)
    step(45)
    snap("SolarBeam")
    g.retry()
    Language.english = false
    print("11.0 • Alpha Dragon, six skills, flight, claw attacks and drops rendered")
    Language.english = true
    g.cooldowns = Array(repeating: 0, count: 5)
    g.nova = 0
    tap(17)
    step(8)
    tap(17)
    step(76)
    precondition(g.hybrid && !g.alpha && g.hp == 25100 && g.stamina == 25100)
    precondition(abs(g.dragonReduction - 0.55) < 0.0001)
    snap("HybridSolar")
    g.profile.log.options.camera9 = CameraSettings()
    g.noticeTime = 0
    g.cam = 2.88
    snap("HybridPortrait")
    g.profile.log.options.experimentalMeshes = true
    snap("HybridDetailed")
    g.profile.log.options.experimentalMeshes = false
    for i in 0..<120 {
      g.step = Float(i) * 0.18
      g.cast = g.strikeDuration * Float(i % 20) / 20
      var model = Mesh()
      model.hybridBody(g)
      precondition(
        model.vertices.allSatisfy { $0.p.x.isFinite && $0.p.y.isFinite && $0.p.z.isFinite })
    }
    g.cast = 0
    g.cam = 0
    g.pos = V2(19, -36)
    g.safe = 60
    tap(g.attackKey)
    step(7)
    snap("HybridClaws")
    tap(3)
    send(13)
    step(90)
    send(13, false)
    precondition(g.flight && g.hybrid && length(g.playerVelocity) > 24)
    snap("HybridFlight")
    g.cam = 2.67
    snap("HybridAir")
    g.cam = 0
    tap(9)
    step(56)
    snap("HybridBeam")
    step(122)
    tap(17)
    step(28)
    precondition(!g.transformed && g.flight)
    g.sail(.kitsu)
    tap(35)
    tap(123)
    tap(53)
    precondition(g.profile.autoAim)
    g.monsters = []
    g.pos = V2(0, -44)
    g.cam = 0
    g.noticeTime = 0
    g.nova = 0
    g.cooldowns = Array(repeating: 0, count: 5)
    g.addFoe(.king, g.pos + V2(1.8, -8))
    g.monsters[0].ice = 5
    step(5)
    precondition(g.aimID == g.monsters[0].id)
    snap("AutoAim")
    tap(53)
    snap("BabyPause")
    tap(53)
    tap(35)
    tap(17)
    tap(3)
    precondition(g.profile.autoAim)
    snap("DifficultyAway")
    tap(53)
    g.retry()
    Language.english = true
    g.equip(.sunfall)
    g.profile.log.levels[Weapon.sunfall.i] = 500
    tap(11)
    g.shopIndex = Weapon.sunfall.i
    snap("SwordStats")
    tap(53)
    g.pos = V2(0, -44)
    g.monsters = []
    g.addFoe(.king, g.pos + V2(0, -4.5))
    g.monsters[0].maxLife = 12_000_000
    g.monsters[0].life = 12_000_000
    g.monsters[0].ice = 10
    g.noticeTime = 0
    g.shoot(true)
    for _ in 0..<90 {
      step(1)
      if g.combo == 2 { break }
    }
    precondition(g.combo == 2)
    snap("SwordCombo")
    for _ in 0..<45 {
      step(1)
      if g.combo == 0 { break }
    }
    g.shoot(false)
    precondition(g.combo == 0 && !g.links.isEmpty)
    snap("SwordFinisher")
    g.profile.log.options.experimentalMeshes = true
    for form in [DragonForm.alpha, .hybrid] {
      g.retry()
      g.cooldowns = Array(repeating: 0, count: 5)
      g.nova = 0
      g.safe = 60
      g.pos = V2(0, -64)
      g.monsters = []
      let label = form == .alpha ? "Alpha" : "Hybrid"
      for point in [V2(0, -11), V2(-6, -13), V2(8, -15), V2(4, -21), V2(-5, -19)] {
        g.addFoe(.brute, g.pos + point)
        let j = g.monsters.count - 1
        g.monsters[j].maxLife = 12_000_000
        g.monsters[j].life = 12_000_000
        g.monsters[j].ice = 25
      }
      tap(17)
      if form == .hybrid { tap(17) }
      step(70)
      precondition(g.currentForm == form)
      tap(40)
      snap(label + "Skills")
      Language.english = false
      snap(label + "SkillsRO")
      Language.english = true
      tap(53)
      tap(7)
      step(form == .alpha ? 71 : 52)
      precondition(g.dragon.shower?.landed == 2 && g.monsters.allSatisfy { $0.life < 12_000_000 })
      snap(label + "Shower")
      step(form == .alpha ? 104 : 64)
      snap(label + "Meteor")
      let end = g.dragon.shower!.end
      step(Int(ceil((end - g.dragon.shower!.age) * 60)) + 2)
      precondition(g.dragon.shower == nil)
      tap(6)
      step(form == .alpha ? 19 : 13)
      precondition(g.dragon.diving && g.dragonLift > 5)
      snap(label + "Leap")
      step(form == .alpha ? 33 : 26)
      precondition(g.dragon.slam?.impacted == true && g.dragonLift == 0)
      snap(label + "Slam")
      step(40)
      precondition(g.dragon.slam == nil)
    }
    g.profile.log.options.experimentalMeshes = false
    print("12.1 • Terrain culling, detailed meshes, dragon geometry and settings OK")
    print("11.5 • Dragon Slam and Fire Shower in both forms, EN/RO, impact and recovery OK")
    g.retry()
    Language.english = false
    print("11.4 • Mastery panels, both dragon forms and sword finisher OK")
    print("11.3 • Five difficulties, town restriction and auto-aim reticle OK")
    print("11.1 • Full health and stamina, Hybrid Dragon, claws, flight, beam and revert OK")
    try! FileManager.default.removeItem(at: directory)
    print("Three saves, settings, 777, Yuki, portal and upgrades OK")
    let clock = CACurrentMediaTime()
    let d = MTLTextureDescriptor.texture2DDescriptor(
      pixelFormat: .bgra8Unorm, width: 1920, height: 1164, mipmapped: false)
    d.usage = [.renderTarget, .shaderRead]
    let tex = renderer.device.makeTexture(descriptor: d)!
    for i in 0..<100 {
      g.tick(1 / 60)
      let cmd = renderer.frame(tex, g)
      cmd.commit()
      if i == 99 {
        cmd.waitUntilCompleted()
        precondition(cmd.error == nil)
      }
    }
    print("100 Metal frames", CACurrentMediaTime() - clock)
    print("Input, menus, map, world, bosses and cyclone OK")
    NSApp.terminate(nil)
  }
}
