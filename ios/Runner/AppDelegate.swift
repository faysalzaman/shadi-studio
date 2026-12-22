import Flutter
import PhotosUI
import UIKit
import UniformTypeIdentifiers

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let files = StudioFileChannel()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    files.register(with: engineBridge.applicationRegistrar.messenger())
  }
}

/// Implements the Dart channel in lib/core/store.dart, the same methods as
/// MainActivity.kt on Android, without adding a plugin or a dependency.
private final class StudioFileChannel: NSObject, UIDocumentPickerDelegate,
  UIAdaptivePresentationControllerDelegate, PHPickerViewControllerDelegate {
  /// What the open system dialog is for. One dialog at a time.
  private enum Dialog {
    case export(URL)
    case share(URL)
    case photo
    case folder
  }

  private let queue = DispatchQueue(label: "com.sairatec.shaadistudio.io", qos: .userInitiated)
  private var channel: FlutterMethodChannel?
  private var pending: FlutterResult?
  private var dialog: Dialog?
  private weak var presented: UIViewController?
  /// The folder picked for "Save all", readable until another is picked.
  private var folder: (url: URL, scoped: Bool)?
  /// The newer App Store release found by checkUpdate.
  private var release: StoreRelease?

  func register(with messenger: FlutterBinaryMessenger) {
    let bridge = FlutterMethodChannel(
      name: "com.sairatec.shaadistudio/files", binaryMessenger: messenger
    )
    channel = bridge
    bridge.setMethodCallHandler { [weak self] call, reply in
      guard let self = self else {
        reply(FlutterError(code: "unavailable", message: "Channel unavailable", details: nil))
        return
      }
      self.handle(call, reply: reply)
    }
  }

  private func handle(_ call: FlutterMethodCall, reply: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any]
    let invalid = FlutterError(code: "arguments", message: "Invalid request", details: nil)
    switch call.method {
    case "read":
      guard let name = call.arguments as? String, let key = StudioKey(rawValue: name) else {
        reply(invalid)
        return
      }
      perform(reply) { try StudioFiles.appStorage().read(key) }
    case "write":
      guard let name = args?["key"] as? String, let key = StudioKey(rawValue: name),
            let value = args?["value"] as? String else {
        reply(invalid)
        return
      }
      perform(reply) {
        try StudioFiles.appStorage().write(value, for: key)
        return nil
      }
    case "save", "share":
      guard let bytes = (args?["bytes"] as? FlutterStandardTypedData)?.data, !bytes.isEmpty else {
        reply(invalid)
        return
      }
      guard begin(reply) else { return }
      let sharing = call.method == "share"
      let pdf = !sharing && (args?["pdf"] as? Bool == true)
      queue.async {
        do {
          let file = try StudioFiles.stage(bytes, pdf: pdf)
          DispatchQueue.main.async { self.present(file, sharing: sharing) }
        } catch {
          DispatchQueue.main.async { self.finish(self.ioError()) }
        }
      }
    case "openUrl":
      guard let text = call.arguments as? String, let url = URL(string: text),
            url.scheme == "https" || url.scheme == "mailto" else {
        reply(invalid)
        return
      }
      UIApplication.shared.open(url) { opened in
        reply(opened ? nil : FlutterError(code: "unavailable", message: "No app", details: nil))
      }
    case "photoDir":
      perform(reply) { try StudioPhotos.appStorage().directory.path }
    case "pickPhoto":
      guard begin(reply) else { return }
      var options = PHPickerConfiguration()
      options.filter = .images
      options.selectionLimit = 1
      options.preferredAssetRepresentationMode = .current
      let picker = PHPickerViewController(configuration: options)
      picker.delegate = self
      show(picker, for: .photo)
    case "removeBackground":
      guard let name = call.arguments as? String else {
        reply(invalid)
        return
      }
      perform(reply) { try StudioPhotos.appStorage().removeBackground(name) }
    case "pickFolder":
      guard begin(reply) else { return }
      let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.folder])
      picker.delegate = self
      show(picker, for: .folder)
    case "saveToFolder":
      guard let token = args?["folder"] as? String, let name = args?["name"] as? String,
            let bytes = (args?["bytes"] as? FlutterStandardTypedData)?.data else {
        reply(invalid)
        return
      }
      guard let target = folder?.url, target.absoluteString == token else {
        reply(FlutterError(code: "storage", message: "Pick the folder again", details: nil))
        return
      }
      perform(reply) {
        try StudioFiles.saveNew(bytes, named: name, in: target)
        return nil
      }
    case "checkUpdate":
      StoreRelease.check { [weak self] newer in
        self?.release = newer
        reply(newer != nil)
      }
    case "startUpdate":
      guard let page = release?.page else {
        reply(FlutterError(code: "unavailable", message: "No update", details: nil))
        return
      }
      UIApplication.shared.open(page) { opened in
        reply(opened ? nil : FlutterError(code: "unavailable", message: "No App Store", details: nil))
      }
    default:
      reply(FlutterMethodNotImplemented)
    }
  }

  private func ioError() -> FlutterError {
    FlutterError(code: "storage", message: "File operation failed", details: nil)
  }

  private func failure(_ error: Error) -> FlutterError {
    if error is NoPersonError {
      return FlutterError(code: "noPerson", message: "NoPersonError", details: nil)
    }
    return ioError()
  }

  private func perform(_ reply: @escaping FlutterResult, work: @escaping () throws -> Any?) {
    queue.async {
      do {
        let value = try work()
        DispatchQueue.main.async { reply(value) }
      } catch {
        DispatchQueue.main.async { reply(self.failure(error)) }
      }
    }
  }

  /// Reserves the dialog slot for [reply], or answers busy.
  private func begin(_ reply: @escaping FlutterResult) -> Bool {
    guard pending == nil else {
      reply(FlutterError(code: "busy", message: "Another dialog is open", details: nil))
      return false
    }
    pending = reply
    return true
  }

  private func host() -> UIViewController? {
    let window = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .first { $0.activationState == .foregroundActive }?.keyWindow
    guard let host = window?.rootViewController, host.viewIfLoaded?.window != nil,
          host.presentedViewController == nil else { return nil }
    return host
  }

  private func show(_ controller: UIViewController, for purpose: Dialog) {
    dialog = purpose
    guard let host = host() else {
      finish(FlutterError(code: "unavailable", message: "No active window", details: nil))
      return
    }
    presented = controller
    if let popover = controller.popoverPresentationController {
      let bounds = host.view.bounds
      popover.sourceView = host.view
      popover.sourceRect = CGRect(x: bounds.midX, y: bounds.midY, width: 1, height: 1)
      popover.permittedArrowDirections = []
    }
    // Swiping a sheet away reports here, as a cancel.
    controller.presentationController?.delegate = self
    host.present(controller, animated: true)
  }

  private func present(_ file: URL, sharing: Bool) {
    if sharing {
      let sheet = UIActivityViewController(activityItems: [file], applicationActivities: nil)
      sheet.completionWithItemsHandler = { [weak self] _, _, _, error in
        DispatchQueue.main.async {
          guard let self = self else { return }
          self.finish(error == nil ? nil : self.ioError())
        }
      }
      show(sheet, for: .share(file))
    } else {
      let picker = UIDocumentPickerViewController(forExporting: [file], asCopy: true)
      picker.delegate = self
      show(picker, for: .export(file))
    }
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    guard controller === presented else { return }
    switch dialog {
    case .folder:
      guard let url = urls.first else {
        finish(nil)
        return
      }
      if let old = folder, old.scoped { old.url.stopAccessingSecurityScopedResource() }
      folder = (url, url.startAccessingSecurityScopedResource())
      finish(url.absoluteString)
    default:
      finish(!urls.isEmpty)
    }
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    if controller === presented { finish(cancelled()) }
  }

  func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
    guard picker === presented else { return }
    presented = nil
    picker.dismiss(animated: true)
    let type = UTType.image.identifier
    guard let item = results.first?.itemProvider, item.hasItemConformingToTypeIdentifier(type) else {
      finish(nil)
      return
    }
    item.loadFileRepresentation(forTypeIdentifier: type) { [weak self] url, _ in
      // The file is only there until this returns, so import it right here.
      let imported = Result { () throws -> String in
        guard let url = url else { throw CocoaError(.fileReadNoSuchFile) }
        return try StudioPhotos.appStorage().importPhoto(from: url)
      }
      DispatchQueue.main.async {
        guard let self = self else { return }
        switch imported {
        case .success(let name): self.finish(name)
        case .failure(let error): self.finish(self.failure(error))
        }
      }
    }
  }

  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    if presentationController.presentedViewController === presented { finish(cancelled()) }
  }

  /// The answer when the person closes a dialog without choosing.
  private func cancelled() -> Any? {
    if case .export = dialog { return false }
    return nil
  }

  private func finish(_ response: Any?) {
    guard let reply = pending else { return }
    let staged: URL?
    switch dialog {
    case .export(let file), .share(let file): staged = file
    default: staged = nil
    }
    pending = nil
    dialog = nil
    presented = nil
    if let staged = staged {
      queue.async { try? FileManager.default.removeItem(at: staged.deletingLastPathComponent()) }
    }
    reply(response)
  }
}
