import Foundation

/// The App Store's latest version of this app. iOS has no in-app update API,
/// so this asks Apple's public lookup service, which needs no account.
struct StoreRelease: Equatable {
  let version: String
  let page: URL
  let minimumOS: String

  /// Reads Apple's lookup reply. Nil when the app isn't in that store.
  init?(lookup data: Data) {
    guard let reply = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
          let first = (reply["results"] as? [[String: Any]])?.first,
          let version = first["version"] as? String,
          let text = first["trackViewUrl"] as? String, let page = URL(string: text),
          page.scheme == "https" else { return nil }
    self.version = version
    self.page = page
    minimumOS = first["minimumOsVersion"] as? String ?? "0"
  }

  /// Whether this release is newer than [current] and installs on [system].
  func updates(_ current: String, on system: String) -> Bool {
    Self.compare(version, current) > 0 && Self.compare(system, minimumOS) >= 0
  }

  /// Compares dotted versions number by number, so 1.10 is after 1.9.
  static func compare(_ a: String, _ b: String) -> Int {
    let x = a.split(separator: ".").map { Int($0) ?? 0 }
    let y = b.split(separator: ".").map { Int($0) ?? 0 }
    for i in 0..<max(x.count, y.count) {
      let p = i < x.count ? x[i] : 0, q = i < y.count ? y[i] : 0
      if p != q { return p < q ? -1 : 1 }
    }
    return 0
  }

  /// Asks the App Store of the phone's region. Calls back on the main queue
  /// with the release when it is newer than this app, or nil.
  static func check(_ done: @escaping (StoreRelease?) -> Void) {
    let bundle = Bundle.main
    guard let id = bundle.bundleIdentifier,
          let current = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
    else {
      done(nil)
      return
    }
    var query = URLComponents(string: "https://itunes.apple.com/lookup")!
    query.queryItems = [URLQueryItem(name: "bundleId", value: id)]
    let region: String?
    if #available(iOS 16, *) {
      region = Locale.current.region?.identifier
    } else {
      region = Locale.current.regionCode
    }
    if let region = region, region.count == 2 {
      query.queryItems?.append(URLQueryItem(name: "country", value: region.lowercased()))
    }
    var request = URLRequest(url: query.url!, cachePolicy: .reloadIgnoringLocalCacheData)
    request.timeoutInterval = 15
    URLSession.shared.dataTask(with: request) { data, _, _ in
      let system = ProcessInfo.processInfo.operatingSystemVersion
      let os = "\(system.majorVersion).\(system.minorVersion).\(system.patchVersion)"
      let release = data.flatMap { StoreRelease(lookup: $0) }
      let newer = release.flatMap { $0.updates(current, on: os) ? $0 : nil }
      DispatchQueue.main.async { done(newer) }
    }.resume()
  }
}
