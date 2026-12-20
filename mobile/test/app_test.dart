import 'dart:async';
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sakeenah/app/app.dart';
import 'package:sakeenah/app/router.dart';
import 'package:sakeenah/core/db/content_db.dart';
import 'package:sakeenah/core/db/user_db.dart';
import 'package:sakeenah/core/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' as sql;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

const _routes = [
  '/home', '/quran', '/qibla', '/reminders', '/more', //
  '/reader/1', '/reader/604', '/quran-search', '/bookmarks', '/audio', '/reciters', '/downloads', '/qibla-details',
  '/calibration', '/prayers', '/prayers-month', '/prayer-settings', '/prayer-alerts', '/adhan', '/iqama', '/silent',
  '/reminders/new', '/reminders/edit/1', '/inbox', '/adhkar', '/adhkar/morning', '/adhkar/evening',
  '/adhkar/after_prayer', '/adhkar/sleep', '/adhkar/wake', '/duas', '/duas/34', '/tasbeeh', '/hijri', '/names',
  '/favorites',
  '/gallery',
  '/settings',
  '/appearance',
  '/language',
  '/location',
  '/storage',
  '/notifications',
  '/about',
  '/privacy', '/no-such-page',
];

const _located = {
  'onboarded': true,
  'lat': 30.0444,
  'lng': 31.2357,
  'placeAr': 'القاهرة',
  'placeEn': 'Cairo',
  'zone': 'Africa/Cairo', //
  'lastSurah': 2, 'lastAyah': 255,
};

class _Gps extends GeolocatorPlatform {
  _Gps(this.lat, this.lng, [this.permission = LocationPermission.whileInUse]);
  final double lat, lng;
  final LocationPermission permission;
  @override
  Future<LocationPermission> checkPermission() async => permission;
  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) async => Position(
    latitude: lat,
    longitude: lng,
    timestamp: DateTime.now(),
    accuracy: 500,
    altitude: 0,
    altitudeAccuracy: 0, //
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}

late UserDb _db;

Future<ProviderContainer> _open(WidgetTester tester, Map<String, dynamic> settings) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  _db = UserDb(NativeDatabase.memory());
  final container = ProviderContainer(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      contentProvider.overrideWithValue(
        ContentDb(sql.sqlite3.open('assets/data/content.db', mode: sql.OpenMode.readOnly)),
      ),
      userDbProvider.overrideWithValue(_db),
    ],
  );
  container.read(settingsProvider.notifier).set(settings);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const SakeenahApp()));
  await tester.pump(const Duration(milliseconds: 1200));
  await tester.pump(const Duration(milliseconds: 600));
  return container;
}

Future<void> _close(WidgetTester tester, ProviderContainer c) async {
  await tester.pumpWidget(const SizedBox());
  c.dispose();
  unawaited(_db.close()); // its streams belong to the fake-async zone, so awaiting would deadlock
  await tester.pump(const Duration(seconds: 2));
}

final _shots = Platform.environment['SCREENSHOTS'];

/// Saves the current frame as a PNG when the SCREENSHOTS folder is set.
Future<void> _shot(WidgetTester tester, String name) async {
  if (_shots == null) return;
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await tester.pump(const Duration(milliseconds: 100));
  await tester.runAsync(() async {
    final image = await (tester.binding.renderViews.first.debugLayer! as OffsetLayer).toImage(
      Offset.zero & tester.view.physicalSize,
    );
    final png = await image.toByteData(format: ImageByteFormat.png);
    File('$_shots/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  tzdata.initializeTimeZones();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true; // one in-memory database per test
  tz.setLocalLocation(tz.getLocation('Africa/Cairo'));

  setUpAll(() async {
    for (final (family, files) in const [
      ('Tajawal', ['Tajawal-Regular', 'Tajawal-Medium', 'Tajawal-Bold']),
      ('AmiriQuran', ['AmiriQuran']),
    ]) {
      final l = FontLoader(family);
      for (final f in files) {
        l.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$f.ttf').readAsBytesSync())));
      }
      await l.load();
    }
    await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    // No platform is attached: audio, notifications and sensors must degrade without crashing.
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => Directory.systemTemp.path,
    );
    m.setMockStreamHandler(
      const EventChannel('sakeenah/compass'),
      MockStreamHandler.inline(onListen: (_, events) => events.error(code: 'NO_SENSOR')),
    );
  });

  // A small phone with large text is where layouts break first.
  for (final (name, size, scale, s) in [
    ('small dark Arabic', const Size(320, 568), 1.3, {..._located, 'theme': 'dark'}),
    ('phone light Arabic', const Size(390, 844), 1.0, {..._located, 'theme': 'light'}),
    ('phone dark English', const Size(430, 932), 1.0, {..._located, 'theme': 'dark', 'lang': 'en'}),
    ('tablet without location', const Size(1024, 768), 1.0, {'onboarded': true, 'theme': 'light'}),
  ]) {
    testWidgets('every page renders without overflow: $name', (tester) async {
      tester.view
        ..physicalSize = size * 2
        ..devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final c = await _open(tester, s), router = c.read(routerProvider);
      for (final r in _routes) {
        router.go('/language'); // sibling routes share a page, which would keep the previous scroll offset
        await tester.pump();
        router.go(r);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull, reason: r);
        await _shot(tester, '${name.replaceAll(' ', '_')}${r.replaceAll('/', '_')}');
        // Build what is below the fold as well.
        final list = find.byType(Scrollable).hitTestable();
        if (list.evaluate().isNotEmpty) {
          await tester.drag(list.first, const Offset(0, -900), warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull, reason: '$r scrolled');
        }
      }
      await _close(tester, c);
    });
  }

  testWidgets('onboarding is shown first and can be skipped without any permission', (tester) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final c = await _open(tester, {});
    expect(find.text('أهلاً بك في سكينة'), findsOneWidget);
    c.read(routerProvider).go('/splash');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _shot(tester, 'splash');
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump(const Duration(milliseconds: 600));
    for (final (i, label) in ['ابدأ', 'لاحقاً', 'لاحقاً', 'التالي', 'ابدأ استخدام سكينة'].indexed) {
      await _shot(tester, 'onboarding_${i + 1}');
      await tester.ensureVisible(find.text(label).last);
      await tester.tap(find.text(label).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
    }
    expect(c.read(settingsProvider).onboarded, isTrue);
    expect(find.text('حدّد موقعك لحساب مواقيت الصلاة واتجاه القبلة.'), findsOneWidget);
    await _close(tester, c);
  });

  testWidgets('a device location follows the user, a chosen city stays', (tester) async {
    final before = GeolocatorPlatform.instance;
    addTearDown(() => GeolocatorPlatform.instance = before);
    Future<Settings> start(Map<String, dynamic> extra, _Gps gps) async {
      GeolocatorPlatform.instance = gps;
      final c = await _open(tester, {..._located, ...extra});
      final s = c.read(settingsProvider);
      await _close(tester, c);
      return s;
    }

    const device = {'gps': true, 'zone': null};
    final moved = await start(device, _Gps(31.9454, 35.9284));
    expect((moved.lat, moved.placeEn, moved.gps), (31.9454, 'Amman', true));
    expect((await start(device, _Gps(30.05, 31.24))).lat, 30.0444); // same town
    expect((await start(device, _Gps(31.9, 35.9, LocationPermission.denied))).lat, 30.0444);
    expect((await start(const {}, _Gps(31.9, 35.9))).placeEn, 'Cairo');
  });

  testWidgets('a swipe leads to the neighbouring tab', (tester) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final c = await _open(tester, _located), router = c.read(routerProvider);
    Future<String> swipe(double dx) async {
      await tester.flingFrom(const Offset(195, 600), Offset(dx, 0), 1200);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
      return router.state.uri.path;
    }

    // Arabic: home is the rightmost tab and the Quran is on its left.
    expect(await swipe(200), '/quran');
    expect(find.text('المصحف الشريف').hitTestable(), findsOneWidget);
    expect(await swipe(200), '/qibla');
    expect(await swipe(-200), '/quran');
    await tester.tap(find.text('المزيد').last);
    await tester.pump(const Duration(milliseconds: 500));
    expect(router.state.uri.path, '/more');
    expect(await swipe(200), '/more'); // the last tab
    expect(await swipe(-200), '/reminders');
    await _close(tester, c);
  });

  testWidgets('several Quran pages are saved, visited and removed', (tester) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final c = await _open(tester, _located), router = c.read(routerProvider);
    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    for (final n in [50, 300]) {
      router.go('/reader/$n');
      await settle();
      // The bars are hidden while reading; one tap on the page shows them.
      await tester.tapAt(const Offset(195, 420));
      await settle();
      await tester.tap(find.byTooltip('حفظ الصفحة'));
      await settle();
    }
    expect(find.text('صفحة 300 من 604'), findsOneWidget);
    // Saved pages open from the reader's menu.
    await tester.tap(find.byTooltip('الصفحات'));
    await settle();
    await tester.tap(find.text('صفحة 50'));
    await settle();
    expect(find.text('صفحة 50 من 604'), findsOneWidget);
    await tester.tap(find.byTooltip('إلغاء حفظ الصفحة'));
    await settle();
    await tester.tap(find.byTooltip('الصفحات'));
    await settle();
    expect(find.text('صفحة 50'), findsNothing);
    expect(find.text('صفحة 300'), findsOneWidget);
    await tester.tapAt(const Offset(195, 60));
    await settle();

    router.go('/bookmarks');
    await settle();
    await tester.tap(find.byTooltip('حذف').first);
    await settle();
    expect(find.text('صفحة 300'), findsNothing);
    await _close(tester, c);
  });

  testWidgets('tasbeeh counts and keeps the running count', (tester) async {
    final c = await _open(tester, _located);
    c.read(routerProvider).go('/tasbeeh');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('$i').last);
      await tester.pump();
    }
    expect(c.read(prefsProvider).getInt('tasbeeh.count'), 3);
    await _close(tester, c);
  });

  for (final (lang, nextTab) in [('ar', 1.0), ('en', -1.0)]) {
    testWidgets('swipes follow the reading direction ($lang): tabs side to side, back from the edge', (tester) async {
      tester.view
        ..physicalSize = const Size(780, 1688)
        ..devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final c = await _open(tester, {..._located, 'lang': lang}), router = c.read(routerProvider);
      String path() => router.routerDelegate.currentConfiguration.uri.path;
      router.go('/home');
      await tester.pumpAndSettle();

      // In Arabic the next tab lies to the left, so the finger moves right.
      await tester.fling(find.byType(PageView).first, Offset(300 * nextTab, 0), 1000);
      await tester.pumpAndSettle();
      expect(path(), '/quran');

      router.push('/settings');
      await tester.pumpAndSettle();
      // The back swipe starts at the leading edge: the right one in Arabic.
      final edge = nextTab > 0 ? const Offset(2, 400) : const Offset(388, 400);
      await tester.timedDragFrom(edge, Offset(300 * nextTab, 0), const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(path(), '/quran');

      await _close(tester, c);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }

  test('routes from notifications are validated', () {
    expect(safeRoute('/adhkar/morning'), '/adhkar/morning');
    for (final bad in [null, 'https://example.com', '//example.com?x', 'home', '/a b']) {
      expect(safeRoute(bad), '/home');
    }
  });
}
