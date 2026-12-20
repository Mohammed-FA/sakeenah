// The token API is FCM's default; registration by FID is opt-in and would need a different server flow.
// ignore_for_file: deprecated_member_use
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../notify/alerts.dart';
import '../settings.dart';
import 'sync_service.dart';

/// Public client identifiers (not secrets), supplied with --dart-define-from-file.
const _key = String.fromEnvironment('FIREBASE_API_KEY');
const _app = String.fromEnvironment('FIREBASE_APP_ID');
const _sender = String.fromEnvironment('FIREBASE_SENDER_ID');
const _project = String.fromEnvironment('FIREBASE_PROJECT_ID');

/// The system shows background pushes itself; the next sync stores them in the inbox.
@pragma('vm:entry-point')
Future<void> _background(RemoteMessage _) async {}

/// Optional: without Firebase values this does nothing and the app stays fully functional.
Future<void> initPush(WidgetRef ref) async {
  if (kIsWeb || _key.isEmpty || apiBaseUrl.isEmpty || !ref.read(settingsProvider).pushOn) return;
  try {
    if (Firebase.apps.isNotEmpty) {
      // Switched on again in the same session: only the token is missing.
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await ref.read(syncProvider.notifier).sendPushToken(token);
      return;
    }
    await Firebase.initializeApp(
        options: const FirebaseOptions(apiKey: _key, appId: _app, messagingSenderId: _sender, projectId: _project));
    final fm = FirebaseMessaging.instance;
    final sync = ref.read(syncProvider.notifier), alerts = ref.read(alertsProvider);
    FirebaseMessaging.onBackgroundMessage(_background);
    // Local notifications already cover scheduled reminders; pushes are announcements only.
    FirebaseMessaging.onMessage.listen((m) {
      final n = m.notification;
      if (n != null && ref.read(settingsProvider).pushOn) {
        alerts.showNow(n.title ?? 'سكينة', n.body ?? '', m.data['route'] ?? '/inbox');
      }
      sync.sync(force: true);
    });
    void opened(RemoteMessage m) {
      sync.sync(force: true);
      alerts.taps.add(m.data['route'] ?? '/inbox');
    }

    FirebaseMessaging.onMessageOpenedApp.listen(opened);
    final first = await fm.getInitialMessage();
    if (first != null) opened(first);
    fm.onTokenRefresh.listen(sync.sendPushToken);
    final token = await fm.getToken();
    if (token != null) await sync.sendPushToken(token);
  } catch (e) {
    debugPrint('push unavailable: $e');
  }
}

Future<void> disablePush() async {
  if (!kIsWeb && Firebase.apps.isNotEmpty) await FirebaseMessaging.instance.deleteToken();
}
