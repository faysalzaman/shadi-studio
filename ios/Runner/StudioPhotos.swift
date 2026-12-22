import CoreGraphics
import CoreVideo
import Foundation
import ImageIO
import UniformTypeIdentifiers
import Vision

/// The segmentation found too little of a person to keep.
struct NoPersonError: Error {}

/// Couple photos, kept in the app's private storage. Cards store only a file
/// name, as on Android, because the container path changes between installs.
struct StudioPhotos {
  let directory: URL

  static func appStorage() throws -> StudioPhotos {
    let folder = try StudioFiles.appStorage().directory
      .appendingPathComponent("photos", isDirectory: true)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    return StudioPhotos(directory: folder)
  }

  func file(_ name: String) throws -> URL {
    guard !name.isEmpty, !name.contains("/"), !name.hasPrefix(".") else {
      throw CocoaError(.fileNoSuchFile)
    }
    return directory.appendingPathComponent(name)
  }

  /// Copies a picked image, upright, in sRGB and at most 1600 pixels, as a
  /// JPEG. Returns the new file name.
  func importPhoto(from source: URL) throws -> String {
    guard let image = Self.decode(source, maxPixels: 1600) else {
      throw CocoaError(.fileReadCorruptFile)
    }
    let w = image.width, h = image.height
    guard let context = Self.canvas(w, h) else { throw CocoaError(.fileWriteUnknown) }
    context.setFillColor(CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1))
    context.fill(CGRect(x: 0, y: 0, width: w, height: h))
    context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
    guard let upright = context.makeImage() else { throw CocoaError(.fileWriteUnknown) }
    let name = "photo-\(UUID().uuidString).jpg"
    try Self.write(upright, to: directory.appendingPathComponent(name), type: .jpeg)
    return name
  }

  /// Keeps only the people in photo [name], on the device, and saves them as
  /// a new transparent PNG. Returns the new file name.
  func removeBackground(_ name: String) throws -> String {
    guard let photo = Self.decode(try file(name), maxPixels: 1024) else {
      throw CocoaError(.fileReadCorruptFile)
    }
    let w = photo.width, h = photo.height
    let person = try Self.personMask(photo, width: w, height: h)
    guard let context = Self.canvas(w, h), let data = context.data else {
      throw CocoaError(.fileWriteUnknown)
    }
    context.draw(photo, in: CGRect(x: 0, y: 0, width: w, height: h))
    // Premultiplied RGBA, so colour scales along with alpha.
    let pixels = data.bindMemory(to: UInt8.self, capacity: w * h * 4)
    var kept = 0
    for i in 0..<(w * h) {
      // Smooth the edge between 0.35 and 0.65 to avoid a hard cut.
      let t = min(max((person[i] - 0.35) / 0.3, 0), 1)
      let alpha = Int((t * t * (3 - 2 * t) * 255).rounded())
      if alpha > 127 { kept += 1 }
      for c in 0..<4 {
        let p = i * 4 + c
        pixels[p] = UInt8((Int(pixels[p]) * alpha + 127) / 255)
      }
    }
    if kept < w * h / 100 { throw NoPersonError() }
    guard let cutout = context.makeImage() else { throw CocoaError(.fileWriteUnknown) }
    let result = "cutout-\(UUID().uuidString).png"
    try Self.write(cutout, to: directory.appendingPathComponent(result), type: .png)
    return result
  }

  /// Apple's on-device person segmentation: per pixel of a [width] by
  /// [height] image, the chance that it belongs to a person.
  /// Simulators cannot run it ("Could not create inference context"), so
  /// there it throws; real iPhones and iPads run it on the Neural Engine.
  static func personMask(_ photo: CGImage, width w: Int, height h: Int) throws -> [Float] {
    let request = VNGeneratePersonSegmentationRequest()
    request.qualityLevel = .accurate
    request.outputPixelFormat = kCVPixelFormatType_OneComponent32Float
    try VNImageRequestHandler(cgImage: photo, orientation: .up).perform([request])
    guard let mask = request.results?.first?.pixelBuffer else { throw NoPersonError() }
    CVPixelBufferLockBaseAddress(mask, .readOnly)
    defer { CVPixelBufferUnlockBaseAddress(mask, .readOnly) }
    guard let base = CVPixelBufferGetBaseAddress(mask) else { throw NoPersonError() }
    let mw = CVPixelBufferGetWidth(mask), mh = CVPixelBufferGetHeight(mask)
    let stride = CVPixelBufferGetBytesPerRow(mask) / MemoryLayout<Float>.size
    let values = base.assumingMemoryBound(to: Float.self)
    func at(_ x: Int, _ y: Int) -> Float { values[y * stride + x] }
    // Scale the mask to the photo with bilinear sampling.
    var result = [Float](repeating: 0, count: w * h)
    for y in 0..<h {
      let fy = min(max((Float(y) + 0.5) * Float(mh) / Float(h) - 0.5, 0), Float(mh - 1))
      let y0 = Int(fy), y1 = min(y0 + 1, mh - 1), dy = fy - Float(y0)
      for x in 0..<w {
        let fx = min(max((Float(x) + 0.5) * Float(mw) / Float(w) - 0.5, 0), Float(mw - 1))
        let x0 = Int(fx), x1 = min(x0 + 1, mw - 1), dx = fx - Float(x0)
        let top = at(x0, y0) * (1 - dx) + at(x1, y0) * dx
        let bottom = at(x0, y1) * (1 - dx) + at(x1, y1) * dx
        result[y * w + x] = top * (1 - dy) + bottom * dy
      }
    }
    return result
  }

  /// Decodes at most [maxPixels] on the long side, turned upright.
  static func decode(_ url: URL, maxPixels: Int) -> CGImage? {
    guard let source = CGImageSourceCreateWithURL(
      url as CFURL, [kCGImageSourceShouldCache: false] as CFDictionary
    ) else { return nil }
    return CGImageSourceCreateThumbnailAtIndex(source, 0, [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: maxPixels,
      kCGImageSourceShouldCacheImmediately: true,
    ] as CFDictionary)
  }

  /// An sRGB, premultiplied RGBA canvas with tightly packed rows.
  static func canvas(_ w: Int, _ h: Int) -> CGContext? {
    guard w > 0, h > 0, let srgb = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
    return CGContext(
      data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
      space: srgb, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )
  }

  static func write(_ image: CGImage, to url: URL, type: UTType) throws {
    guard let destination = CGImageDestinationCreateWithURL(
      url as CFURL, type.identifier as CFString, 1, nil
    ) else { throw CocoaError(.fileWriteUnknown) }
    let options = type == .jpeg ? [kCGImageDestinationLossyCompressionQuality: 0.88] : [:]
    CGImageDestinationAddImage(destination, image, options as CFDictionary)
    guard CGImageDestinationFinalize(destination) else {
      try? FileManager.default.removeItem(at: url)
      throw CocoaError(.fileWriteUnknown)
    }
  }
}
