import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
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

  @Test func savingIntoAFolderNeverReplacesAFile() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let first = try StudioFiles.saveNew(Data([1]), named: "1 Ayesha.png", in: folder)
    let second = try StudioFiles.saveNew(Data([2]), named: "1 Ayesha.png", in: folder)
    #expect(first.lastPathComponent == "1 Ayesha.png")
    #expect(second.lastPathComponent == "1 Ayesha (1).png")
    #expect(try Data(contentsOf: first) == Data([1]))
    #expect(throws: (any Error).self) { try StudioFiles.saveNew(Data([3]), named: "../x.png", in: folder) }
  }

  /// A landscape JPEG, 3000 by 2000, that its EXIF data turns to portrait.
  private func sideways(in folder: URL) throws -> URL {
    let context = try #require(StudioPhotos.canvas(3000, 2000))
    context.setFillColor(CGColor(srgbRed: 0.2, green: 0.4, blue: 0.8, alpha: 1))
    context.fill(CGRect(x: 0, y: 0, width: 3000, height: 2000))
    let url = folder.appendingPathComponent("camera.jpg")
    let destination = try #require(
      CGImageDestinationCreateWithURL(url as CFURL, UTType.jpeg.identifier as CFString, 1, nil)
    )
    CGImageDestinationAddImage(destination, try #require(context.makeImage()), [
      kCGImagePropertyOrientation: 6,
    ] as CFDictionary)
    #expect(CGImageDestinationFinalize(destination))
    return url
  }

  @Test func importedPhotosAreUprightAndSmall() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let photos = StudioPhotos(directory: folder)
    let name = try photos.importPhoto(from: try sideways(in: folder))
    #expect(name.hasPrefix("photo-") && name.hasSuffix(".jpg"))
    let image = try #require(StudioPhotos.decode(try photos.file(name), maxPixels: 4000))
    #expect(image.width == 1067 && image.height == 1600)
    #expect(throws: (any Error).self) { try photos.file("../cards-v1.json") }
  }

  @Test func aPhotoWithNobodyInItKeepsNothing() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let photos = StudioPhotos(directory: folder)
    let name = try photos.importPhoto(from: try sideways(in: folder))
    #if targetEnvironment(simulator)
    // Vision's segmentation needs a real device; it must still fail cleanly.
    #expect(throws: (any Error).self) { try photos.removeBackground(name) }
    #else
    #expect(throws: NoPersonError.self) { try photos.removeBackground(name) }
    #endif
    #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path).count == 2)
  }

  @Test func storeVersionsCompareNumberByNumber() {
    #expect(StoreRelease.compare("1.10.0", "1.9.3") == 1)
    #expect(StoreRelease.compare("1.0", "1.0.0") == 0)
    #expect(StoreRelease.compare("1.0.0", "1.0.1") == -1)
    #expect(StoreRelease.compare("2", "10") == -1)
  }

  @Test func appStoreLookupOffersOnlyANewerInstallableRelease() throws {
    let reply = Data(#"""
      {"resultCount":1,"results":[{"version":"1.2.0","minimumOsVersion":"16.0",
      "trackViewUrl":"https://apps.apple.com/app/id123?uo=4"}]}
      """#.utf8)
    let release = try #require(StoreRelease(lookup: reply))
    #expect(release.page.host == "apps.apple.com")
    #expect(release.updates("1.0.0", on: "18.2"))
    #expect(!release.updates("1.2.0", on: "18.2"))
    #expect(!release.updates("1.3", on: "18.2"))
    #expect(!release.updates("1.0.0", on: "15.8"))
    #expect(StoreRelease(lookup: Data(#"{"resultCount":0,"results":[]}"#.utf8)) == nil)
    #expect(StoreRelease(lookup: Data("not json".utf8)) == nil)
  }
}
