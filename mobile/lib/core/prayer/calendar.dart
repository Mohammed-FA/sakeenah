import '../settings.dart';
import 'prayer_times.dart';

const calendarDays = 90;

/// Prayer times as an iCalendar file. The phone's own calendar then alerts offline, even while a web page is closed.
String prayerCalendar(Settings s, DateTime now) {
  final ar = s.lang == 'ar', zone = zoneOf(s), today = now.toUtc().add(zone.timeZone(now.millisecondsSinceEpoch).offset);
  String two(int n) => '$n'.padLeft(2, '0');
  String utc(DateTime d) {
    final u = d.toUtc();
    return '${u.year}${two(u.month)}${two(u.day)}T${two(u.hour)}${two(u.minute)}${two(u.second)}Z';
  }

  final out = ['BEGIN:VCALENDAR', 'VERSION:2.0', 'PRODID:-//Sakeenah//Prayer Times//AR', 'CALSCALE:GREGORIAN', 'X-WR-CALNAME:${ar ? 'سكينة' : 'Sakeenah'}'];
  void event(String id, DateTime at, String title, List<int> alarms) => out.addAll([
        'BEGIN:VEVENT',
        'UID:$id@sakeenah',
        'DTSTAMP:${utc(now)}',
        'DTSTART:${utc(at)}',
        'DTEND:${utc(at.add(const Duration(minutes: 10)))}',
        'SUMMARY:$title',
        'TRANSP:TRANSPARENT', // never marks the user as busy
        for (final m in alarms) ...['BEGIN:VALARM', 'ACTION:DISPLAY', 'DESCRIPTION:$title', 'TRIGGER:${m == 0 ? 'PT0S' : '-PT${m}M'}', 'END:VALARM'],
        'END:VEVENT',
      ]);

  for (var i = 0; i < calendarDays; i++) {
    final day = addDays(today, i);
    for (final e in DayTimes(s, day, zone).times.entries) {
      if (!s.prayerOn(e.key) || !e.value.isAfter(now)) continue;
      event('${e.key.name}-${day.year}${two(day.month)}${two(day.day)}', e.value, ar ? 'صلاة ${e.key.ar}' : '${e.key.en} prayer',
          [0, if (s.alertOn(PrayerAlert.before)) s.minutesBefore]);
    }
  }
  event('renew', DayTimes(s, addDays(today, calendarDays - 1), zone)[Salah.dhuhr].add(const Duration(hours: 1)),
      ar ? 'جدّد المواقيت من تطبيق سكينة' : 'Renew the times in Sakeenah', const [0]);
  out.add('END:VCALENDAR');
  return '${out.join('\r\n')}\r\n';
}
