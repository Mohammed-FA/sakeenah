import 'dart:math';

import 'package:timezone/timezone.dart' as tz;

import '../../l10n/l10n.dart';
import '../prayer/prayer_times.dart';
import '../settings.dart';

/// Reminder text managed by the administrator, or bundled with the app.
class ReminderMessage {
  const ReminderMessage(
      {required this.id, required this.category, required this.titleAr, required this.bodyAr, this.titleEn, this.bodyEn, this.icon = 'bell', this.sound = 'default', this.priority = 0, this.sortOrder = 0, this.startAt, this.expireAt});
  final String id, category, titleAr, bodyAr, icon, sound;
  final String? titleEn, bodyEn;
  final int priority, sortOrder;
  final DateTime? startAt, expireAt;

  String title(bool ar) => ar || (titleEn ?? '').isEmpty ? titleAr : titleEn!;
  String body(bool ar) => ar || (bodyEn ?? '').isEmpty ? bodyAr : bodyEn!;
  bool activeAt(DateTime t) => !(startAt?.isAfter(t) ?? false) && (expireAt?.isAfter(t) ?? true);
}

/// Delivery rule synchronised from the dashboard. Times are minutes after local midnight.
class ReminderRule {
  const ReminderRule(
      {this.intervalMinutes = 180, this.start = 480, this.end = 1320, this.quietStart, this.quietEnd, this.maxPerDay = 8, this.days = 127, this.random = true, this.specificTimes = const [], this.from, this.until, this.categories = const []});

  factory ReminderRule.fromJson(Map<String, dynamic> j) => ReminderRule(
        intervalMinutes: j['intervalMinutes'] ?? 180,
        start: j['startMinute'] ?? 0,
        end: j['endMinute'] ?? 1440,
        quietStart: j['quietStartMinute'],
        quietEnd: j['quietEndMinute'],
        maxPerDay: j['maximumDailyNotifications'] ?? 8,
        days: j['daysOfWeek'] ?? 127,
        random: j['selectionMode'] != 'Sequential',
        specificTimes: List<int>.from(j['specificMinutes'] ?? const []),
        from: DateTime.tryParse(j['startAtUtc'] ?? ''),
        until: DateTime.tryParse(j['expireAtUtc'] ?? ''),
        categories: List<String>.from(j['categories'] ?? const []),
      );

  final int intervalMinutes, start, end, maxPerDay, days;
  final int? quietStart, quietEnd;
  final bool random;
  final List<int> specificTimes;
  final DateTime? from, until;
  final List<String> categories;

  /// Slot minutes for one day with the user's overrides applied on top.
  List<int> slots(Settings s) {
    final qs = s.quietStart ?? quietStart, qe = s.quietEnd ?? quietEnd;
    // The 15-minute floor guards against an administrator typo; a user may choose down to 2 minutes.
    final step = s.reminderInterval != null ? max(2, s.reminderInterval!) : max(15, intervalMinutes);
    final all = specificTimes.isNotEmpty && s.reminderInterval == null
        ? ([...specificTimes]..sort())
        : [for (var m = start; m < min(end, 1440); m += step) m];
    final open = all.where((m) => !inQuiet(m, qs, qe)).toList();
    // An explicit user frequency outranks the administrator's daily cap.
    return s.reminderInterval != null ? open : open.take(maxPerDay).toList();
  }
}

bool inQuiet(int m, int? start, int? end) {
  if (start == null || end == null || start == end) return false;
  return start < end ? m >= start && m < end : m >= start || m < end;
}

class PersonalReminder {
  const PersonalReminder(
      {required this.id, required this.title, required this.body, required this.minute, this.days = 127, this.enabled = true, this.route = '/reminders'});
  final int id, minute;
  /// Bit 0 is Monday, bit 6 is Sunday.
  final int days;
  final String title, body, route;
  final bool enabled;
}

enum Kind { before, adhan, iqama, general, personal, refresh }

enum Repeat { none, daily, weekly }

class Planned {
  const Planned(this.id, this.at, this.kind, this.title, this.body, this.route, {this.repeat = Repeat.none, this.category = '', this.sound = 'default'});
  final int id;
  final tz.TZDateTime at;
  final Kind kind;
  final String title, body, route, category, sound;
  final Repeat repeat;
}

/// Builds the complete rolling schedule. Pure and deterministic: planning twice for the
/// same moment gives the same ids and texts, so rescheduling can never duplicate.
///
/// [limit] is the platform's pending-notification budget (iOS keeps only 64).
List<Planned> plan({
  required Settings s,
  required DateTime now,
  required List<ReminderMessage> messages,
  required List<ReminderRule> rules,
  required List<PersonalReminder> personal,
  int limit = 400,
  int days = 14,
}) {
  final ar = s.lang == 'ar';
  final out = <Planned>[];

  // Personal reminders repeat natively, so they survive without reopening the app.
  final device = tz.TZDateTime.from(now, tz.local);
  for (final p in personal.where((p) => p.enabled && p.days != 0)) {
    tz.TZDateTime next(int? weekday) {
      for (var d = 0;; d++) {
        final t = tz.TZDateTime(tz.local, device.year, device.month, device.day + d, p.minute ~/ 60, p.minute % 60);
        if (t.isAfter(now) && (weekday == null || t.weekday == weekday)) return t;
      }
    }

    if (p.days == 127) {
      out.add(Planned(3000000 + p.id * 8, next(null), Kind.personal, p.title, p.body, p.route, repeat: Repeat.daily));
    } else {
      for (var w = 1; w <= 7; w++) {
        if (p.days & (1 << (w - 1)) != 0) {
          out.add(Planned(3000000 + p.id * 8 + w, next(w), Kind.personal, p.title, p.body, p.route, repeat: Repeat.weekly));
        }
      }
    }
  }
  if (out.length > limit ~/ 3) out.removeRange(limit ~/ 3, out.length);

  final prayers = s.prayerAlerts && s.hasLocation ? _prayers(s, now, days, ar) : <Planned>[];
  final general = s.reminders ? _general(s, now, messages, rules, days, ar) : <Planned>[];

  // Prayers come first; general reminders are guaranteed a quarter of the budget.
  final room = limit - out.length - 1;
  final forGeneral = min(general.length, max(room ~/ 4, room - prayers.length));
  final p = prayers.take(room - forGeneral).toList();
  out
    ..addAll(p)
    ..addAll(general.take(forGeneral));
  if (p.isNotEmpty) {
    // Once the window is used up nothing else can fire, so say so instead of going quiet.
    final end = p.last.at.add(const Duration(hours: 1));
    out.add(Planned(9000000, end, Kind.refresh, ar ? 'سكينة' : 'Sakeenah',
        ar ? 'افتح سكينة لتجديد جدول تنبيهات الصلاة.' : 'Open Sakeenah to renew your prayer alerts.', '/home'));
  }
  return out..sort((x, y) => x.at.compareTo(y.at));
}

List<Planned> _prayers(Settings s, DateTime now, int days, bool ar) {
  final zone = zoneOf(s), today = tz.TZDateTime.from(now, zone);
  final out = <Planned>[];
  for (var d = -1; d < days; d++) {
    final day = addDays(today, d), t = DayTimes(s, day, zone);
    final epochDay = day.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    for (final x in Salah.values.where(s.prayerOn)) {
      // On Friday the noon prayer is Jumu'ah.
      final name = x == Salah.dhuhr && day.weekday == DateTime.friday ? (ar ? 'الجمعة' : "Jumu'ah") : x.label(ar);
      void add(PrayerAlert a, Kind k, int offset, String body) {
        final at = t[x].add(Duration(minutes: offset));
        if (s.alertOn(a) && at.isAfter(now)) {
          out.add(Planned(1000000 + epochDay % 10000 * 15 + x.index * 3 + a.index, at, k,
              ar ? 'صلاة $name' : '$name prayer', body, '/prayers'));
        }
      }

      final m = s.minutesBefore;
      add(PrayerAlert.before, Kind.before, -m,
          ar ? 'باقي ${m == 2 ? 'دقيقتين' : minutesAr(m)} على أذان صلاة $name، استعد للصلاة.' : '$m minutes until the $name adhan. Get ready to pray.');
      add(PrayerAlert.adhan, Kind.adhan, 0, ar ? 'حان الآن موعد أذان صلاة $name.' : 'It is now time for the $name adhan.');
      add(PrayerAlert.iqama, Kind.iqama, s.iqama(x), ar ? 'حان الآن وقت إقامة صلاة $name.' : 'It is now time for the $name iqama.');
    }
  }
  return out..sort((a, b) => a.at.compareTo(b.at));
}

List<Planned> _general(Settings s, DateTime now, List<ReminderMessage> messages, List<ReminderRule> rules, int days, bool ar) {
  final device = tz.TZDateTime.from(now, tz.local);
  final byMinute = <int, Planned>{};
  // A personal frequency replaces the schedule, so it applies to one rule, not to each of them.
  for (final rule in s.reminderInterval == null ? rules : rules.take(1)) {
    final pool = messages
        .where((m) => !s.mutedCategories.contains(m.category) && (rule.categories.isEmpty || rule.categories.contains(m.category)))
        .toList()
      ..sort((a, b) => a.priority != b.priority ? b.priority - a.priority : a.sortOrder != b.sortOrder ? a.sortOrder - b.sortOrder : a.id.compareTo(b.id));
    final slots = rule.slots(s);
    if (pool.isEmpty || slots.isEmpty) continue;
    String? last;
    for (var d = 0; d < days; d++) {
      final day = addDays(device, d);
      if (rule.days & (1 << (day.weekday - 1)) == 0) continue;
      final dayNo = day.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
      for (var i = 0; i < slots.length; i++) {
        final at = tz.TZDateTime(tz.local, day.year, day.month, day.day, slots[i] ~/ 60, slots[i] % 60);
        final live = pool.where((m) => m.activeAt(at)).toList();
        if (live.isEmpty) continue;
        var pick = _pick(live, dayNo * slots.length + i, rule.random);
        if (pick.id == last && live.length > 1) pick = live[(live.indexOf(pick) + 1) % live.length];
        last = pick.id;
        if (!at.isAfter(now) || (rule.from?.isAfter(at) ?? false) || !(rule.until?.isAfter(at) ?? true)) continue;
        final minute = at.millisecondsSinceEpoch ~/ 60000;
        byMinute.putIfAbsent(
            minute,
            () => Planned(5000000 + minute % 1000000, at, Kind.general, pick.title(ar), pick.body(ar), '/inbox',
                category: pick.category, sound: pick.sound));
      }
    }
  }
  return byMinute.values.toList()..sort((a, b) => a.at.compareTo(b.at));
}

/// Walks a fresh shuffle of the pool each cycle, so every message is used before any repeats.
ReminderMessage _pick(List<ReminderMessage> pool, int k, bool random) {
  final n = pool.length;
  if (!random || n < 3) return pool[k % n];
  return (List.of(pool)..shuffle(Random(k ~/ n)))[k % n];
}

/// Merged [start, end] windows (epoch ms) during which Android should stay silent.
List<List<int>> silentWindows(Settings s, DateTime now, {int days = 14}) {
  if (!s.silentOn || !s.hasLocation) return [];
  final zone = zoneOf(s), today = tz.TZDateTime.from(now, zone), len = s.silentMinutes * 60000;
  final starts = [
    for (var d = -1; d < days; d++)
      for (final t in DayTimes(s, addDays(today, d), zone).times.values) t.millisecondsSinceEpoch
  ]..sort();
  final out = <List<int>>[];
  for (final t in starts.where((t) => t > now.millisecondsSinceEpoch)) {
    if (out.isNotEmpty && t <= out.last[1]) {
      out.last[1] = t + len;
    } else {
      out.add([t, t + len]);
    }
  }
  return out;
}
