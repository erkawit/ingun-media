import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  /// Files double-clicked in Finder or dropped on the Dock icon.
  override func application(_ application: NSApplication, open urls: [URL]) {
    Native.shared.open(urls.filter { $0.isFileURL }.map { $0.path })
  }
}
