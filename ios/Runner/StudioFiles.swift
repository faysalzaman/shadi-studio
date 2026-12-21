import Foundation

/// These are the two persisted keys in lib/core/store.dart.
/// Keep the file names independent of the strings passed over the channel.
enum StudioKey: String {
  case cards = "cards.v1"
  case language

  var filename: String {
    switch self {
    case .cards: return "cards-v1.json"
    case .language: return "language.txt"
    }
  }
}

struct StudioFiles {
  let directory: URL

  static func appStorage() throws -> StudioFiles {
    let base = try FileManager.default.url(
      for: .applicationSupportDirectory, in: .userDomainMask,
      appropriateFor: nil, create: true
    )
    return StudioFiles(directory: base.appendingPathComponent("ShaadiStudio", isDirectory: true))
  }

  func read(_ key: StudioKey) throws -> String? {
    do {
      return try String(contentsOf: directory.appendingPathComponent(key.filename), encoding: .utf8)
    } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
      return nil
    }
  }

  func write(_ value: String, for key: StudioKey) throws {
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    try Data(value.utf8).write(to: directory.appendingPathComponent(key.filename), options: .atomic)
  }

  /// Use a separate directory per presentation so two invitations never overwrite one another.
  static func stage(_ bytes: Data, pdf: Bool) throws -> URL {
    let folder = FileManager.default.temporaryDirectory
      .appendingPathComponent("Shaadi-" + UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
    let url = folder.appendingPathComponent(pdf ? "Invitation.pdf" : "Invitation.png")
    do {
      try bytes.write(to: url, options: .atomic)
      return url
    } catch {
      try? FileManager.default.removeItem(at: folder)
      throw error
    }
  }
}
