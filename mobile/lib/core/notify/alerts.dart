import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../db/user_db.dart';
import '../native.dart';
import '../prayer/prayer_times.dart';
import '../settings.dart';
import 'default_reminders.dart';
import 'planner.dart';

bool _zonesLoaded = false;

/// Follows the device time zone; called at start and on every resume.
Future<void> refreshTimeZone() async {
  if (!_zonesLoaded) {
    tzdata.initializeTimeZones();
    _zonesLoaded = true;
  }
  try {
    tz.setLocalLocation(tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier));
  } catch (e) {
    debugPrint('time zone lookup failed: $e');
  }
}

class AlertScheduler {
  AlertScheduler(this._ref);
  final Ref _ref;
  final _plugin = FlutterLocalNotificationsPlugin();
  final taps = StreamController<String>.broadcast();
  bool _ready = false, _running = false, _again = false;

  /// Returns the route of the notification that launched the app, if any.
  Future<String?> init() async {
    if (kIsWeb) {
      _ready = true; // a closed web page cannot alert, but reminders still fill the inbox
      return null;
    }
    await _plugin.initialize(
        settings: const InitializationSettings(
            android: AndroidInitializationSettings('ic_notification'),
            iOS: DarwinInitializationSettings(
                requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false)),
        onDidReceiveNotificationResponse: (r) => taps.add(r.payload ?? '/home'));
    _ready = true;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    return launch?.didNotificationLaunchApp ?? false ? launch!.notificationResponse?.payload : null;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin.resolvePlatformSpecificImplementation();
  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin.resolvePlatformSpecificImplementation();

  Future<bool> allowed() async {
    if (!_ready || kIsWeb) return false;
    return isIOS
        ? (await _ios?.checkPermissions())?.isEnabled ?? false
        : await _android?.areNotificationsEnabled() ?? false;
  }

  Future<bool> request() async {
    final ok = isIOS
        ? await _ios?.requestPermissions(alert: true, badge: true, sound: true)
        : await _android?.requestNotificationsPermission();
    _ref.invalidate(notificationsAllowedProvider);
    return ok ?? false;
  }

  Future<void> openSettings() => _plugin.openAppNotificationSettings();

  NotificationDetails _details(Kind k, Settings s, String messageSound) {
    final sound = switch (k) {
      Kind.adhan => s.adhanSound,
      Kind.before || Kind.iqama => s.alertSound,
      Kind.general => s.reminderSound ? messageSound : 'silent',
      Kind.personal || Kind.refresh => s.reminderSound ? 'default' : 'silent',
    };
    final raw = sound != 'default' && sound != 'silent';
    final (id, name) = switch (k) {
      Kind.adhan => ('adhan', 'الأذان'),
      Kind.before || Kind.iqama => ('prayer', 'تنبيهات الصلاة والإقامة'),
      _ => ('reminders', 'التذكيرات'),
    };
    final urgent = id != 'reminders';
    return NotificationDetails(
        // Android channels are immutable, so every sound and vibration choice has its own.
        android: AndroidNotificationDetails('${id}_${sound}_${s.vibrate ? 'v' : 'n'}', name,
            importance: urgent ? Importance.max : Importance.defaultImportance,
            priority: urgent ? Priority.high : Priority.defaultPriority,
            playSound: sound != 'silent',
            sound: raw ? RawResourceAndroidNotificationSound(sound) : null,
            enableVibration: s.vibrate,
            // Alarm usage keeps the adhan audible when silent mode starts at the same moment.
            audioAttributesUsage: k == Kind.adhan ? AudioAttributesUsage.alarm : AudioAttributesUsage.notification,
            category: urgent ? AndroidNotificationCategory.alarm : AndroidNotificationCategory.reminder,
            // At short intervals each dua makes way for the next instead of piling up in the shade.
            timeoutAfter: k == Kind.general && (s.reminderInterval ?? 60) < 60 ? s.reminderInterval! * 60000 : null,
            styleInformation: const BigTextStyleInformation('')),
        iOS: DarwinNotificationDetails(
            presentSound: sound != 'silent', sound: raw ? '$sound.caf' : null, threadIdentifier: id));
  }

  Future<void> showNow(String title, String body, String route) async {
    if (!_ready || kIsWeb) return;
    await _plugin.show(
        id: 8000000 + DateTime.now().millisecondsSinceEpoch ~/ 1000 % 100000,
        title: title,
        body: body,
        payload: route,
        notificationDetails: _details(Kind.general, _ref.read(settingsProvider), 'default'));
  }

  /// Rebuilds everything that is pending. Calls made while one is running collapse into one rerun.
  Future<void> reschedule() async {
    if (!_ready) return;
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    try {
      do {
        _again = false;
        await _reschedule();
      } while (_again);
    } catch (e, st) {
      debugPrint('reschedule failed: $e\n$st');
    } finally {
      _running = false;
    }
  }

  Future<void> _reschedule() async {
    final s = _ref.read(settingsProvider), db = _ref.read(userDbProvider), now = DateTime.now();
    final schedule = await db.kv('schedules');
    final items = plan(
        s: s,
        now: now,
        messages: await db.messages(),
        rules: schedule == null
            ? const [defaultRule]
            : [for (final j in jsonDecode(schedule) as List) ReminderRule.fromJson(Map<String, dynamic>.from(j))],
        personal: [
          for (final r in await db.select(db.personalReminders).get())
            PersonalReminder(
                id: r.id,
                title: r.title,
                body: r.body,
                minute: r.minute,
                days: r.days,
                enabled: r.enabled,
                route: r.route)
        ],
        limit: isIOS ? 60 : 400 - _countdownSlots);

    await db.replacePlannedInbox([
      for (final i in items.where((i) => i.kind == Kind.general || i.kind == Kind.personal))
        for (var d = 0; d < (i.repeat == Repeat.none ? 1 : 14); d += i.repeat == Repeat.weekly ? 7 : 1)
          _inboxRow(i, tz.TZDateTime(i.at.location, i.at.year, i.at.month, i.at.day + d, i.at.hour, i.at.minute))
    ], now);
    if (kIsWeb) return;

    await Native.setSilentWindows(silentWindows(s, now));
    await _plugin.cancelAllPendingNotifications();
    if (!await allowed()) return;
    await _countdown(s, now);
    final exact = await Native.canScheduleExact()
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    for (final i in items) {
      if (!i.at.isAfter(DateTime.now())) continue;
      await _plugin.zonedSchedule(
          id: i.id,
          title: i.title,
          body: i.body,
          payload: i.route,
          scheduledDate: i.at,
          // General reminders do not need minute precision, so the system may batch them.
          androidScheduleMode: i.kind == Kind.general || i.kind == Kind.refresh
              ? AndroidScheduleMode.inexactAllowWhileIdle
              : exact,
          notificationDetails: _details(i.kind, s, i.sound),
          matchDateTimeComponents: switch (i.repeat) {
            Repeat.none => null,
            Repeat.daily => DateTimeComponents.time,
            Repeat.weekly => DateTimeComponents.dayOfWeekAndTime,
          });
    }
  }

  static const _countdownId = 7990000, _countdownSlots = 36;

  /// One notification per prayer, each counting down to the next. A scheduled copy appears at every prayer time and
  /// removes itself when its own countdown ends, so the chain runs on while the app is closed.
  Future<void> _countdown(Settings s, DateTime now) async {
    await _plugin.cancel(id: _countdownId);
    if (!isAndroid || !s.countdown || !s.hasLocation) return;
    final next = upcomingPrayers(s, now, _countdownSlots);
    AndroidNotificationDetails details(tz.TZDateTime target, DateTime from) => AndroidNotificationDetails('countdown', 'العد التنازلي للصلاة',
        importance: Importance.low,
        priority: Priority.low,
        playSound: false,
        enableVibration: false,
        silent: true,
        ongoing: true,
        onlyAlertOnce: true,
        visibility: NotificationVisibility.public, // the time is not private, so it shows in full when locked
        showWhen: true,
        when: target.millisecondsSinceEpoch,
        usesChronometer: true,
        chronometerCountDown: true,
        timeoutAfter: target.difference(from).inMilliseconds);
    String title(Salah p) => s.lang == 'ar' ? 'باقي على صلاة ${p.ar}' : 'Time left until ${p.en}';
    String body(tz.TZDateTime t) => DateFormat.jm(s.lang).format(t);
    await _plugin.show(
        id: _countdownId,
        title: title(next.first.$1),
        body: body(next.first.$2),
        payload: '/prayers',
        notificationDetails: NotificationDetails(android: details(next.first.$2, now)));
    for (var i = 0; i + 1 < next.length; i++) {
      final (at, (p, target)) = (next[i].$2, next[i + 1]);
      await _plugin.zonedSchedule(
          id: _countdownId + 1 + i,
          title: title(p),
          body: body(target),
          payload: '/prayers',
          scheduledDate: at,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          notificationDetails: NotificationDetails(android: details(target, at)));
    }
  }

  InboxCompanion _inboxRow(Planned i, tz.TZDateTime at) => InboxCompanion.insert(
      id: '${i.id}@${at.millisecondsSinceEpoch ~/ 60000}',
      at: at,
      title: i.title,
      body: i.body,
      route: i.route,
      category: Value(i.category),
      planned: const Value(true));
}

final alertsProvider = Provider<AlertScheduler>(AlertScheduler.new);
final notificationsAllowedProvider = FutureProvider<bool>((ref) => ref.watch(alertsProvider).allowed());
