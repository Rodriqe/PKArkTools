import Flutter
import UIKit
import HealthKit
import UniformTypeIdentifiers

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ArcaFolderPlugin") {
      ArcaFolderPlugin.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "StepsPlugin") {
      StepsPlugin.register(with: registrar)
    }
  }
}

/// Pasos para el Paseo (Pokéwalker de HGSS): SOLO LEE `stepCount` de Salud (HealthKit). Nunca escribe en
/// Salud ni envía nada: Dart solo recibe un número.
///
/// Canal `dev.pkarktools/steps`:
///  - `access`  → "unsupported" (sin Salud) | "granted" (ya se pidió) | "notAsked"
///  - `request` → pide el permiso de lectura (solo al empezar el primer paseo) y devuelve el estado
///  - `read`    → pasos totales desde `since` (milisegundos UTC) o null si no se pudo leer
///
/// HealthKit no dice si el usuario negó una lectura (por privacidad): una lectura denegada devuelve 0.
class StepsPlugin: NSObject, FlutterPlugin {
  private let store = HKHealthStore()
  private let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "dev.pkarktools/steps", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(StepsPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    guard HKHealthStore.isHealthDataAvailable(), let type = stepType else {
      result(call.method == "read" ? nil : "unsupported")
      return
    }
    switch call.method {
    case "access":
      store.getRequestStatusForAuthorization(toShare: [], read: [type]) { status, _ in
        DispatchQueue.main.async { result(status == .unnecessary ? "granted" : "notAsked") }
      }
    case "request":
      store.requestAuthorization(toShare: [], read: [type]) { ok, _ in
        DispatchQueue.main.async { result(ok ? "granted" : "denied") }
      }
    case "read":
      let ms = (args["since"] as? NSNumber)?.doubleValue ?? 0
      let predicate = HKQuery.predicateForSamples(withStart: Date(timeIntervalSince1970: ms / 1000), end: Date(), options: [])
      let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, stats, error in
        DispatchQueue.main.async {
          if error != nil { result(nil); return }
          let n = stats?.sumQuantity()?.doubleValue(for: HKUnit.count()) ?? 0
          result(Int(n))
        }
      }
      store.execute(query)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}

/// Carpeta del Arca en iOS: selector de carpetas de Archivos (iCloud Drive,
/// En mi iPhone, proveedores como Google Drive o Dropbox) y bookmarks para
/// conservar el permiso entre arranques.
class ArcaFolderPlugin: NSObject, FlutterPlugin, UIDocumentPickerDelegate {
  private var pending: FlutterResult?
  private var accessed: [URL] = []

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "dev.pkarktools/folder", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(ArcaFolderPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "pick": pick(result)
    case "resolve": resolve(args["bookmark"] as? String ?? "", result)
    case "download": download(args, result)
    case "list": list(args, result)
    case "read": read(args, result)
    default: result(FlutterMethodNotImplemented)
    }
  }

  private func topController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let window = scenes.flatMap { $0.windows }.first { $0.isKeyWindow } ?? scenes.first?.windows.first
    var vc = window?.rootViewController
    while let presented = vc?.presentedViewController { vc = presented }
    return vc
  }

  private func pick(_ result: @escaping FlutterResult) {
    guard pending == nil else {
      result(FlutterError(code: "busy", message: "Ya hay un selector abierto", details: nil))
      return
    }
    guard let presenter = topController() else {
      result(FlutterError(code: "ui", message: "No hay ventana para mostrar el selector", details: nil))
      return
    }
    pending = result
    let picker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.folder])
    picker.delegate = self
    picker.allowsMultipleSelection = false
    presenter.present(picker, animated: true)
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    guard let result = pending else { return }
    pending = nil
    guard let url = urls.first else {
      result(nil)
      return
    }
    let ok = url.startAccessingSecurityScopedResource()
    if ok { accessed.append(url) }
    NSLog("PKARK-SCAN picked url=%@ scopedAccessStarted=%@", url.absoluteString, ok ? "yes" : "no")
    do {
      let data = try url.bookmarkData(options: .minimalBookmark, includingResourceValuesForKeys: nil, relativeTo: nil)
      result(["path": url.path, "bookmark": data.base64EncodedString(), "scoped": ok])
    } catch {
      result(FlutterError(code: "bookmark", message: error.localizedDescription, details: nil))
    }
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    pending?(nil)
    pending = nil
  }

  private func resolve(_ b64: String, _ result: @escaping FlutterResult) {
    guard let data = Data(base64Encoded: b64) else {
      result(FlutterError(code: "access", message: "Bookmark no válido", details: nil))
      return
    }
    do {
      var stale = false
      let url = try URL(resolvingBookmarkData: data, options: [], relativeTo: nil, bookmarkDataIsStale: &stale)
      guard url.startAccessingSecurityScopedResource() else {
        result(FlutterError(code: "access", message: "iOS no devolvió el permiso sobre la carpeta", details: nil))
        return
      }
      accessed.append(url)
      var out: [String: Any] = ["path": url.path, "stale": stale]
      if stale, let fresh = try? url.bookmarkData(options: .minimalBookmark, includingResourceValuesForKeys: nil, relativeTo: nil) {
        out["bookmark"] = fresh.base64EncodedString()
      }
      result(out)
    } catch {
      result(FlutterError(code: "access", message: error.localizedDescription, details: nil))
    }
  }

  /// Pide a iCloud que descargue los archivos aún no presentes (`.nombre.icloud`).
  private func download(_ args: [String: Any], _ result: @escaping FlutterResult) {
    let root = URL(fileURLWithPath: args["root"] as? String ?? "", isDirectory: true)
    for rel in args["paths"] as? [String] ?? [] {
      let placeholder = root.appendingPathComponent(rel)
      var name = placeholder.lastPathComponent
      if name.hasPrefix(".") { name.removeFirst() }
      if name.hasSuffix(".icloud") { name.removeLast(7) }
      let target = placeholder.deletingLastPathComponent().appendingPathComponent(name)
      try? FileManager.default.startDownloadingUbiquitousItem(at: target)
    }
    result(nil)
  }

  /// URLs de hijos devueltas por los listados (ruta de Dart → URL del sistema).
  /// Los hijos se leen siempre con la URL que dio el padre, nunca recomponiendo
  /// cadenas (Unicode NFD/NFC distintos en LiveFiles/SMB).
  private var childURLs: [String: URL] = [:]
  private let childLock = NSLock()

  private func canon(_ s: String) -> String { s.decomposedStringWithCanonicalMapping }

  /// URL del permiso ya concedido que contiene [path] (la propia URL del selector
  /// o del bookmark); si no hay, la ruta tal cual.
  private func scopedURL(for path: String) -> URL {
    let target = canon(URL(fileURLWithPath: path).standardizedFileURL.path)
    for base in accessed {
      let b = canon(base.standardizedFileURL.path)
      if target == b { return base }
      if target.hasPrefix(b + "/") {
        return base.appendingPathComponent(String(target.dropFirst(b.count + 1)))
      }
    }
    return URL(fileURLWithPath: path)
  }

  private func errText(_ e: Error) -> String {
    let n = e as NSError
    var s = "\(n.domain) \(n.code) \(n.localizedDescription)"
    if let u = n.userInfo[NSUnderlyingErrorKey] as? NSError { s += " (underlying \(u.domain) \(u.code))" }
    return s
  }

  /// Lista [dir] probando, en orden y con y sin coordinación, tres métodos; usa el
  /// primero que devuelve entradas y deja en [log] cuántas dio cada uno y sus errores.
  private func listDirectory(_ dir: URL, _ label: String, _ log: inout [String]) -> [URL]? {
    let fm = FileManager.default
    typealias Attempt = (String, (URL) throws -> [URL])
    let attempts: [Attempt] = [
      ("contentsOfDirectory(at:)", { try fm.contentsOfDirectory(at: $0, includingPropertiesForKeys: nil, options: []) }),
      ("contentsOfDirectory(atPath:)", { u in
        try fm.contentsOfDirectory(atPath: u.path).map { u.appendingPathComponent($0) }
      }),
      ("enumerator(at:)", { u in
        var out: [URL] = []
        var enumErr: Error?
        if let en = fm.enumerator(at: u, includingPropertiesForKeys: nil, options: [.skipsSubdirectoryDescendants],
                                  errorHandler: { _, e in enumErr = e; return true }) {
          for case let c as URL in en { out.append(c) }
        }
        if let e = enumErr, out.isEmpty { throw e }
        return out
      }),
    ]
    var lastError = false
    var attemptLog: [String] = []
    for coordinated in [true, false] {
      for (name, fn) in attempts {
        var result: [URL]?
        var failure: Error?
        if coordinated {
          var coordError: NSError?
          NSFileCoordinator(filePresenter: nil).coordinate(readingItemAt: dir, options: [], error: &coordError) { readURL in
            do { result = try fn(readURL) } catch { failure = error }
          }
          if let ce = coordError { failure = failure ?? ce }
        } else {
          do { result = try fn(dir) } catch { failure = error }
        }
        let tag = "\(label) \(coordinated ? "coord" : "plain") \(name)"
        if let f = failure {
          lastError = true
          attemptLog.append("native list \(tag) ERROR \(errText(f))")
        } else {
          attemptLog.append("native list \(tag) count=\(result?.count ?? 0)")
          if let r = result, !r.isEmpty { return r }
        }
      }
    }
    // Sin entradas: se deja el detalle de cada método.
    for m in attemptLog {
      log.append(m)
      NSLog("PKARK-SCAN %@", m)
    }
    return lastError ? nil : []
  }

  /// Lista el árbol bajo `root` (la URL del permiso concedido) sin tocar nombres:
  /// cada hijo se recorre con la URL que devolvió su padre. Una carpeta ilegible
  /// se anota y el recorrido sigue. Devuelve entradas `{path, dir, size, modified}`.
  private func list(_ args: [String: Any], _ result: @escaping FlutterResult) {
    let rootPath = args["root"] as? String ?? ""
    let maxDepth = args["maxDepth"] as? Int ?? 14
    let maxEntries = args["maxEntries"] as? Int ?? 50000
    DispatchQueue.global(qos: .userInitiated).async {
      var log: [String] = []
      var entries: [[String: Any]] = []
      var unreadable = 0
      let root = self.scopedURL(for: rootPath)
      let scoped = self.accessed.contains { self.canon($0.standardizedFileURL.path) == self.canon(root.standardizedFileURL.path) }
      var isDirFlag: ObjCBool = false
      let exists = FileManager.default.fileExists(atPath: root.path, isDirectory: &isDirFlag)
      let reachable = (try? root.checkResourceIsReachable()) ?? false
      let head = "native list root url=\(root.absoluteString) scopedAccessHeld=\(scoped) exists=\(exists) isDir=\(isDirFlag.boolValue) reachable=\(reachable)"
      log.append(head)
      NSLog("PKARK-SCAN %@", head)
      let keys: Set<URLResourceKey> = [.isDirectoryKey, .fileSizeKey, .contentModificationDateKey]
      var queue: [(URL, String, Int)] = [(root, "", 0)]
      while let (dir, rel, depth) = queue.popLast() {
        if entries.count >= maxEntries { log.append("native list stopped: \(maxEntries) entries"); break }
        let label = "dir=\(rel.isEmpty ? "." : rel)"
        guard let children = self.listDirectory(dir, label, &log) else {
          unreadable += 1
          continue
        }
        let summary = "native list \(label) entries=\(children.count)"
        log.append(summary)
        NSLog("PKARK-SCAN %@", summary)
        for child in children {
          let name = child.lastPathComponent
          let childRel = rel.isEmpty ? name : rel + "/" + name
          var isDir = false
          var size = 0
          var modified = 0
          if let v = try? child.resourceValues(forKeys: keys), v.isDirectory != nil {
            isDir = v.isDirectory ?? false
            size = v.fileSize ?? 0
            modified = Int((v.contentModificationDate?.timeIntervalSince1970 ?? 0) * 1000)
          } else if let attrs = try? FileManager.default.attributesOfItem(atPath: child.path) {
            isDir = (attrs[.type] as? FileAttributeType) == .typeDirectory
            size = (attrs[.size] as? NSNumber)?.intValue ?? 0
            modified = Int(((attrs[.modificationDate] as? Date)?.timeIntervalSince1970 ?? 0) * 1000)
          } else {
            var d: ObjCBool = false
            _ = FileManager.default.fileExists(atPath: child.path, isDirectory: &d)
            isDir = d.boolValue
          }
          if isDir && depth < maxDepth { queue.append((child, childRel, depth + 1)) }
          self.childLock.lock()
          self.childURLs[rootPath + "/" + childRel] = child
          self.childLock.unlock()
          entries.append(["path": childRel, "dir": isDir, "size": size, "modified": modified])
        }
      }
      DispatchQueue.main.async {
        result(["entries": entries, "log": log, "unreadable": unreadable, "scoped": scoped])
      }
    }
  }

  /// Lee un archivo con la URL que dio su carpeta, en lectura coordinada y, si
  /// falla o viene vacía, sin coordinar.
  private func read(_ args: [String: Any], _ result: @escaping FlutterResult) {
    let path = args["path"] as? String ?? ""
    DispatchQueue.global(qos: .userInitiated).async {
      self.childLock.lock()
      let known = self.childURLs[path]
      self.childLock.unlock()
      let url = known ?? self.scopedURL(for: path)
      var errors: [String] = []
      var data: Data?
      var coordError: NSError?
      NSFileCoordinator(filePresenter: nil).coordinate(readingItemAt: url, options: [], error: &coordError) { readURL in
        do { data = try Data(contentsOf: readURL) } catch { errors.append("coord \(self.errText(error))") }
      }
      if let ce = coordError { errors.append("coordinator \(self.errText(ce))") }
      if data == nil {
        do { data = try Data(contentsOf: url) } catch { errors.append("plain \(self.errText(error))") }
      }
      if data == nil, let d = FileManager.default.contents(atPath: url.path) { data = d }
      DispatchQueue.main.async {
        if let d = data {
          result(FlutterStandardTypedData(bytes: d))
        } else {
          let m = errors.joined(separator: "; ")
          NSLog("PKARK-SCAN read ERROR %@ %@", path, m)
          result(FlutterError(code: "read", message: m.isEmpty ? "No se pudo leer" : m, details: nil))
        }
      }
    }
  }
}
