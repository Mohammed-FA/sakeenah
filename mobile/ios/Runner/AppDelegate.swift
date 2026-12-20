import CoreLocation
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let compass = Compass()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Lets flutter_local_notifications present alerts while the app is open.
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // iOS has no public API for silent mode, so "sakeenah/native" is deliberately Android only.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SakeenahCompass") {
      FlutterEventChannel(name: "sakeenah/compass", binaryMessenger: registrar.messenger())
        .setStreamHandler(compass)
    }
  }
}

/// Streams the heading, relative to true north whenever Core Location can provide it.
final class Compass: NSObject, FlutterStreamHandler, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  private var sink: FlutterEventSink?

  func onListen(withArguments arguments: Any?, eventSink: @escaping FlutterEventSink) -> FlutterError? {
    guard CLLocationManager.headingAvailable() else {
      return FlutterError(code: "NO_SENSOR", message: "This device has no compass sensor", details: nil)
    }
    sink = eventSink
    manager.delegate = self
    manager.headingFilter = 1
    manager.startUpdatingHeading()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    manager.stopUpdatingHeading()
    sink = nil
    return nil
  }

  func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool { true }

  func locationManager(_ manager: CLLocationManager, didUpdateHeading heading: CLHeading) {
    // trueHeading is negative when there is no location to derive declination from.
    let isTrue = heading.trueHeading >= 0
    let error = heading.headingAccuracy
    let accuracy = error < 0 ? 0 : error <= 10 ? 3 : error <= 25 ? 2 : 1
    sink?([
      "heading": isTrue ? heading.trueHeading : heading.magneticHeading,
      "accuracy": accuracy,
      "trueNorth": isTrue,
    ])
  }
}
