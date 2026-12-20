import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakeenah/core/db/content_db.dart';
import 'package:sakeenah/core/declination.dart';
import 'package:sakeenah/core/db/user_db.dart';
import 'package:sakeenah/core/notify/default_reminders.dart';
import 'package:sakeenah/core/notify/planner.dart';
import 'package:sakeenah/core/prayer/calendar.dart';
import 'package:sakeenah/core/prayer/prayer_times.dart';
import 'package:sakeenah/core/settings.dart';
import 'package:sakeenah/core/sync/sync_service.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

const cairo = {'lat': 30.0444, 'lng': 31.2357, 'zone': 'Africa/Cairo', 'method': 'egyptian'};
const makkah = {'lat': 21.4225, 'lng': 39.8262, 'zone': 'Asia/Riyadh', 'method': 'ummAlQura'};

String hm(tz.TZDateTime t) => '${t.hour}:${t.minute.toString().padLeft(2, '0')}';

List<Planned> planFor(Map<String, dynamic> raw, DateTime now,
        {List<ReminderMessage> messages = defaultReminders,
        List<ReminderRule> rules = const [defaultRule],
        List<PersonalReminder> personal = const [],
        int limit = 400}) =>
    plan(s: Settings(raw), now: now, messages: messages, rules: rules, personal: personal, limit: limit);

void main() {
  tzdata.initializeTimeZones();
  setUp(() => tz.setLocalLocation(tz.getLocation('Africa/Cairo')));
  final now = DateTime.utc(2026, 12, 17, 8);

  group('prayer times', () {
    test('are ordered and plausible in Cairo', () {
      final t = DayTimes(const Settings(cairo), DateTime(2026, 12, 17), tz.getLocation('Africa/Cairo'));
      final all = [t[Salah.fajr], t.sunrise, t[Salah.dhuhr], t[Salah.asr], t[Salah.maghrib], t[Salah.isha]];
      for (var i = 1; i < all.length; i++) {
        expect(all[i].isAfter(all[i - 1]), isTrue);
      }
      // Solar noon in Cairo on this date is 11:51, plus the authority's one minute.
      expect(t[Salah.dhuhr].hour * 60 + t[Salah.dhuhr].minute, closeTo(11 * 60 + 52, 2));
      expect(t[Salah.maghrib].hour, inInclusiveRange(16, 17));
    });

    test('Umm al-Qura Isha is 90 minutes after Maghrib, 120 in Ramadan', () {
      int gap(DateTime d) {
        final t = DayTimes(const Settings(makkah), d, tz.getLocation('Asia/Riyadh'));
        return t[Salah.isha].difference(t[Salah.maghrib]).inMinutes;
      }

      expect(gap(DateTime(2026, 12, 17)), 90);
      expect(hijri(DateTime(2027, 2, 20), 0).hMonth, 9);
      expect(gap(DateTime(2027, 2, 20)), 120);
    });

    test('Hanafi Asr is later and manual adjustments apply', () {
      final z = tz.getLocation('Africa/Cairo'), d = DateTime(2026, 12, 17);
      final base = DayTimes(const Settings(cairo), d, z);
      expect(DayTimes(const Settings({...cairo, 'hanafi': true}), d, z)[Salah.asr].isAfter(base[Salah.asr]), isTrue);
      final adjusted = DayTimes(const Settings({...cairo, 'adj.fajr': 5}), d, z);
      expect(adjusted[Salah.fajr].difference(base[Salah.fajr]).inMinutes, 5);
    });

    test('follow daylight saving changes', () {
      final z = tz.getLocation('Africa/Cairo');
      int noon(DateTime d) {
        final t = DayTimes(const Settings(cairo), d, z)[Salah.dhuhr];
        return t.hour * 60 + t.minute;
      }

      // Egypt moves its clocks forward on the last Friday of April (24 April 2026).
      expect(noon(DateTime(2026, 4, 25)) - noon(DateTime(2026, 4, 22)), closeTo(60, 2));
    });

    test('every method works at every latitude, also where the sun does not set', () {
      for (final m in methods.keys) {
        for (final lat in [-54.8, 0.0, 59.9, 69.6, 78.2]) {
          for (final month in [6, 12]) {
            final s = Settings({'lat': lat, 'lng': 18.9, 'zone': 'UTC', 'method': m});
            final t = DayTimes(s, DateTime(2026, month, 21), tz.UTC);
            expect(t.times.length, 5, reason: '$m $lat');
          }
        }
      }
    });

    test('next prayer rolls over midnight', () {
      final n = NextPrayer(const Settings(cairo), DateTime.utc(2026, 12, 17, 21));
      expect((n.prayer, n.current), (Salah.fajr, Salah.isha));
      expect(n.at.day, 18);
    });
  });

  test('qibla bearing and distance', () {
    expect(qiblaBearing(30.0444, 31.2357), closeTo(136.1, .5)); // Cairo
    expect(qiblaBearing(40.7128, -74.0060), closeTo(58.5, .5)); // New York
    expect(qiblaBearing(-6.2088, 106.8456), closeTo(295.1, .5)); // Jakarta
    expect(qiblaDistanceKm(kaabaLat, kaabaLng), closeTo(0, .001));
    expect(qiblaDistanceKm(51.5074, -0.1278), closeTo(4793, 15)); // London
  });

  test('the countdown chain lists the next prayers in order, across midnight', () {
    final s = Settings(cairo), now = DateTime.utc(2026, 12, 18, 19); // 21:00 in Cairo, after isha
    final next = upcomingPrayers(s, now, 36);
    expect(next.length, 36);
    expect(next.first.$1, Salah.fajr);
    expect(next.first.$2.day, 19);
    expect([for (final x in next.take(6)) x.$1], [Salah.fajr, Salah.dhuhr, Salah.asr, Salah.maghrib, Salah.isha, Salah.fajr]);
    for (var i = 1; i < next.length; i++) {
      expect(next[i].$2.isAfter(next[i - 1].$2), isTrue);
    }
  });

  test('the calendar file holds every prayer with its alerts', () {
    final now = DateTime.utc(2026, 12, 18, 10), s = Settings({...cairo, 'on.isha': false});
    final ics = prayerCalendar(s, now), events = ics.split('BEGIN:VEVENT').skip(1).toList();
    // Friday noon in Cairo: fajr and dhuhr (11:51) have passed, isha is switched off.
    expect(events.length, calendarDays * 4 - 2 + 1);
    final asr = DayTimes(s, DateTime.utc(2026, 12, 18), zoneOf(s))[Salah.asr].toUtc();
    expect(events.first, contains('UID:asr-20261218@sakeenah\r\n'));
    expect(events.first, contains('DTSTART:20261218T${'${asr.hour}'.padLeft(2, '0')}${'${asr.minute}'.padLeft(2, '0')}'));
    expect(events.first, allOf(contains('SUMMARY:صلاة العصر'), contains('TRIGGER:PT0S'), contains('TRIGGER:-PT10M')));
    expect(ics, isNot(contains('isha-')));
    expect({for (final e in events) RegExp('UID:(.*)').firstMatch(e)![1]}.length, events.length);
    expect(utf8.encode(ics).length, lessThan(400000));
    for (final line in ics.split('\r\n')) {
      expect(utf8.encode(line).length, lessThanOrEqualTo(75), reason: line); // longer lines need folding
    }
    expect(prayerCalendar(s.copyWith({'alert.before': false}), now), isNot(contains('TRIGGER:-PT10M')));
  });

  test('magnetic declination matches the World Magnetic Model', () {
    for (final (lat, lng, want) in const [(30.04, 31.24, 4.79), (31.5, 34.47, 4.95), (21.42, 39.83, 3.5), (51.5, -.13, 1.32), (40.71, -74.0, -12.44), (-33.87, 151.2, 12.84), (-17.7, 178.0, 12.81)]) {
      expect(declination(lat, lng), closeTo(want, .8), reason: '$lat, $lng');
    }
    expect(declination(90, 180).isFinite && declination(-90, -180).isFinite, isTrue);
  });

  test('hijri dates follow the Umm al-Qura calendar', () {
    (int, int, int) on(DateTime d, [int adjust = 0]) {
      final h = hijri(d, adjust);
      return (h.hDay, h.hMonth, h.hYear);
    }

    expect(on(DateTime(2026, 2, 18)), (1, 9, 1447)); // first day of Ramadan 1447
    // The conjunction was early on 9 December 2026. The "7 Rajab" in the mockup is sample text.
    expect(on(DateTime(2026, 12, 10)), (1, 7, 1448));
    expect(on(DateTime(2026, 12, 10), -1), (29, 6, 1448));
  });

  group('notification plan', () {
    test('three alerts per prayer, at the right moments, with the right text', () {
      final p = planFor(cairo, now);
      final t = DayTimes(const Settings(cairo), DateTime(2026, 12, 17), tz.getLocation('Africa/Cairo'))[Salah.dhuhr];
      Planned at(Duration d) => p.firstWhere((x) => x.at == t.add(d) && x.kind.index <= Kind.iqama.index);
      expect(at(const Duration(minutes: -10)).body, 'باقي 10 دقائق على أذان صلاة الظهر، استعد للصلاة.');
      expect(at(Duration.zero).body, 'حان الآن موعد أذان صلاة الظهر.');
      expect(at(const Duration(minutes: 15)).body, 'حان الآن وقت إقامة صلاة الظهر.');
    });

    test('ids are unique and replanning is identical', () {
      List<String> key(List<Planned> l) => [for (final x in l) '${x.id} ${x.at} ${x.body}'];
      final a = planFor(cairo, now), b = planFor(cairo, now);
      expect(key(a), key(b));
      expect({for (final x in a) x.id}.length, a.length);
      // An hour later the same occurrences must keep the same ids and texts.
      final later = key(planFor(cairo, now.add(const Duration(hours: 1)))).toSet();
      final stillDue = [
        for (final x in a)
          if (x.at.isBefore(now.add(const Duration(days: 10))) && x.at.isAfter(now.add(const Duration(hours: 1)))) '${x.id} ${x.at} ${x.body}'
      ];
      expect(later.containsAll(stillDue), isTrue);
    });

    test('stays inside the iOS budget and keeps prayers and reminders', () {
      final p = planFor(cairo, now, limit: 60, personal: const [
        PersonalReminder(id: 1, title: 'a', body: 'a', minute: 420),
        PersonalReminder(id: 2, title: 'b', body: 'b', minute: 420, days: 5),
      ]);
      expect(p.length, lessThanOrEqualTo(60));
      expect(p.where((x) => x.kind.index <= Kind.iqama.index).length, greaterThanOrEqualTo(40));
      expect(p.where((x) => x.kind == Kind.general), isNotEmpty);
      expect(p.where((x) => x.kind == Kind.personal).length, 3);
      expect(p.last.kind == Kind.refresh || p.any((x) => x.kind == Kind.refresh), isTrue);
    });

    test('respects switches for prayers and alert types', () {
      final p = planFor({...cairo, 'on.asr': false, 'alert.iqama': false, 'reminders': false}, now);
      expect(p.any((x) => x.body.contains('العصر')), isFalse);
      expect(p.any((x) => x.kind == Kind.iqama || x.kind == Kind.general), isFalse);
      expect(p.any((x) => x.kind == Kind.adhan), isTrue);
    });

    test('the administrator interval applies until the user overrides it', () {
      List<int> minutes(Map<String, dynamic> raw, ReminderRule r) => [
            for (final x in planFor(raw, DateTime.utc(2026, 12, 16, 22, 30), rules: [r]))
              if (x.kind == Kind.general && x.at.day == 18) x.at.hour * 60 + x.at.minute
          ];
      const hourly = ReminderRule(intervalMinutes: 60, start: 480, end: 1320, quietStart: 780, quietEnd: 900, maxPerDay: 20);
      final admin = minutes(cairo, hourly);
      expect(admin.take(3), [480, 540, 600]);
      expect(admin.any((m) => m >= 780 && m < 900), isFalse);
      expect(minutes({...cairo, 'reminderInterval': 120}, hourly).take(3), [480, 600, 720]);
      // Two minutes fills the budget within a day, so look at the next morning, and the rest of the plan is intact.
      final fast = planFor({...cairo, 'reminderInterval': 2}, DateTime.utc(2026, 12, 16, 22, 30), rules: [hourly]);
      expect([for (final x in fast.where((x) => x.kind == Kind.general).take(3)) x.at.hour * 60 + x.at.minute], [480, 482, 484]);
      expect(fast.length, lessThanOrEqualTo(400));
      expect(fast.where((x) => x.kind == Kind.adhan), isNotEmpty);
      expect(minutes(cairo, const ReminderRule(intervalMinutes: 60, maxPerDay: 3)).length, 3);
    });

    test('never repeats a message back to back and honours validity dates', () {
      for (final random in [true, false]) {
        for (final n in [2, 3, 5, 8]) {
          final g = planFor(cairo, now, messages: defaultReminders.take(n).toList(), rules: [ReminderRule(intervalMinutes: 30, maxPerDay: 40, random: random)])
              .where((x) => x.kind == Kind.general)
              .toList();
          for (var i = 1; i < g.length; i++) {
            expect(g[i].body, isNot(g[i - 1].body));
          }
        }
      }
      final expired = ReminderMessage(id: 'x', category: 'dhikr', titleAr: 't', bodyAr: 'old', expireAt: now);
      expect(planFor(cairo, now, messages: [expired]).any((x) => x.body == 'old'), isFalse);
    });

    test('quiet hours can cross midnight', () {
      expect([inQuiet(1400, 1320, 360), inQuiet(100, 1320, 360), inQuiet(700, 1320, 360), inQuiet(5, 5, 5)], [true, true, false, false]);
    });

    test('silent windows last 20 minutes and overlapping ones merge', () {
      final w = silentWindows(const Settings({...cairo, 'silentOn': true}), now);
      expect(w.first[1] - w.first[0], 20 * 60000);
      final long = silentWindows(const Settings({...cairo, 'silentOn': true, 'silentMinutes': 180}), now);
      for (var i = 1; i < long.length; i++) {
        expect(long[i][0], greaterThan(long[i - 1][1]));
      }
      expect(silentWindows(const Settings(cairo), now), isEmpty);
    });
  });

  group('bundled content', () {
    final c = ContentDb(sqlite3.open('assets/data/content.db', mode: OpenMode.readOnly));
    test('the Quran is complete', () {
      expect(c.surahs.length, 114);
      expect([for (var p = 1; p <= 604; p++) c.page(p).length].reduce((a, b) => a + b), 6236);
      expect((c.juzStarts().length, c.hizbStarts().length), (30, 60));
      expect((c.ayah(2, 255).page, c.ayah(2, 255).juz), (42, 3));
    });
    test('the basmala is a heading exactly where it belongs', () {
      final basmala = normalizeArabic(c.ayah(1, 1).text);
      for (var s = 2; s <= 114; s++) {
        final a = c.ayah(s, 1);
        expect(normalizeArabic(a.text).startsWith(basmala), s != 9, reason: 'surah $s');
        expect(normalizeArabic(a.body).startsWith(basmala), isFalse, reason: 'surah $s');
        expect(a.body, isNotEmpty);
      }
    });
    test('search ignores diacritics and hamza forms', () {
      expect(c.search('الله لا إله إلا هو الحي القيوم').map((a) => '${a.surah}:${a.number}'), containsAll(['2:255', '3:2']));
      expect(c.search("%' OR 1=1 --"), isEmpty);
    });
    test('cities are searchable in Arabic and English and name a GPS fix', () {
      expect(c.searchCities('القاهره').first.zone, 'Africa/Cairo');
      expect(c.searchCities('lond').first.zone, 'Europe/London');
      expect(c.nearestCity(21.42, 39.83)?.ar, 'مكة المكرمة');
      expect(c.nearestCity(0, -30), isNull);
    });
    test('adhkar and names are present', () {
      for (final k in ['morning', 'evening', 'sleep', 'wake', 'after_prayer']) {
        expect(c.adhkar(c.categories(k).single.id), isNotEmpty);
      }
      expect(c.names.length, 99);
    });
  });

  group('synchronisation', () {
    late UserDb db;
    setUp(() => db = UserDb(NativeDatabase.memory()));
    tearDown(() => db.close());
    Map<String, dynamic> msg(int id, {bool active = true, String body = 'نص'}) =>
        {'id': id, 'category': 'dhikr', 'titleAr': 'ت', 'bodyAr': body, 'isActive': active};

    test('a fresh install already has reminders', () async {
      expect((await db.messages()).length, defaultReminders.length);
      expect(await db.select(db.personalReminders).get(), hasLength(5));
    });

    test('full then incremental payloads, with edits, deactivation and deletion', () async {
      await applySync(db, {'full': true, 'version': 5, 'reminders': [msg(1), msg(2), msg(3)], 'schedules': [{'intervalMinutes': 60}]});
      expect({for (final m in await db.messages()) m.id}, {'1', '2', '3'});
      await applySync(db, {'full': false, 'version': 9, 'reminders': [msg(1, body: 'معدل'), msg(2, active: false)], 'deletedReminderIds': [3]});
      final left = await db.messages();
      expect((left.single.id, left.single.bodyAr), ('1', 'معدل'));
      expect((await db.kv('syncVersion'), await db.kv('schedules')), ('9', '[{"intervalMinutes":60}]'));
    });

    test('the same announcement is stored once and a bad payload changes nothing', () async {
      final a = {'version': 1, 'announcements': [{'id': 7, 'title': 'ع', 'body': 'ب', 'sentAtUtc': '2026-12-17T08:00:00Z'}]};
      await applySync(db, a);
      await applySync(db, a);
      expect(await db.select(db.inbox).get(), hasLength(1));
      await expectLater(applySync(db, {'full': true, 'version': 2, 'reminders': [{'id': 1, 'isActive': true}]}), throwsA(anything));
      expect((await db.messages()).length, defaultReminders.length);
    });

    test('replanning keeps delivered inbox rows', () async {
      InboxCompanion row(String id, DateTime at) => InboxCompanion.insert(id: id, at: at, title: 't', body: 'b', route: '/').copyWith(planned: const Value(true));
      await db.replacePlannedInbox([row('past', now.subtract(const Duration(hours: 1))), row('future', now.add(const Duration(hours: 1)))], now);
      await db.replacePlannedInbox([], now);
      expect((await db.select(db.inbox).get()).single.id, 'past');
    });
  });
}
