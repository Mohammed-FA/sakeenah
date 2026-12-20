import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'compass_stub.dart' if (dart.library.js_interop) 'compass_web.dart' as browser;
import 'declination.dart';

// Platform throws in a browser, so these guard every use. An iPhone running the web version is neither.
final isAndroid = !kIsWeb && Platform.isAndroid, isIOS = !kIsWeb && Platform.isIOS;

/// Kotlin / Swift bridge. See MainActivity.kt and AppDelegate.swift.
class Native {
  static const _m = MethodChannel('sakeenah/native');
  static const _compass = EventChannel('sakeenah/compass');

  static Future<bool> hasDndAccess() async =>
      isAndroid && (await _m.invokeMethod<bool>('hasDndAccess') ?? false);
  static Future<void> openDndSettings() => _m.invokeMethod('openDndSettings');
  static Future<bool> canScheduleExact() async =>
      !isAndroid || (await _m.invokeMethod<bool>('canScheduleExact') ?? false);
  static Future<void> openExactAlarmSettings() => _m.invokeMethod('openExactAlarmSettings');
  static Future<void> openBatterySettings() => _m.invokeMethod('openBatterySettings');

  /// Replaces the stored silent windows; an empty list turns the feature off.
  static Future<void> setSilentWindows(List<List<int>> windows) async {
    if (isAndroid) await _m.invokeMethod('setSilentWindows', [for (final w in windows) ...w]);
  }

  /// Device heading, or an error event with code NO_SENSOR.
  static Stream<Heading> compass(double lat, double lng) {
    if (kIsWeb) {
      final d = declination(lat, lng);
      return browser.magneticHeading().map((h) => Heading((h.magnetic + d) % 360, h.accuracy, true));
    }
    return _compass.receiveBroadcastStream({'lat': lat, 'lng': lng}).map((e) {
        final m = Map<String, dynamic>.from(e as Map);
        return Heading((m['heading'] as num).toDouble(), m['accuracy'] as int, m['trueNorth'] as bool);
      });
  }

  static bool get compassNeedsTap => browser.needsPermission;
  static Future<bool> allowCompass() => browser.requestPermission();
}

class Heading {
  const Heading(this.degrees, this.accuracy, this.trueNorth);
  final double degrees;

  /// 0 unreliable, 1 low, 2 medium, 3 high.
  final int accuracy;
  final bool trueNorth;
}
