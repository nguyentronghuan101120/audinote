import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  /// Whisper method channel for native communication
  private var whisperMethodChannel: WhisperMethodChannel?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    // Initialize Whisper method channel
    whisperMethodChannel = WhisperMethodChannel(
      messenger: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }
}
