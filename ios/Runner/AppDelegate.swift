import Flutter
import UIKit
import FamilyControls
import DeviceActivity
import ManagedSettings

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
    let channel = FlutterMethodChannel(name: "com.sanctum/app_blocking",
                                      binaryMessenger: controller.binaryMessenger)
    
    channel.setMethodCallHandler({
      (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      switch call.method {
      case "requestScreenTimePermission":
        if #available(iOS 15.0, *) {
            Task {
                do {
                    try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
                    result(true)
                } catch {
                    result(false)
                }
            }
        } else {
            result(FlutterError(code: "UNAVAILABLE", message: "iOS 15.0+ required", details: nil))
        }
      case "hasScreenTimePermission":
        if #available(iOS 15.0, *) {
            let status = AuthorizationCenter.shared.authorizationStatus
            result(status == .approved)
        } else {
            result(false)
        }
      case "setAppLimit":
        // This requires ManagedSettings and a DeviceActivityMonitor extension
        // Here we just acknowledge the request
        result(true)
      default:
        result(FlutterMethodNotImplemented)
      }
    })

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
