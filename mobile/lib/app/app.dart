import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../core/notify/alerts.dart';
import '../core/safe_area_stub.dart' if (dart.library.js_interop) '../core/safe_area_web.dart';
import '../core/settings.dart';
import '../core/sync/push_service.dart';
import '../core/sync/sync_service.dart';
import '../features/settings/location_page.dart';
import 'router.dart';
import 'theme.dart';

class SakeenahApp extends ConsumerStatefulWidget {
  const SakeenahApp({super.key});
  @override
  ConsumerState<SakeenahApp> createState() => _SakeenahAppState();
}

class _SakeenahAppState extends ConsumerState<SakeenahApp> {
  late final AppLifecycleListener _life;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // The design uses one digit style everywhere; intl would otherwise mix two in Arabic.
    DateFormat.useNativeDigitsByDefaultFor('ar', false);
    _life = AppLifecycleListener(onResume: _resumed);
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    final alerts = ref.read(alertsProvider);
    alerts.taps.stream.listen((r) {
      final router = ref.read(routerProvider);
      // Replacing the splash also cancels its own jump to the home page.
      router.state.uri.path == '/splash' ? router.go(safeRoute(r)) : router.push(safeRoute(r));
    });
    try {
      final launch = await alerts.init();
      ref.invalidate(notificationsAllowedProvider);
      if (launch != null) alerts.taps.add(launch);
    } catch (e) {
      debugPrint('notifications unavailable: $e');
    }
    unawaited(alerts.reschedule());
    if (mounted) unawaited(followLocation(ref));
    await ref.read(syncProvider.notifier).sync();
    if (mounted) await initPush(ref);
  }

  /// Time zone, permissions and the rolling window may all have changed in the background.
  Future<void> _resumed() async {
    await refreshTimeZone();
    if (!mounted) return;
    ref.invalidate(notificationsAllowedProvider);
    unawaited(ref.read(alertsProvider).reschedule());
    unawaited(followLocation(ref)); // a new place changes the settings, which reschedules again
    unawaited(ref.read(syncProvider.notifier).sync());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // One place reacts to every settings change; reading position does not affect alerts.
    ref.listen(settingsProvider, (a, b) {
      Map<String, dynamic> relevant(Settings? s) =>
          {...?s?.raw}..removeWhere((k, _) => const {'lastSurah', 'lastAyah', 'quranSize', 'reciter', 'theme', 'mushafNight'}.contains(k));
      if ('${relevant(a)}' == '${relevant(b)}') return;
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 600), () => ref.read(alertsProvider).reschedule());
    });
    // Only these two: a new reading position on every page turn must not rebuild the whole app.
    final (lang, mode) = ref.watch(settingsProvider.select((s) => (s.lang, s.themeMode)));
    return MaterialApp.router(
      title: lang == 'ar' ? 'سكينة' : 'Sakeenah',
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        if (_webBottom == 0) return child!;
        final mq = MediaQuery.of(context);
        return MediaQuery(
            data: mq.copyWith(
                padding: mq.padding.copyWith(bottom: mq.padding.bottom + _webBottom),
                viewPadding: mq.viewPadding.copyWith(bottom: mq.viewPadding.bottom + _webBottom)),
            child: child!);
      },
      routerConfig: ref.watch(routerProvider),
      theme: _light,
      darkTheme: _dark,
      themeMode: mode,
      locale: Locale(lang),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}

// Built once: a new ThemeData on each build would make every widget that reads the theme rebuild.
final _light = buildTheme(Brightness.light), _dark = buildTheme(Brightness.dark);

// shortcut: read once at start, so a rotation keeps the first value; re-read on resize if landscape matters.
final _webBottom = webBottomInset();
