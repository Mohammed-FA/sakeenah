bool get needsPermission => false;
Future<bool> requestPermission() async => true;
Stream<({double magnetic, int accuracy})> magneticHeading() => throw UnsupportedError('web only');
