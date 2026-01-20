import Flutter
import UIKit
import FamilyControls
import DeviceActivity
import ManagedSettings
import SwiftUI
// import ScreenTimeManager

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
        if #available(iOS 16.0, *) {
            Task {
                do {
                    try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
                    result(true)
                } catch {
                    result(false)
                }
            }
        } else {
            result(FlutterError(code: "UNAVAILABLE", message: "iOS 16.0+ required", details: nil))
        }
      case "hasScreenTimePermission":
        if #available(iOS 15.0, *) {
            let status = AuthorizationCenter.shared.authorizationStatus
            result(status == .approved)
        } else {
            result(false)
        }
      case "selectApps":
        if #available(iOS 15.0, *) {
            let controller = self.window?.rootViewController as! FlutterViewController
            let picker = AppPickerView()
            let hostingController = UIHostingController(rootView: picker)
            controller.present(hostingController, animated: true, completion: nil)
            result(true)
        } else {
            result(false)
        }
      case "setAppLimit":
        if #available(iOS 15.0, *) {
            // Toggles shields on/off based on the current selection in ScreenTimeManager
            let enabled = (call.arguments as? [String: Any])?["enabled"] as? Bool ?? true
            if enabled {
                ScreenTimeManager.shared.applyShields()
            } else {
                ScreenTimeManager.shared.clearShields()
            }
            result(true)
        } else {
            result(false)
        }
      case "blockAllApps":
        if #available(iOS 15.0, *) {
            ScreenTimeManager.shared.applyShields()
            result(true)
        } else {
            result(false)
        }
      case "unblockAll":
        if #available(iOS 15.0, *) {
            ScreenTimeManager.shared.clearShields()
            result(true)
        } else {
            result(false)
        }
      case "isMonitoring":
        if #available(iOS 15.0, *) {
            result(ScreenTimeManager.shared.isShieldingActive())
        } else {
            result(false)
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    })

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
