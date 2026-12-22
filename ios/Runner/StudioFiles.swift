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

  /// Writes [bytes] into a folder the person picked, as [name] or, if that is
  /// taken, "name (1)" and so on, never replacing an existing file.
  @discardableResult
  static func saveNew(_ bytes: Data, named name: String, in folder: URL) throws -> URL {
    guard !name.isEmpty, !name.contains("/"), !name.hasPrefix(".") else {
      throw CocoaError(.fileWriteInvalidFileName)
    }
    let base = (name as NSString).deletingPathExtension
    let ext = (name as NSString).pathExtension
    for n in 0..<1000 {
      let candidate = n == 0 ? name : "\(base) (\(n))" + (ext.isEmpty ? "" : ".\(ext)")
      let target = folder.appendingPathComponent(candidate)
      var coordination: NSError?
      var failure: Error?
      var taken = false
      NSFileCoordinator().coordinate(writingItemAt: target, options: [], error: &coordination) { url in
        if FileManager.default.fileExists(atPath: url.path) {
          taken = true
          return
        }
        do {
          try bytes.write(to: url, options: .withoutOverwriting)
        } catch let error as CocoaError where error.code == .fileWriteFileExists {
          taken = true
        } catch {
          failure = error
        }
      }
      if let error = coordination ?? failure { throw error }
      if !taken { return target }
    }
    throw CocoaError(.fileWriteFileExists)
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
