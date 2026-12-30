import Foundation
import simd

extension Layout {
  var searchSites: Rect { Rect(x: mid - 294, y: h / 2 + 296, width: 172, height: 44) }
}
extension HUD {
  func outpostSymbol(_ village: Bool, _ x: D, _ y: D, _ scale: D = 1, _ empty: Bool = false) {
    let c = empty ? 0x8390a5 : village ? 0x80fff0 : 0xffbe5c
    a.local(x, y, scale) {
      a.circle(0, 0, 12, ink)
      a.circle(0, 0, 11, c, 1.3)
      if village {
        a.poly([-8, 0, 0, -7, 8, 0, 5, 0, 5, 6, 1.5, 6, 1.5, 1, -1.5, 1, -1.5, 6, -5, 6, -5, 0], c)
      } else {
        a.poly(
          [
            -7, -4, 0, -8, 7, -4, 5, -4, 5, 0, 3, 0, 5, 7, 2, 7, 0, 2, -2, 7, -5, 7, -3, 0, -5, 0,
            -5, -4,
          ], c)
        a.rect(-3, -4, 6, 2, ink)
      }
    }
  }
  func outpostChart() {
    let sites = g.land.outposts
    let size = max(0.55, g.atlasScale / 0.355)
    for site in sites where site.kind.charted {
      let pt = l.chartPoint(site.center, g.atlasScale)
      if g.outpostCourse?.id == site.id
        || over(Rect(x: pt.x - 11, y: pt.y - 11, width: 22, height: 22))
      {
        a.circle(pt.x, pt.y, 16, cream, 2)
      }
      outpostSymbol(site.kind == .village, pt.x, pt.y, size, g.remaining(site) == 0)
    }
    let x = mid - 258
    let y = l.searchSites.midY
    a.rect(x - 298, y - 27, 596, 54, ink, 14, 0.88)
    outpostSymbol(true, x - 274, y)
    a.fit(tr("Sat", "Village"), x - 254, y, 72, 16, ivory, bold, 0)
    outpostSymbol(false, x - 169, y)
    a.fit(tr("Turn de veghe", "Watchtower"), x - 150, y, 105, 16, ivory, bold, 0)
    outlineButton(l.searchSites, tr("Caută", "Nearest"), "0", gold)
    let total = sites.reduce(0) { $0 + $1.loot.count }
    let count = total - sites.reduce(0) { $0 + g.remaining($1) }
    a.fit(tr("Cufere", "Chests") + "   \(count)/\(total)", x + 217, y, 139, 17, gold, heavy)
  }
}
