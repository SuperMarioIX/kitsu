import Foundation

// A user can stage one save in the game's own external files directory over USB.
// Import on cold start only. Never replace a phone save, even a damaged one.
extension GameFiles {
  func receiveSave(from inbox: URL) throws -> Int? {
    let source = GameFiles(directory: inbox)
    guard source.exists(0) else { return nil }
    let manager = FileManager.default
    let incoming = source.path(0)
    let attributes = try manager.attributesOfItem(atPath: incoming.path)
    guard attributes[.type] as? FileAttributeType == .typeRegular,
      let bytes = attributes[.size] as? NSNumber, (1...1_048_576).contains(bytes.intValue)
    else { throw ImportError.invalid }
    let data = try Data(contentsOf: incoming)
    // Decode the exact bytes that will be installed, out of reach of the USB writer.
    let work = directory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try manager.createDirectory(at: work, withIntermediateDirectories: false)
    defer { try? manager.removeItem(at: work) }
    let staging = GameFiles(directory: work)
    try data.write(to: staging.path(0))
    guard staging.valid(0) != nil else { throw ImportError.invalid }
    if let duplicate = (0..<3).first(where: { (try? Data(contentsOf: path($0))) == data }) {
      try? manager.removeItem(at: incoming)
      return duplicate
    }
    guard let index = (0..<3).first(where: { !exists($0) }) else { throw ImportError.full }
    try manager.moveItem(at: staging.path(0), to: path(index))
    guard valid(index) != nil, try Data(contentsOf: path(index)) == data else {
      throw ImportError.invalid
    }
    try? manager.removeItem(at: incoming)
    return index
  }
  enum ImportError: Error { case invalid, full }
}
