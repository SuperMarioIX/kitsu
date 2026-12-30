import AppKit
import simd

extension Canvas {
  // All three scales share a single chart generated from the playable terrain.
  static let maps: [CGImage] = Domain.allCases.map { d in
    image(1450, 1450) { ctx in
      ctx.translateBy(x: 725, y: 725)
      ctx.scaleBy(x: 1450.0 / 1800, y: 1450.0 / 1800)
      Canvas(c: ctx).chart(d)
    }
  }
  static let island = image(780, 780) { ctx in
    ctx.translateBy(x: 390, y: 390)
    ctx.scaleBy(x: 2.5, y: 2.5)
    Canvas(c: ctx).chart(.kitsu)
  }
  func chart(_ d: Domain) {
    var rng = Random(1625)
    func xy(_ v: V2) -> [D] { [D(v.x), D(v.y)] }
    let edge = (0...480).map { j -> V2 in
      let u = dir(tau * Float(j) / 480)
      return u * d.rim(u)
    }
    let coast = edge.flatMap(xy)
    c.setLineJoin(.round)
    c.setLineCap(.round)
    for j in 0..<4 { line(coast, 0x3dbbd5, 32 - D(j) * 8, 0.21) }
    line(coast, 0xadf8ec, 10, 0.59)
    local(0, 3) { line(coast, ink, 7, 0.73) }
    line(coast, 0xffdc93, 5)
    c.saveGState()
    c.beginPath()
    c.addLines(between: edge.map { Pt(x: D($0.x), y: D($0.y)) })
    c.closePath()
    c.clip()
    let colors =
      d == .kitsu ? [0xc4af68, 0x9c4e4b, 0x78bdd2, 0x438e65, 0xd89348, 0x7660aa] : d.palette
    for z in stride(from: -860, through: 860, by: 8) {
      for x in stride(from: -860, through: 860, by: 8) {
        let p = V2(Float(x), Float(z))
        if length(p) > d.rim(p) + 9 { continue }
        let t = colors[d.region(p)]
        rect(D(x), D(z), 8.4, 8.4, t)
        let height = d.elevation(p)
        let slope = d.elevation(p + V2(6, 6)) - height
        let weight = D(min(0.36, abs(slope) * 0.042))
        if weight > 0.02 { rect(D(x), D(z), 8.4, 8.4, slope > 0 ? cream : ink, 0, weight) }
        if height > 46 { rect(D(x), D(z), 8.4, 8.4, cream, 0, 0.26) }
      }
    }
    for _ in 0..<2700 {
      let p = dir(rng.range(0, tau)) * sqrt(rng.range(125, 484000))
      local(D(p.x), D(p.y), D(rng.range(0.6, 1.6))) {
        poly([-5, 0, 1, -3, 6, 2, 0, 3], rng.next() < 0.5 ? cream : ink, 0.105)
      }
    }
    for _ in 0..<600 {
      let p = dir(rng.range(0, tau)) * sqrt(rng.range(630, 420000))
      local(D(p.x), D(p.y), D(rng.range(0.4, 1.25))) {
        let tint =
          d == .kitsu
          ? [0xffa434, 0xfd6d4c, 0xcfffff, 0x4fe499, 0xffdc6d, 0xb984ff][d.region(p)] : d.color
        poly([-4, 1, 0, -4, 6, 1, 2, 3], ink, 0.37)
        if d == .solar || rng.next() > 0.6 {
          poly([-3, 0, 0, -10, 4, 0, 1, 2], ink, 0.5)
          poly([-3, 0, 0, -10, 1, 2], tint)
        } else {
          rect(-0.9, -4, 1.8, 6, ink)
          circle(0, -4, 3.9, ink, 0, 0.54)
          circle(-0.4, -5, 3.6, tint)
          circle(-1.6, -6, 1.7, cream, 0, 0.42)
        }
      }
    }
    for peak in d.peaks + [
      Domain.volcano, Domain.needle, Summit(position: Domain.haven, radius: 138, altitude: 90),
    ] {
      let p = peak.position
      local(D(p.x), D(p.y)) {
        for s in 1...3 { circle(0, 0, D(peak.radius) * D(s) * 0.23, cream, 1.2, 0.32) }
        for n in -2...2 {
          local(16 * D(n), D(n * n) + 8, n == 0 ? 1.7 : 1.23) {
            poly([-17, 3, 0, -25, 19, 3, 2, 9], ink, 0.7)
            poly([-17, 3, 0, -25, 2, 9], 0x928599)
            poly([-9, -10, 0, -25, 10, -10, 4, -13, 1, -7, -2, -12, -5, -9, -6, -13], cream)
          }
        }
      }
    }
    for river in d.rivers {
      let stream = river.course.flatMap(xy)
      line(stream,0x123b5c,14,0.86)
      line(stream,0x17b9cf,11)
      line(stream,0x8bfdf0,3)
    }
    var roads = d.routes + d.trails + Domain.ascents.map(\.course)
    if d == .kitsu {
      for i in 0..<6 {
        roads.append([World.axis(i) * 13, World.boss(i)])
        var stream = [D]()
        for j in -17...17 {
          let m = Float(j)
          stream += xy(World.axis(i) * (57 + sin(m * 0.55) * 1.63) + World.lateral(i) * m * 1.45)
        }
        line(stream, ink, 5.7, 0.37)
        line(stream, i == 1 ? 0xff5726 : 0x55d9f5, 4.3)
        line(stream, i == 1 ? gold : cream, 1.1, 0.8)
      }
    }
    for route in roads {
      let path = route.flatMap(xy)
      line(path, ink, 4, 0.5)
      line(path, 0xffe2a1, 2.25)
    }
    for p in d.camps + d.patrols {
      local(D(p.x), D(p.y)) {
        poly([-13, 4, -5, -8, 1, 0, 7, -5, 14, 4], ink)
        poly([-11, 4, -5, -6, 1, 4], 0xfabd45)
        poly([-5, -6, 1, 4, 6, 4, 0, -6], 0xc5472c)
      }
    }
    circle(0, 0, 18, ink, 0, 0.7)
    circle(0, 0, 18, d.color, 1.5)
    for j in -1...1 {
      local(D(j) * 10, D(abs(j)) * 5, j == 0 ? 1 : 0.65) {
        rect(-6, -6, 12, 15, cream)
        poly([-10, -6, 0, -18, 10, -6, 0, -4], 0xef533b)
        rect(-2, 1, 4, 8, ink)
      }
    }
    c.restoreGState()
    for (width, alpha) in [(D(18), D(0.25)), (6, 0.96), (2, 1)] {
      line(coast, width == 2 ? 0xfffadf : 0xffde93, width, alpha)
    }
    for k in 1...3 {
      let outline = edge.map { $0 + unit($0) * Float(k * 17) }
      line(outline.flatMap(xy), 0x65f2f2, 1.8, 0.43 / D(k))
    }
  }
}
extension HUD {
  func expanseMap() {
    let y = h / 2
    let x = mid - 258
    let d = g.land
    a.gradient(Rect(x: 0, y: 0, width: w, height: h), [0x0b1633, 0x12334f, 0x0b1427])
    a.glow(x, y, 495, 0x159eb8, 0.53)
    var rng = Random(27)
    for _ in 0..<380 {
      let u = D(rng.next()) * (mid + 66)
      let v = D(rng.next()) * h
      a.line([u - 5, v, u, v - 2, u + 5, v], 0x80efea, 1.2, 0.25)
    }
    a.rect(mid + 57, 0, w - mid - 57, h, ink, 0, 0.74)
    a.text(d.name.uppercased(), mid - 565, y - 328, 27, cream, titleFont, 0, 1, 2)
    a.text("N", mid - 546, y - 245, 18, ivory, heavy)
    a.local(mid - 546, y - 204) {
      a.star(0, 0, 23, gold)
      a.diamond(0, 0, 9, ink)
    }
    let size: D = 1800 * g.atlasScale
    a.c.draw(
      Canvas.maps[d.i], in: Rect(x: x - size / 2, y: y - size / 2, width: size, height: size))
    if g.trailPage {
      sideBoard()
      return
    }
    for j in 0..<4 where j != 3 || g.met(3) {
      let point = l.chartPoint(d.guides[j], g.atlasScale)
      a.diamond(point.x, point.y, 13, ink)
      a.diamond(point.x, point.y, 9, Domain.trailColors[j])
    }
    for j in 0..<3 where g.openVault(j) {
      let pt = l.chartPoint(Domain.shrines[j], g.atlasScale)
      a.star(pt.x, pt.y, 13, g.emptied(j) ? cream : gold)
    }
    if let goal = g.trackedPoint {
      let delta = goal - g.pos
      let steps = max(1, Int(D(length(goal - g.pos)) * g.atlasScale / 9))
      for j in 0...steps {
        let p = l.chartPoint(g.pos + delta * Float(j) / Float(steps), g.atlasScale)
        a.circle(p.x, p.y, 3, ink)
        a.circle(p.x, p.y, 2, cream)
      }
    }
    outpostChart()
    if g.atHome && g.met(3) {
      let cave = l.chartPoint(Jade.door, g.atlasScale)
      a.diamond(cave.x,cave.y,10,ink)
      a.diamond(cave.x,cave.y,7,0x5bffca)
      outlineButton(l.caveButton,Jade.title,"C",0x83ffda)
    }
    outlineButton(l.trailSwitch, tr("Misiuni secundare", "Side quests"), "9", 0x69ffda)
    a.fit(
      tr("Destinații", "Destinations"), mid + 90, y - 313, g.atHome ? 151 : 428, 24, ivory, heavy, 0
    )
    if g.atHome { outlineButton(l.more, tr("Mine și portaluri", "Mines & portals"), "Tab", gold) }
    a.fit(
      g.dawn
        ? tr(
          "Lume trezită   •   Shift + 1–3 pentru salt la vârf",
          "Awakened world   •   Shift + 1–3 to warp to a peak")
        : tr("Alege un punct pentru traseu.", "Select a marker to track it."), mid + 99, y - 251,
      464, 17, g.dawn ? d.color : mist, bold, 0)
    for (i, v) in (d.stations + d.camps).enumerated() {
      let p = l.chartPoint(v, g.atlasScale)
      let r = l.pointRow(i)
      let marked = g.course == i + 3 || over(r)
      let done = i < 3 ? g.profile.saga.beacons.contains(g.contractID(i)) : i == 3 && g.done(2)
      let color = done ? 0x68ffe4 : i < 3 ? gold : i == 3 ? 0xff765e : 0xb9c3ff
      let label = i < 4 ? d.sites[i] : tr("Tabără", "Camp") + "   •   " + d.place(v)
      a.rect(r.minX, r.minY, r.width, r.height, color, 11, marked ? 0.25 : 0.085)
      if marked {
        a.rect(r.minX, r.minY, r.width, r.height, color, 11, 1, 1.3)
        a.circle(p.x, p.y, 22, cream, 2)
      }
      for q in [p, Pt(x: r.minX + 30, y: r.midY)] {
        let size: D = q.x < mid + 57 ? max(6, 11 * g.atlasScale / 0.355) : 16
        a.circle(q.x, q.y, size + 2, ink)
        a.circle(q.x, q.y, size, color)
        a.text(String(i + 1), q.x, q.y, size, ink, heavy)
      }
      a.fit(label, r.minX + 61, r.midY, 290, 17, ivory, heavy, 0)
      if g.dawn && i < 3 {
        let b = l.peakButton(i)
        a.rect(b.minX, b.minY, b.width, b.height, over(b) ? cream : color, 9)
        a.text(tr("Salt", "Warp"), b.midX, b.midY, 16, ink, heavy)
      } else {
        a.text(done ? "✓" : "\(Int(length(v-g.pos))) m", r.maxX - 18, r.midY, 16, color, bold, 1)
      }
    }
    let pt = l.chartPoint(g.pos, g.atlasScale)
    a.local(pt.x, pt.y, 1, D(g.cam)) {
      a.poly([-11, 10, 0, -17, 11, 10, 0, 6], ink)
      a.poly([-7, 7, 0, -12, 7, 7, 0, 3], 0x6dffff)
    }
    a.text(
      tr(
        "1–3   Focare      •      4   Gardian      •      5–8   Tabere",
        "1–3   Beacons      •      4   Guardian      •      5–8   Camps"), mid + 328, y + 324, 15, mist,
      bold)
    backButton(tr("Închide harta", "Close map"), "M")
  }
}
