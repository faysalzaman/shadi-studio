import Foundation
import Testing
@testable import Runner

struct RunnerTests {
  @Test func localDocumentsPreserveLanguageAndDrafts() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: folder) }
    let storage = StudioFiles(directory: folder)
    #expect(try storage.read(.cards) == nil)
    let sample = #"[{"first":"عائشہ","second":"ज़ैन"}]"#
    try storage.write(sample, for: .cards)
    try storage.write("ur", for: .language)
    let reopened = StudioFiles(directory: folder)
    #expect(try reopened.read(.cards) == sample)
    #expect(try reopened.read(.language) == "ur")
    try reopened.write("[]", for: .cards)
    #expect(try storage.read(.cards) == "[]")
    #expect(StudioKey(rawValue: "../bad") == nil)
  }

  @Test func exportsKeepTheirFilenameAndContents() throws {
    let input = Data([0, 1, 2, 255])
    for pdf in [true, false] {
      let file = try StudioFiles.stage(input, pdf: pdf)
      defer { try? FileManager.default.removeItem(at: file.deletingLastPathComponent()) }
      #expect(file.lastPathComponent == (pdf ? "Invitation.pdf" : "Invitation.png"))
      #expect(try Data(contentsOf: file) == input)
    }
  }
}
