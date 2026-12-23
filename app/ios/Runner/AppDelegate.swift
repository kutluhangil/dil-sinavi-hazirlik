import Flutter
import UIKit
import WidgetKit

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
    let channel = FlutterMethodChannel(
      name: "app.dilsinavihazirlik/widget",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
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
      if #available(iOS 14.0, *) {
        WidgetCenter.shared.reloadAllTimelines()
      }
      result(nil)
    }
  }
}
