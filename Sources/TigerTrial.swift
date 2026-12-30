import Foundation
import simd

enum TigerEvent {
  case rock(Vein)
  case defeat(Breed)
  case sale(Int)
  case offering(Mineral)
  case seal(Int)
}
struct TigerTrial {
  enum Goal {
    case quarry, galleries
    case tribute(Mineral)
    case ember, bosses, titan, cavern, trade, seals, kraken, army, jade, guardians, eclipse, rulers,
      nadir, emperor
  }
  let goal: Goal, total: Int, ro: String, en: String
  var title: String { tr(ro, en) }
  init(_ goal: Goal, _ total: Int, _ ro: String, _ en: String) {
    self.goal = goal
    self.total = total
    self.ro = ro
    self.en = en
  }
  // Steps advance only through new events after Rai grants the contract.
  static let steps: [TigerTrial] = [
    .init(.quarry, 8, "Sparge 8 filoane.", "Break 8 deposits."),
    .init(
      .galleries, 6, "Sparge un filon în fiecare din cele 6 mine Kitsu.",
      "Break a deposit in each of Kitsu’s 6 mines."),
    .init(
      .tribute(.stone), 125, "Predă 125 de pietre la forjă.", "Deliver 125 Stone to the forgery."),
    .init(.ember, 6, "Sparge 6 filoane de Jar în Kitsu.", "Break 6 Ember deposits in Kitsu."),
    .init(
      .trade, 75000, "Câștigă 75.000 din vânzări la forjă.",
      "Earn 75,000 selling minerals at the forgery."),
    .init(
      .bosses, 6, "Învinge cei 6 șefi regionali din Kitsu la 4× sau mai sus.",
      "Defeat all 6 Kitsu region bosses on 4× or higher."),
    .init(
      .titan, 4, "Sparge 4 filoane Titan de 80.000 PV.", "Shatter 4 Titan deposits with 80,000 HP."),
    .init(
      .tribute(.iron), 45, "Predă 45 de bucăți de fier la forjă.", "Deliver 45 Iron to the forgery."
    ),
    .init(
      .cavern, 12, "Sparge fiecare filon din Peștera de Jad o dată.",
      "Break all 12 different Jade Cavern deposits."),
    .init(
      .tribute(.quartz), 25, "Predă 25 de bucăți de cuarț la forjă.",
      "Deliver 25 Quartz to the forgery."),
    .init(
      .seals, 3, "Activează cu Enter sigiliul de pe Turnul Nordului în fiecare lume.",
      "Use Enter at North Spire in all 3 worlds."),
    .init(
      .kraken, 1, "Învinge Krakenul în Marea de Perle la 4× sau mai sus.",
      "Slay the Pearl Sea Kraken on 4× or higher."),
    .init(
      .jade, 12, "Sparge 12 filoane mari sau Titan de Jad în peșteră.",
      "Break 12 Large or Titan Jade deposits in the cave."),
    .init(
      .tribute(.goldOre), 20, "Predă 20 de bucăți de aur la forjă.",
      "Deliver 20 Gold to the forgery."),
    .init(
      .army, 75, "Elimină 75 de inamici în Imperiul Solar la 8× sau mai sus.",
      "Defeat 75 Solar Empire enemies on 8× or higher."),
    .init(
      .guardians, 3, "Învinge 3 gardieni diferiți din portaluri la 8× sau mai sus.",
      "Defeat 3 distinct realm guardians on 8× or higher."),
    .init(
      .eclipse, 12, "Sparge 12 filoane Titan cu târnăcopul Eclipsă.",
      "Shatter 12 Titan deposits with the Eclipse pick."),
    .init(
      .tribute(.opal), 12, "Predă 12 bucăți de opal la forjă.", "Deliver 12 Opal to the forgery."),
    .init(
      .rulers, 3, "Învinge cei 3 suverani ai lumilor la 8× sau mai sus.",
      "Slay all 3 world sovereigns on 8× or higher."),
    .init(.nadir, 1, "Învinge-l pe Nadir la 8× sau mai sus.", "Defeat Nadir on 8× or higher."),
    .init(
      .emperor, 1, "Învinge-l pe Aurex în Apocalipsă 20×.", "Defeat Aurex on Hell’s Doomsday 20×."),
  ]
}
extension Arena {
  var tigerStep: TigerTrial? {
    let n = profile.mine.progress
    return TigerTrial.steps.indices.contains(n) ? TigerTrial.steps[n] : nil
  }
  var tigerSeal: Bool {
    guard let s = tigerStep, case .seals = s.goal else { return false }
    return surface && !profile.mine.marks.contains(land.i) && bodyLift < 2.5
      && length(pos - Domain.needle.position) < 5
  }
  func advanceTiger(_ event: TigerEvent) {
    guard let s = tigerStep else { return }
    var value = 1
    var mark: Int?
    switch (s.goal, event) {
    case (.quarry, .rock): break
    case (.galleries, .rock(let v)) where v.id < Vein.all.count: mark = v.zone
    case (.tribute(let m), .offering(let offered)) where m == offered: value = s.total
    case (.ember, .rock(let v)) where v.mineral == .ember: break
    case (.trade, .sale(let coins)): value = coins
    case (.bosses, .defeat(let b))
    where land == .kitsu && surface && profile.difficulty >= 4
      && World.regions.contains(where: { $0.boss == b }):
      mark = b.rawValue
    case (.titan, .rock(let v)) where v.size == 3: break
    case (.cavern, .rock(let v)) where inCave && v.id >= Vein.all.count: mark = v.id
    case (.seals, .seal(let id)) where tigerSeal && id == land.i: mark = id
    case (.kraken, .defeat(.kraken)) where land == .coral && profile.difficulty >= 4: break
    case (.jade, .rock(let v)) where inCave && v.mineral == .jade && v.size >= 2: break
    case (.army, .defeat) where surface && land == .solar && profile.difficulty >= 8: break
    case (.guardians, .defeat(let b)) where b.guardian && profile.difficulty >= 8: mark = b.rawValue
    case (.eclipse, .rock(let v)) where v.size == 3 && profile.pick == .eclipse: break
    case (.rulers, .defeat(let b)) where b.sovereign && profile.difficulty >= 8: mark = b.rawValue
    case (.nadir, .defeat(.nadir)) where profile.difficulty >= 8: break
    case (.emperor, .defeat(.emperor)) where land == .solar && profile.difficulty >= 20: break
    default: return
    }
    if let key = mark, !profile.mine.marks.insert(key).inserted { return }
    profile.mine.count += value
    if profile.mine.count >= s.total {
      profile.mine.progress += 1
      profile.mine.count = 0
      profile.mine.marks = []
      digging.response = 5
      sound(.clear)
    }
    // Kill, sale and rock events are saved by their respective transactions.
  }
  var tigerText: String {
    if let s = tigerStep { return s.title }
    if profile.mine.progress < 0 {
      return tr(
        "Caută-l pe Rai la est de Turnul Nordului în Imperiul Solar.",
        "Find Rai east of North Spire in the Solar Empire.")
    }
    return profile.mine.picks.contains(.tiger)
      ? tr("Ai obținut Colțul Tigrului.", "Tigerfang acquired.")
      : tr("Întoarce-te la Rai în Imperiul Solar.", "Return to Rai in the Solar Empire.")
  }
  var tigerCount: String {
    guard let s = tigerStep else { return profile.mine.progress < 0 ? "0 / 21" : "21 / 21" }
    let n: Int
    if case .tribute(let m) = s.goal {
      n = min(s.total, profile.units(m))
    } else {
      n = profile.mine.count
    }
    return "\(n) / \(s.total)"
  }
  var tigerHint: String {
    guard let s = tigerStep else {
      if profile.mine.progress < 0 {
        return tr(
          "Caută o poartă cu steaguri negre și aurii.",
          "Look for black and gold banners beyond the east slope.")
      }
      return tr("Costul final este 1.200.000.", "The final price is 1,200,000 coins.")
    }
    switch s.goal {
    case .tribute:
      return tr(
        "La Forja Tigrului din Kitsu, alege Proba și apasă Enter.",
        "At the Kitsu forgery, open Trials and press Enter.")
    case .bosses:
      return World.regions.filter { !profile.mine.marks.contains($0.boss.rawValue) }.map {
        $0.boss.name
      }.joined(separator: " · ")
    case .galleries:
      return World.regions.indices.filter { !profile.mine.marks.contains($0) }.map {
        World.regions[$0].name
      }.joined(separator: " · ")
    case .cavern:
      return tr(
        "Pe hartă, cercul auriu arată filoanele rămase.",
        "Gold circles on the cavern map mark the remaining veins.")
    case .seals:
      return Domain.allCases.filter { !profile.mine.marks.contains($0.i) }.map { $0.name }.joined(
        separator: " · ")
    case .rulers:
      return Domain.allCases.filter { !profile.mine.marks.contains($0.enemy.rawValue) }.map {
        $0.enemy.name
      }.joined(separator: " · ")
    case .nadir:
      return tr(
        "Învinge primii 3 gardieni, apoi mergi la altarul lui Nadir.",
        "Defeat the first 3 guardians and visit Nadir’s altar.")
    case .guardians:
      return tr(
        "Folosește portalurile din Kitsu. Schimbă dificultatea cu P.",
        "Use Kitsu’s portals. Set difficulty in town with P.")
    case .kraken, .emperor:
      return tr(
        "Activează focarele și termină vânătoarea. Mergi la tron.",
        "Light the beacons, finish the hunt and visit the throne.")
    case .army:
      return tr(
        "P în oraș pentru dificultate. O pentru lumi.",
        "Use P in town for difficulty. O opens worlds.")
    case .jade, .titan, .eclipse:
      return tr(
        "M apoi C în Kitsu pentru peștera din Senka.",
        "M then C in Kitsu tracks the cavern after you find Senka.")
    default:
      return tr(
        "În Kitsu, M apoi Tab arată minele. B echipează târnăcopul.",
        "In Kitsu, M then Tab shows mines. B equips the pickaxe.")
    }
  }
}
