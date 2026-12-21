import Flutter
import UIKit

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

/// Implements the existing Dart channel without adding a plugin or a pubspec dependency.
private final class StudioFileChannel: NSObject, UIDocumentPickerDelegate,
  UIAdaptivePresentationControllerDelegate {
  private let queue = DispatchQueue(label: "com.sairatec.shaadistudio.io", qos: .userInitiated)
  private var channel: FlutterMethodChannel?
  private var pending: FlutterResult?
  private var exportURL: URL?
  private weak var picker: UIDocumentPickerViewController?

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
      guard pending == nil else {
        reply(FlutterError(code: "busy", message: "Another export is open", details: nil))
        return
      }
      pending = reply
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
    default:
      reply(FlutterMethodNotImplemented)
    }
  }

  private func ioError() -> FlutterError {
    FlutterError(code: "storage", message: "File operation failed", details: nil)
  }

  private func perform(_ reply: @escaping FlutterResult, work: @escaping () throws -> Any?) {
    queue.async {
      do {
        let value = try work()
        DispatchQueue.main.async { reply(value) }
      } catch {
        DispatchQueue.main.async { reply(self.ioError()) }
      }
    }
  }

  private func present(_ file: URL, sharing: Bool) {
    exportURL = file
    let window = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .first { $0.activationState == .foregroundActive }?.keyWindow
    guard let host = window?.rootViewController, host.viewIfLoaded?.window != nil,
          host.presentedViewController == nil else {
      finish(FlutterError(code: "unavailable", message: "No active window", details: nil))
      return
    }

    if sharing {
      let sheet = UIActivityViewController(activityItems: [file], applicationActivities: nil)
      if let popover = sheet.popoverPresentationController {
        let bounds = host.view.bounds
        popover.sourceView = host.view
        popover.sourceRect = CGRect(x: bounds.midX, y: bounds.midY, width: 1, height: 1)
        popover.permittedArrowDirections = []
      }
      sheet.completionWithItemsHandler = { [weak self] _, _, _, error in
        DispatchQueue.main.async {
          guard let self = self else { return }
          self.finish(error == nil ? nil : self.ioError())
        }
      }
      host.present(sheet, animated: true)
    } else {
      let dialog = UIDocumentPickerViewController(forExporting: [file], asCopy: true)
      picker = dialog
      dialog.delegate = self
      dialog.presentationController?.delegate = self
      host.present(dialog, animated: true)
    }
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    if controller === picker { finish(!urls.isEmpty) }
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    if controller === picker { finish(false) }
  }

  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    if presentationController.presentedViewController === picker { finish(false) }
  }

  private func finish(_ response: Any?) {
    guard let reply = pending else { return }
    let staged = exportURL
    pending = nil
    picker = nil
    exportURL = nil
    if let staged = staged {
      queue.async { try? FileManager.default.removeItem(at: staged.deletingLastPathComponent()) }
    }
    reply(response)
  }
}
