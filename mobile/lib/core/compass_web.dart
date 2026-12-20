import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/services.dart';
import 'package:web/web.dart' as web;

bool _granted = false;
JSObject? get _event => globalContext['DeviceOrientationEvent'] as JSObject?;

/// Safari gives the compass only after a tap, and asks again in every session.
bool get needsPermission => !_granted && (_event?.has('requestPermission') ?? false);

/// Must be called directly from a tap.
Future<bool> requestPermission() async {
  try {
    final r = await _event!.callMethod<JSPromise<JSString>>('requestPermission'.toJS).toDart;
    return _granted = r.toDart == 'granted';
  } catch (_) {
    return false;
  }
}

/// Degrees from magnetic north, or an error with code NO_SENSOR when nothing arrives.
Stream<({double magnetic, int accuracy})> magneticHeading() {
  late final StreamController<({double magnetic, int accuracy})> out;
  late final Timer timeout;
  final listener = (web.Event e) {
    final o = e as JSObject;
    final ios = (o['webkitCompassHeading'] as JSNumber?)?.toDartDouble, alpha = (o['alpha'] as JSNumber?)?.toDartDouble;
    final absolute = (o['absolute'] as JSBoolean?)?.toDart ?? false;
    if (ios == null && !(absolute && alpha != null)) return;
    timeout.cancel();
    // iOS reports the possible error in degrees, negative while uncalibrated.
    final error = (o['webkitCompassAccuracy'] as JSNumber?)?.toDartDouble;
    out.add((
      magnetic: ((ios ?? 360 - alpha!) + web.window.screen.orientation.angle) % 360,
      accuracy: error == null ? 2 : (error < 0 ? 0 : (error <= 10 ? 3 : (error <= 25 ? 2 : 1)))
    ));
  }.toJS;
  const events = ['deviceorientation', 'deviceorientationabsolute'];
  out = StreamController(onListen: () {
    timeout = Timer(const Duration(seconds: 3), () => out.addError(PlatformException(code: 'NO_SENSOR')));
    for (final e in events) {
      web.window.addEventListener(e, listener);
    }
  }, onCancel: () {
    timeout.cancel();
    for (final e in events) {
      web.window.removeEventListener(e, listener);
    }
  });
  return out.stream;
}
