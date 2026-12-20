import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value, InsertMode;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../db/user_db.dart';
import '../notify/alerts.dart';
import '../notify/planner.dart';
import '../settings.dart';

/// Set with --dart-define=API_BASE_URL=https://… ; empty means fully offline.
const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
const appVersion = '1.0.0';

enum SyncState { idle, running, ok, offline }

final dioProvider = Provider<Dio>((_) => Dio(BaseOptions(
    baseUrl: apiBaseUrl,
    connectTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 15),
    sendTimeout: const Duration(seconds: 8))));
final secureStorageProvider = Provider((_) => const FlutterSecureStorage());

/// Pulls administrator content into SQLite. Nothing in the UI ever waits for it.
class SyncService extends Notifier<SyncState> {
  static const _minGap = Duration(minutes: 15);
  DateTime? _last;

  @override
  SyncState build() => SyncState.idle;

  Future<void> sync({bool force = false}) async {
    if (apiBaseUrl.isEmpty || state == SyncState.running) return;
    if (!force && _last != null && DateTime.now().difference(_last!) < _minGap) return;
    state = SyncState.running;
    try {
      final changed = await _retry(_pull);
      _last = DateTime.now();
      state = SyncState.ok;
      if (changed) await ref.read(alertsProvider).reschedule();
      // The browser version has no push, so it stays anonymous.
      if (!kIsWeb) await _registerDevice();
    } on DioException catch (e) {
      // The server no longer knows this installation (long inactivity or a rebuilt database): register again next time.
      if (e.response?.statusCode == 401) {
        for (final k in const ['installationId', 'installationSecret']) {
          await ref.read(secureStorageProvider).delete(key: k);
        }
      }
      debugPrint('sync failed: $e');
      if (state == SyncState.running) state = SyncState.offline;
    } catch (e) {
      debugPrint('sync failed: $e');
      if (state == SyncState.running) state = SyncState.offline;
    }
  }

  /// Retries connection problems and 5xx with exponential backoff; a 4xx is final.
  Future<T> _retry<T>(Future<T> Function() f) async {
    for (var n = 0;; n++) {
      try {
        return await f();
      } on DioException catch (e) {
        final code = e.response?.statusCode;
        if (n == 2 || (code != null && code < 500)) rethrow;
        await Future.delayed(Duration(milliseconds: 1000 * (1 << n) + Random().nextInt(500)));
      }
    }
  }

  Future<bool> _pull() async {
    final db = ref.read(userDbProvider);
    final since = int.tryParse(await db.kv('syncVersion') ?? '') ?? 0;
    final r = await ref.read(dioProvider).get<Map<String, dynamic>>('/api/v1/content/sync',
        queryParameters: {'since': since, 'lang': ref.read(settingsProvider).lang},
        options: Options(headers: {'If-None-Match': '"$since"'}, validateStatus: (c) => c == 200 || c == 304));
    if (r.statusCode == 200) await applySync(db, r.data!);
    await db.setKv('lastSync', DateTime.now().toIso8601String());
    return r.statusCode == 200;
  }

  // Device registration serves push delivery and anonymous statistics only.

  Future<Options?> _auth() async {
    final store = ref.read(secureStorageProvider);
    final id = await store.read(key: 'installationId'), secret = await store.read(key: 'installationSecret');
    if (id == null || secret == null) return null;
    return Options(headers: {'X-Installation-Id': id, 'X-Installation-Secret': secret});
  }

  Future<void> _registerDevice() async {
    final store = ref.read(secureStorageProvider), dio = ref.read(dioProvider), s = ref.read(settingsProvider);
    if (s.unregistered) return; // the user deleted the server record; content still syncs anonymously
    var auth = await _auth();
    if (auth == null) {
      final r = await dio.post('/api/v1/devices/register',
          data: {'platform': defaultTargetPlatform.name.toLowerCase(), 'appVersion': appVersion, 'language': s.lang});
      await store.write(key: 'installationId', value: r.data['installationId']);
      await store.write(key: 'installationSecret', value: r.data['secret']);
      auth = await _auth();
    }
    final v = int.tryParse(await ref.read(userDbProvider).kv('syncVersion') ?? '') ?? 0;
    await dio.put('/api/v1/devices/preferences',
        data: {'language': s.lang, 'pushEnabled': s.pushOn, 'generalReminders': s.reminders}, options: auth);
    await dio.post('/api/v1/devices/sync', data: {'contentVersion': v}, options: auth);
  }

  Future<void> sendPushToken(String token) async {
    final auth = await _auth();
    if (apiBaseUrl.isEmpty || auth == null) return;
    try {
      await ref.read(dioProvider).put('/api/v1/devices/token', data: {'token': token}, options: auth);
    } on DioException catch (e) {
      debugPrint('push token upload failed: ${e.message}');
    }
  }

  /// Deletes the server-side record. Local data is untouched.
  Future<bool> deleteRegistration() async {
    final auth = await _auth();
    if (auth == null) return true;
    try {
      await ref.read(dioProvider).delete('/api/v1/devices/registration', options: auth);
    } on DioException {
      return false;
    }
    await ref.read(secureStorageProvider).deleteAll();
    return true;
  }
}

final syncProvider = NotifierProvider<SyncService, SyncState>(SyncService.new);

/// Applies one /content/sync payload atomically, so a crash can never leave half of it.
Future<void> applySync(UserDb db, Map<String, dynamic> data) => db.transaction(() async {
      DateTime? date(dynamic v) => v == null ? null : DateTime.parse(v);
      final t = db.remoteReminders;
      if (data['full'] == true) await db.delete(t).go();
      final gone = [for (final id in data['deletedReminderIds'] as List? ?? const []) '$id'];
      for (final j in data['reminders'] as List? ?? const []) {
        if (j['isActive'] != true) {
          gone.add('${j['id']}');
          continue;
        }
        await db.into(t).insertOnConflictUpdate(reminderRow(ReminderMessage(
            id: '${j['id']}',
            category: j['category'],
            titleAr: j['titleAr'],
            bodyAr: j['bodyAr'],
            titleEn: j['titleEn'],
            bodyEn: j['bodyEn'],
            icon: j['iconKey'] ?? 'bell',
            sound: j['soundKey'] ?? 'default',
            priority: j['priority'] ?? 0,
            sortOrder: j['sortOrder'] ?? 0,
            startAt: date(j['startAtUtc']),
            expireAt: date(j['expireAtUtc']))));
      }
      await (db.delete(t)..where((r) => r.id.isIn(gone))).go();
      // Schedules, categories and content items are small and always sent complete.
      for (final k in ['schedules', 'categories', 'content']) {
        if (data[k] != null) await db.setKv(k, jsonEncode(data[k]));
      }
      for (final a in data['announcements'] as List? ?? const []) {
        await db.into(db.inbox).insert(
            InboxCompanion.insert(
                id: 'push-${a['id']}',
                at: date(a['sentAtUtc'])!,
                title: a['title'],
                body: a['body'],
                route: a['route'] ?? '/inbox',
                category: const Value('announcement')),
            mode: InsertMode.insertOrIgnore);
      }
      await db.setKv('syncVersion', '${data['version']}');
    });
