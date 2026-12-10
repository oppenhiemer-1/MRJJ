import CoreLocation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  /// Significant-location-change monitoring during a shift: iOS relaunches the app with it if the
  /// system ended the app, and the Dart side resumes tracking at start-up (plan section 9).
  private let significantChanges = CLLocationManager()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "MrjDevice") else { return }
    let channel = FlutterMethodChannel(name: "mrj/device", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "battery":
        // Battery level stored with each track point.
        UIDevice.current.isBatteryMonitoringEnabled = true
        let level = UIDevice.current.batteryLevel
        result(level < 0 ? nil : Int((level * 100).rounded()))
      case "significantChanges":
        if call.arguments as? Bool == true {
          self?.significantChanges.startMonitoringSignificantLocationChanges()
        } else {
          self?.significantChanges.stopMonitoringSignificantLocationChanges()
        }
        result(nil)
      case "requestAlways":
        // geolocator only ever asks for "When In Use" on iOS; this is the follow-up "Always" prompt.
        self?.significantChanges.requestAlwaysAuthorization()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
