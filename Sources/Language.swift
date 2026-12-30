import Foundation

// One display language for the entire app, including the save picker.
enum Language {
  static var english = false
  static let key = "KitsuDisplayLanguage"
  static func read(_ preferences: UserDefaults) {
    english = preferences.string(forKey: key) == "en"
  }
  static func write(_ preferences: UserDefaults) {
    preferences.set(english ? "en" : "ro", forKey: key)
  }
}
func tr(_ ro: String, _ en: String) -> String { Language.english ? en : ro }
