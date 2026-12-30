import Foundation
import simd

extension Arena {
  var atlasScale: D { min(0.355, 278 / max(1, D(length(pos)))) }
}
extension Layout {
  var trailSwitch: Rect { Rect(x: mid - 199, y: h / 2 - 351, width: 229, height: 46) }
  func sideRow(_ i: Int) -> Rect {
    Rect(x: mid + 87, y: h / 2 - 267 + D(i) * 45 + (i >= 4 ? 19 : 0), width: 480, height: 40)
  }
  var sideAction: Rect { Rect(x: mid + 87, y: h / 2 + 265, width: 248, height: 50) }
  var sideWarp: Rect { Rect(x: mid + 346, y: h / 2 + 265, width: 221, height: 50) }
}
extension HUD {
  func trailHUD() {
    guard g.surface else { return }
    if g.voyage.offshore > 0 {
      let y: D = g.trackedPoint == nil ? 142 : 204
      let delta = g.voyage.beach - g.pos
      let c = g.voyage.offshore >= 850 ? 0xff915b : 0x86ffea
      a.rect(mid - 149, y - 18, 298, 36, ink, 11, 0.91)
      a.local(mid - 126, y, 1, D(yaw(delta) - g.cam)) { a.poly([-8, 8, 0, -11, 8, 8, 0, 3], c) }
      let label =
        g.voyage.offshore >= 850
        ? tr("Întoarcere în ", "Rescue in ") + String(Int(ceil(1000 - g.voyage.offshore))) + " m"
        : tr("Înapoi la țărm", "Back to shore")
      a.fit(label, mid + 14, y, 236, 16, c)
    } else if g.sprintTime > 0 {
      a.rect(mid - 67, 205, 134, 35, ink, 10, 0.9)
      a.text(String(format: "%.1f s", Double(g.sprintTime)), mid, 222, 17, gold, heavy)
    } else if g.inTown && g.noticeTime <= 0 && g.trackedPoint == nil {
      a.rect(mid - 116, 88, 232, 34, ink, 11, 0.87)
      a.text(tr("M → 9   Misiuni secundare", "M → 9   Side quests"), mid, 105, 16, 0x93ffdf, bold)
    }
  }

  func sideBoard() {
    let d = g.land
    let selected = g.trailSelection
    let y = h / 2
    let x = mid + 87
    let hidden = !g.met(3)
    outlineButton(l.trailSwitch, tr("Destinații", "Destinations"), "9", 0x8ef6e1)
    a.text(tr("Misiuni secundare", "Side quests"), x, y - 313, 27, cream, heavy, 0)
    let finished = (0..<12).filter(g.jobDone).count
    a.text("\(finished) / 12", x + 471, y - 313, 20, gold, heavy, 1)
    let target = g.trailTarget(selected).0
    let steps = max(1, Int(D(length(target - g.pos)) * g.atlasScale / 9))
    for j in 0...steps {
      let q = l.chartPoint(g.pos + (target - g.pos) * Float(j) / Float(steps), g.atlasScale)
      a.circle(q.x, q.y, 3, ink)
      a.circle(q.x, q.y, 1.9, cream)
    }
    let active = l.chartPoint(target, g.atlasScale)
    a.circle(active.x, active.y, 20, gold, 2.5)
    let labels = d.guidesByName
    for j in 0..<7 {
      let isGuide = j < 4
      let i = isGuide ? j : j - 3
      let c = Domain.trailColors[i]
      let lost = j == 3 && hidden
      let seal = !isGuide && !g.openVault(j - 4)
      let label =
        isGuide ? (lost ? tr("Sat ascuns", "Hidden village") : labels[i]) : d.vaultName(j - 4)
      let r = l.sideRow(j)
      let here = selected == j
      a.rect(r.minX, r.minY, r.width, r.height, c, 10, here ? 0.27 : over(r) ? 0.16 : 0.07)
      if here { a.rect(r.minX, r.minY, r.width, r.height, c, 10, 1, 1.5) }
      a.circle(x + 23, r.midY, 13, c)
      a.text(String(j + 1), x + 23, r.midY, 15, ink, heavy)
      a.fit(label, x + 46, r.midY, 207, 17, ivory, heavy, 0)
      var detail = ""
      if isGuide {
        let k = (0..<3).filter { g.jobDone(3 * i + $0) }.count
        detail = lost ? "?" : (g.met(i) ? "◆   " : "") + "\(k) / 3"
      } else {
        detail = seal ? tr("Sigilat", "Sealed") : g.emptied(j - 4) ? "✓" : tr("Deschis", "Open")
      }
      a.text(detail, x + 463, r.midY, 15, c, bold, 1)
      if !lost && !seal {
        let point = l.chartPoint(isGuide ? d.guides[i] : Domain.shrines[j - 4], g.atlasScale)
        a.circle(point.x, point.y, 15, ink)
        a.circle(point.x, point.y, 12, c)
        a.text(String(j + 1), point.x, point.y, 14, ink, heavy)
      }
    }
    let me = l.chartPoint(g.pos, g.atlasScale)
    a.local(me.x, me.y, 1, D(g.cam)) {
      a.poly([-11, 11, 0, -17, 11, 11, 0, 6], ink)
      a.poly([-7, 7, 0, -12, 7, 7, 0, 3], 0x8bffff)
    }
    var title = ""
    var hint = ""
    var reward = ""
    var status = ""
    var action = tr("Traseu", "Track")
    if selected >= 4 {
      let j = selected - 4
      title = d.vaultName(j)
      hint =
        g.openVault(j)
        ? tr("Caută lada în centrul sanctuarului.", "Look for the chest in the center.")
        : tr("Termină cele trei misiuni pentru ", "Finish all three quests for ") + labels[j + 1]
          + "."
      status = g.emptied(j) ? tr("Tezaur găsit", "Treasure claimed") : "+8000   •   1500 XP"
      reward =
        [
          tr("Înot +50%", "Swim speed +50%"), tr("Viteză pe uscat +15%", "Running speed +15%"),
          tr("Costul zborului −25%", "Flight cost −25%"),
        ][j]
    } else if selected == 3 && hidden {
      title = tr("Dincolo de creastă", "Beyond the ridge")
      hint = tr("Urmează felinarele lui ", "Follow the lanterns of ") + labels[0] + "."
      status = tr("Un drum spre vest trece printre stânci.", "A path leads west through the rocks.")
      reward = tr(
        "Descoperă satul pentru călătorie rapidă.", "Discover the village to unlock fast travel.")
    } else if let n = g.nextJob(selected) {
      let job = d.job(n)
      let k = g.jobCount(n)
      let taken = g.jobTaken(n)
      let done = k == job.total
      let near = g.nearGuide == selected
      title = job.title
      hint = job.hint
      let npc = labels[selected]
      if !taken {
        status = near ? tr("Misiune nouă", "New quest") : tr("Vorbește cu ", "Speak to ") + npc
      } else if done {
        status = tr("Revino la ", "Return to ") + npc
      } else {
        status =
          "\(k) / \(job.total)   •   "
          + (job.action == .use
            ? tr("Enter la semn", "Enter at the marker") : tr("În curs", "In progress"))
      }
      if near && (!taken || done) {
        action = done ? tr("Premiu", "Claim") : tr("Acceptă", "Accept")
      }
      reward = "+\(g.questGold(n))   •   \(g.questPoints(n)) XP"
      if n % 3 == 2 && selected > 0 { reward += "   •   " + d.vaultName(selected - 1) }
    } else {
      title = labels[selected] + "   ✓"
      hint = tr("Ai terminat toate misiunile.", "All three quests complete.")
      status = selected == 0 ? d.havenName : d.vaultName(selected - 1)
      reward = tr("Călătorie rapidă disponibilă", "Fast travel available")
    }
    a.rect(x, y + 82, 480, 167, 0x27354e, 16, 0.8)
    a.fit(title, x + 18, y + 111, 444, 21, cream, heavy, 0)
    a.fit(hint, x + 18, y + 148, 444, 16, ivory, bold, 0)
    a.fit(status, x + 18, y + 184, 444, 16, 0x86ffed, bold, 0)
    a.fit(reward, x + 18, y + 220, 444, 16, gold, bold, 0)
    outlineButton(l.sideAction, action, "Enter", gold)
    if selected < 4 && g.met(selected) && g.sprintTime <= 0 {
      outlineButton(l.sideWarp, tr("Salt rapid", "Fast travel"), "F", 0x8ef6e1)
    }
    a.text(
      tr("1–7   Alege     •     M   Închide", "1–7   Select     •     M   Close"), mid - 258,
      y + 322, 17, cream, bold)
  }
}
