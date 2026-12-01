import Flutter
import UIKit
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

  /// URL del permiso ya concedido que contiene [path]; si no hay, la ruta tal cual.
  private func scopedURL(for path: String) -> URL {
    let target = URL(fileURLWithPath: path).standardizedFileURL.path
    for base in accessed {
      let b = base.standardizedFileURL.path
      if target == b { return base }
      if target.hasPrefix(b + "/") {
        return base.appendingPathComponent(String(target.dropFirst(b.count + 1)))
      }
    }
    return URL(fileURLWithPath: path)
  }

  /// Lista el árbol bajo `root` con lecturas coordinadas (NSFileCoordinator),
  /// que es lo que obliga a un File Provider (iCloud Drive, Dropbox, Drive…) a
  /// materializar el contenido de cada carpeta. Una carpeta ilegible se anota y
  /// el recorrido sigue. Devuelve entradas `{path, dir, size, modified}`.
  private func list(_ args: [String: Any], _ result: @escaping FlutterResult) {
    let rootPath = args["root"] as? String ?? ""
    let maxDepth = args["maxDepth"] as? Int ?? 14
    let maxEntries = args["maxEntries"] as? Int ?? 50000
    DispatchQueue.global(qos: .userInitiated).async {
      var log: [String] = []
      var entries: [[String: Any]] = []
      var unreadable = 0
      let root = self.scopedURL(for: rootPath)
      let scoped = self.accessed.contains { $0.standardizedFileURL.path == root.standardizedFileURL.path }
      log.append("native list root=\(root.path) scopedAccessHeld=\(scoped)")
      let keys: [URLResourceKey] = [.isDirectoryKey, .fileSizeKey, .contentModificationDateKey]
      var queue: [(URL, String, Int)] = [(root, "", 0)]
      let coordinator = NSFileCoordinator(filePresenter: nil)
      while let (dir, rel, depth) = queue.popLast() {
        if entries.count >= maxEntries { log.append("native list stopped: \(maxEntries) entries"); break }
        var coordError: NSError?
        var children: [URL]?
        var readError: Error?
        coordinator.coordinate(readingItemAt: dir, options: [], error: &coordError) { readURL in
          do {
            children = try FileManager.default.contentsOfDirectory(at: readURL, includingPropertiesForKeys: keys, options: [])
          } catch {
            readError = error
          }
        }
        if let e = coordError ?? (readError as NSError?) {
          unreadable += 1
          let msg = "native list ERROR dir=\(rel.isEmpty ? "." : rel) \(e.domain) \(e.code) \(e.localizedDescription)"
          log.append(msg)
          NSLog("PKARK-SCAN %@", msg)
          continue
        }
        let list = children ?? []
        let msg = "native list dir=\(rel.isEmpty ? "." : rel) entries=\(list.count)"
        log.append(msg)
        NSLog("PKARK-SCAN %@", msg)
        for child in list {
          let name = child.lastPathComponent
          let childRel = rel.isEmpty ? name : rel + "/" + name
          let v = try? child.resourceValues(forKeys: Set(keys))
          let isDir = v?.isDirectory ?? false
          if isDir {
            if depth < maxDepth { queue.append((child, childRel, depth + 1)) }
          }
          entries.append([
            "path": childRel,
            "dir": isDir,
            "size": v?.fileSize ?? 0,
            "modified": Int((v?.contentModificationDate?.timeIntervalSince1970 ?? 0) * 1000),
          ])
        }
      }
      DispatchQueue.main.async {
        result(["entries": entries, "log": log, "unreadable": unreadable, "scoped": scoped])
      }
    }
  }

  /// Lee un archivo con lectura coordinada (descarga bajo demanda en un File Provider).
  private func read(_ args: [String: Any], _ result: @escaping FlutterResult) {
    let path = args["path"] as? String ?? ""
    DispatchQueue.global(qos: .userInitiated).async {
      let url = self.scopedURL(for: path)
      var coordError: NSError?
      var data: Data?
      var readError: Error?
      NSFileCoordinator(filePresenter: nil).coordinate(readingItemAt: url, options: [], error: &coordError) { readURL in
        do { data = try Data(contentsOf: readURL) } catch { readError = error }
      }
      DispatchQueue.main.async {
        if let d = data {
          result(FlutterStandardTypedData(bytes: d))
        } else {
          let e = (coordError ?? readError as NSError?)
          NSLog("PKARK-SCAN read ERROR %@ %@", path, e?.localizedDescription ?? "?")
          result(FlutterError(code: "read", message: e?.localizedDescription ?? "No se pudo leer", details: nil))
        }
      }
    }
  }
}
