import CoreMotion
import Flutter
import UIKit
import WidgetKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let motionStream = SpatialMotionStream()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let messenger = engineBridge.applicationRegistrar.messenger()

    let channel = FlutterMethodChannel(
      name: "app.dilsinavihazirlik/widget",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "update", let args = call.arguments as? [String: Any] else {
        result(FlutterMethodNotImplemented)
        return
      }
      let defaults = UserDefaults(suiteName: "group.app.dilsinavihazirlik") ?? UserDefaults.standard
      defaults.set(args["done"] as? Int ?? 0, forKey: "widget_done")
      defaults.set(args["goal"] as? Int ?? 30, forKey: "widget_goal")
      defaults.set(args["streak"] as? Int ?? 0, forKey: "widget_streak")
      defaults.set(args["word"] as? String ?? "", forKey: "widget_word")
      defaults.set(args["meaning"] as? String ?? "", forKey: "widget_meaning")
      defaults.set(args["exam"] as? String ?? "YDS", forKey: "widget_exam")
      defaults.set(args["lasting"] as? Int ?? 0, forKey: "widget_lasting")
      defaults.set(args["xp"] as? Int ?? 0, forKey: "widget_xp")
      defaults.set(args["iconId"] as? String ?? "v1", forKey: "widget_icon_id")
      if #available(iOS 14.0, *) {
        WidgetCenter.shared.reloadAllTimelines()
      }
      result(nil)
    }

    let iconChannel = FlutterMethodChannel(
      name: "app.dilsinavihazirlik/app_icon",
      binaryMessenger: messenger
    )
    iconChannel.setMethodCallHandler { call, result in
      switch call.method {
      case "getIcon":
        let current = UIApplication.shared.alternateIconName
        if let current, current.hasPrefix("AppIconV") {
          result("v" + current.dropFirst("AppIconV".count))
        } else {
          result("v1")
        }
      case "setIcon":
        guard let args = call.arguments as? [String: Any],
              let id = args["id"] as? String else {
          result(FlutterError(code: "bad_args", message: "Missing icon id", details: nil))
          return
        }
        guard UIApplication.shared.supportsAlternateIcons else {
          result(false)
          return
        }
        let targetName: String? = (id == "v1") ? nil : "AppIcon" + id.uppercased()
        if UIApplication.shared.alternateIconName == targetName {
          result(true)
          return
        }
        DispatchQueue.main.async {
          UIApplication.shared.setAlternateIconName(targetName) { error in
            if let error {
              result(FlutterError(code: "icon_error", message: error.localizedDescription, details: nil))
            } else {
              result(true)
            }
          }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    let motionChannel = FlutterEventChannel(
      name: "app.dilsinavihazirlik/motion",
      binaryMessenger: messenger
    )
    motionChannel.setStreamHandler(motionStream)
  }
}

/// Streams normalized gravity/attitude tilt [x, y] in [-1, 1] at 60Hz via CoreMotion
/// for Apple-style 3D Spatial wallpaper parallax.
final class SpatialMotionStream: NSObject, FlutterStreamHandler {
  private let manager = CMMotionManager()
  private var basePitch: Double?
  private var baseRoll: Double?

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    guard manager.isDeviceMotionAvailable else { return nil }
    basePitch = nil
    baseRoll = nil
    manager.deviceMotionUpdateInterval = 1.0 / 60.0
    manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
      guard let self, let m = motion else { return }
      let roll = m.attitude.roll
      let pitch = m.attitude.pitch
      if self.baseRoll == nil || self.basePitch == nil {
        self.baseRoll = roll
        self.basePitch = pitch
      }
      // Slowly re-center baseline so natural posture changes keep full parallax range.
      self.baseRoll = (self.baseRoll ?? roll) * 0.992 + roll * 0.008
      self.basePitch = (self.basePitch ?? pitch) * 0.992 + pitch * 0.008
      let dx = max(-1.0, min(1.0, (roll - (self.baseRoll ?? roll)) / 0.42))
      let dy = max(-1.0, min(1.0, (pitch - (self.basePitch ?? pitch)) / 0.42))
      events([dx, dy])
    }
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    manager.stopDeviceMotionUpdates()
    basePitch = nil
    baseRoll = nil
    return nil
  }
}
