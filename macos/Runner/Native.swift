import AVFoundation
import Cocoa
import FlutterMacOS
import MediaPlayer
import OpenGL
import UniformTypeIdentifiers

/// The Mac half of lib/native.dart.
final class Native: NSObject {
  static let shared = Native()
  private var channel: FlutterMethodChannel?
  private weak var view: NSView?
  /// Files that came before the app was listening.
  private var early: [String]? = []

  /// Started from the disk image, or from the hidden read-only place where macOS
  /// runs apps that were downloaded and never moved. There it installs itself.
  static let isSetup: Bool = {
    if ProcessInfo.processInfo.environment["INGUN_SETUP"] == "1" { return true }
    let path = Bundle.main.bundlePath
    return path.hasPrefix("/Volumes/IngUn Media") || path.contains("/AppTranslocation/")
  }()

  func attach(_ controller: FlutterViewController) {
    view = controller.view
    let c = FlutterMethodChannel(name: "ingun/native", binaryMessenger: controller.engine.binaryMessenger)
    c.setMethodCallHandler { [weak self] call, result in self?.handle(call, result) }
    channel = c

    let target = DropView(frame: controller.view.bounds)
    target.autoresizingMask = [.width, .height]
    target.send = { [weak c] name, args in c?.invokeMethod(name, arguments: args) }
    target.registerForDraggedTypes([.fileURL])
    controller.view.addSubview(target)

    let center = NotificationCenter.default
    for (name, on) in [(NSWindow.didEnterFullScreenNotification, true), (NSWindow.didExitFullScreenNotification, false)] {
      center.addObserver(forName: name, object: nil, queue: .main) { [weak c] _ in
        c?.invokeMethod("fullscreen", arguments: ["on": on])
      }
    }
  }

  /// The same question media_kit_video puts, which takes the answer for granted.
  private static func canAccelerate() -> Bool {
    let want: [CGLPixelFormatAttribute] = [
      kCGLPFAOpenGLProfile, CGLPixelFormatAttribute(kCGLOGLPVersion_3_2_Core.rawValue), kCGLPFAAccelerated, kCGLPFADoubleBuffer,
      kCGLPFAColorSize, CGLPixelFormatAttribute(rawValue: 64), kCGLPFAColorFloat, kCGLPFABackingStore, kCGLPFAAllowOfflineRenderers,
      kCGLPFASupportsAutomaticGraphicsSwitching, CGLPixelFormatAttribute(rawValue: 0),
    ]
    var format: CGLPixelFormatObj?
    var count: GLint = 0
    CGLChoosePixelFormat(want, &format, &count)
    guard let f = format else { return false }
    CGLDestroyPixelFormat(f)
    return true
  }

  func open(_ paths: [String]) {
    if paths.isEmpty { return }
    if early != nil { early! += paths } else { channel?.invokeMethod("openPaths", arguments: ["paths": paths]) }
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let a = call.arguments as? [String: Any] ?? [:]
    let path = a["path"] as? String ?? ""
    let on = a["on"] as? Bool == true
    let window = view?.window
    switch call.method {
    case "ready":
      result(early ?? [])
      early = nil
    case "isSetup": result(Native.isSetup)
    case "canAccelerate": result(Native.canAccelerate())
    case "titleBar":
      window?.appearance = NSAppearance(named: a["dark"] as? Bool == true ? .darkAqua : .aqua)
      result(nil)
    case "title":
      let text = a["text"] as? String ?? ""
      window?.title = text.isEmpty ? "IngUn Media" : text
      result(nil)
    case "fullscreen":
      if let w = window, w.styleMask.contains(.fullScreen) != on { w.toggleFullScreen(nil) }
      result(nil)
    case "onTop":
      window?.level = on ? .floating : .normal
      result(nil)
    case "dragWindow":
      result(nil)
      if let e = NSApp.currentEvent { window?.performDrag(with: e) }
    case "minimizeWindow":
      window?.miniaturize(nil)
      result(nil)
    case "pickFiles": pickFiles(a["ext"] as? [String] ?? [], many: a["many"] as? Bool == true, result)
    case "pickFolder":
      let p = NSOpenPanel()
      p.canChooseFiles = false
      p.canChooseDirectories = true
      p.canCreateDirectories = true
      if !path.isEmpty { p.directoryURL = URL(fileURLWithPath: path) }
      show(p) { result($0 ? p.url?.path : nil) }
    case "saveAs":
      let p = NSSavePanel()
      p.nameFieldStringValue = a["name"] as? String ?? ""
      show(p) { result($0 ? p.url?.path : nil) }
    case "reveal":
      NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: path)])
      result(nil)
    case "openUrl":
      if let u = URL(string: a["url"] as? String ?? ""), u.scheme == "https" { NSWorkspace.shared.open(u) }
      result(nil)
    case "nowPlaying":
      Playing.shared.show(a) { [weak self] name, at in
        self?.channel?.invokeMethod("button", arguments: ["name": name, "at": at])
      }
      result(nil)
    case "isDefault": result(DefaultApp.isOn(a["kind"] as? String ?? ""))
    case "makeDefault": DefaultApp.set(a["kind"] as? String ?? "") { result($0) }
    default: result(FlutterMethodNotImplemented)
    }
  }

  private func pickFiles(_ ext: [String], many: Bool, _ result: @escaping FlutterResult) {
    let p = NSOpenPanel()
    p.allowsMultipleSelection = many
    // The engine looks inside a file, so for media any name may be chosen.
    if ext.count < 20 { p.allowedContentTypes = ext.compactMap { UTType(filenameExtension: $0) } }
    show(p) { result($0 ? p.urls.map { $0.path } : []) }
  }

  private func show(_ panel: NSSavePanel, _ done: @escaping (Bool) -> Void) {
    if let w = view?.window {
      panel.beginSheetModal(for: w) { done($0 == .OK) }
    } else {
      done(panel.runModal() == .OK)
    }
  }
}

/// Lies over the app and hears only drags; mouse clicks pass on to Flutter.
final class DropView: NSView {
  var send: ((String, [String: Any]) -> Void)?
  // Control-click is a Mac's other way to right-click.
  private var asRight = false

  private func right(_ e: NSEvent, _ type: NSEvent.EventType) -> NSEvent? {
    NSEvent.mouseEvent(
      with: type, location: e.locationInWindow, modifierFlags: e.modifierFlags.subtracting(.control), timestamp: e.timestamp,
      windowNumber: e.windowNumber, context: nil, eventNumber: e.eventNumber, clickCount: e.clickCount, pressure: e.pressure)
  }

  override func mouseDown(with event: NSEvent) {
    asRight = event.modifierFlags.contains(.control)
    if asRight, let e = right(event, .rightMouseDown) { nextResponder?.rightMouseDown(with: e) } else { nextResponder?.mouseDown(with: event) }
  }

  override func mouseUp(with event: NSEvent) {
    if asRight, let e = right(event, .rightMouseUp) { nextResponder?.rightMouseUp(with: e) } else { nextResponder?.mouseUp(with: event) }
    asRight = false
  }

  override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
    send?("dragOver", [:])
    return .copy
  }

  override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation { .copy }

  override func draggingExited(_ sender: NSDraggingInfo?) { send?("dragLeave", [:]) }

  override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
    let urls = sender.draggingPasteboard.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL]
    send?("dragDrop", ["paths": (urls ?? []).map { $0.path }])
    return true
  }
}

/// Control Center, the media keys and headphone buttons.
final class Playing {
  static let shared = Playing()
  private var send: ((String, Double) -> Void)?
  private var artOf = "", art: MPMediaItemArtwork?

  func show(_ a: [String: Any], _ button: @escaping (String, Double) -> Void) {
    let center = MPNowPlayingInfoCenter.default()
    guard let title = a["title"] as? String else {
      center.nowPlayingInfo = nil
      center.playbackState = .stopped
      return
    }
    if send == nil { listen() }
    send = button
    let playing = a["playing"] as? Bool == true, path = a["path"] as? String ?? ""
    var info: [String: Any] = [
      MPMediaItemPropertyTitle: title,
      MPMediaItemPropertyArtist: a["artist"] as? String ?? "",
      MPMediaItemPropertyAlbumTitle: a["album"] as? String ?? "",
      MPMediaItemPropertyPlaybackDuration: a["duration"] as? Double ?? 0,
      MPNowPlayingInfoPropertyElapsedPlaybackTime: a["position"] as? Double ?? 0,
      MPNowPlayingInfoPropertyPlaybackRate: playing ? a["speed"] as? Double ?? 1 : 0,
      MPNowPlayingInfoPropertyMediaType: (a["video"] as? Bool == true ? MPNowPlayingInfoMediaType.video : .audio).rawValue,
    ]
    if path != artOf {
      artOf = path
      art = nil
      if path.hasPrefix("/") { findArt(path) }
    }
    if let art = art { info[MPMediaItemPropertyArtwork] = art }
    center.nowPlayingInfo = info
    center.playbackState = playing ? .playing : .paused
  }

  private func findArt(_ path: String) {
    DispatchQueue.global(qos: .utility).async {
      let items = AVURLAsset(url: URL(fileURLWithPath: path)).commonMetadata
      guard let data = items.first(where: { $0.commonKey == .commonKeyArtwork })?.dataValue, let image = NSImage(data: data) else { return }
      DispatchQueue.main.async { [self] in
        guard artOf == path else { return }
        let found = MPMediaItemArtwork(boundsSize: image.size) { _ in image }
        art = found
        MPNowPlayingInfoCenter.default().nowPlayingInfo?[MPMediaItemPropertyArtwork] = found
      }
    }
  }

  private func listen() {
    let c = MPRemoteCommandCenter.shared()
    for (command, name) in [
      (c.playCommand, "play"), (c.pauseCommand, "pause"), (c.togglePlayPauseCommand, "toggle"),
      (c.nextTrackCommand, "next"), (c.previousTrackCommand, "previous"), (c.stopCommand, "stop"),
    ] {
      command.addTarget { [weak self] _ in
        self?.send?(name, 0)
        return .success
      }
    }
    c.changePlaybackPositionCommand.addTarget { [weak self] e in
      guard let at = (e as? MPChangePlaybackPositionCommandEvent)?.positionTime else { return .commandFailed }
      self?.send?("seek", at)
      return .success
    }
  }
}

/// Opening music and videos with this app. Which files are ours is said in
/// Info.plist alone.
enum DefaultApp {
  private static func types(_ kind: String) -> [UTType] {
    let all = Bundle.main.object(forInfoDictionaryKey: "CFBundleDocumentTypes") as? [[String: Any]] ?? []
    let ext = all.filter { $0["CFBundleTypeName"] as? String == (kind == "music" ? "Music" : "Video") }.flatMap { $0["CFBundleTypeExtensions"] as? [String] ?? [] }
    let base: UTType = kind == "music" ? .audio : .audiovisualContent
    return Array(Set(ext.compactMap { UTType(filenameExtension: $0) }.filter { !$0.isDynamic && $0.conforms(to: base) }))
  }

  /// The kinds nearly everyone has.
  private static func usual(_ kind: String) -> [UTType] {
    (kind == "music" ? ["mp3", "m4a", "wav"] : ["mp4", "mov", "avi"]).compactMap { UTType(filenameExtension: $0) }
  }

  private static func ours(_ type: UTType) -> Bool {
    NSWorkspace.shared.urlForApplication(toOpen: type).flatMap { Bundle(url: $0)?.bundleIdentifier } == Bundle.main.bundleIdentifier
  }

  static func isOn(_ kind: String) -> Bool { usual(kind).allSatisfy(ours) }

  static func set(_ kind: String, _ done: @escaping (Bool) -> Void) {
    let wait = DispatchGroup()
    for t in types(kind) where !ours(t) {
      wait.enter()
      NSWorkspace.shared.setDefaultApplication(at: Bundle.main.bundleURL, toOpen: t) { _ in wait.leave() }
    }
    wait.notify(queue: .main) { done(isOn(kind)) }
  }
}
