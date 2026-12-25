import Cocoa
import FlutterMacOS

/// Hosts the single note and keeps the editor visible until a close is confirmed.
class MainFlutterWindow: NSWindow, NSWindowDelegate {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    contentViewController = flutterViewController
    contentMinSize = NSSize(width: 320, height: 220)
    setContentSize(NSSize(width: 440, height: 500))
    center()
    delegate = self

    RegisterGeneratedPlugins(registry: flutterViewController)
    let channel = FlutterMethodChannel(
      name: "fr.skyost.thinkdumb/window",
      binaryMessenger: flutterViewController.engine.binaryMessenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "keepAbove", let pinned = call.arguments as? Bool else {
        result(FlutterMethodNotImplemented)
        return
      }
      self?.level = pinned ? .floating : .normal
      result(nil)
    }

    super.awakeFromNib()
  }

  /// Route the red close button through Flutter's cancellable quit request.
  func windowShouldClose(_ sender: NSWindow) -> Bool {
    NSApp.terminate(self)
    return false
  }
}
