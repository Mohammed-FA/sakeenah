import 'dart:math';

import 'package:adhan_dart/adhan_dart.dart' as a;
import 'package:hijri/hijri_calendar.dart';
import 'package:timezone/timezone.dart' as tz;

import '../settings.dart';

const methods = <String, (String, String)>{
  'egyptian': ('الهيئة المصرية العامة للمساحة', 'Egyptian General Authority'),
  'ummAlQura': ('أم القرى، مكة المكرمة', 'Umm Al-Qura, Makkah'),
  'muslimWorldLeague': ('رابطة العالم الإسلامي', 'Muslim World League'),
  'northAmerica': ('أمريكا الشمالية ISNA', 'ISNA, North America'),
  'karachi': ('جامعة العلوم الإسلامية، كراتشي', 'Karachi'),
  'dubai': ('دبي', 'Dubai'),
  'kuwait': ('الكويت', 'Kuwait'),
  'qatar': ('قطر', 'Qatar'),
  'jordan': ('الأردن', 'Jordan'),
  'algerian': ('الجزائر', 'Algeria'),
  'tunisia': ('تونس', 'Tunisia'),
  'morocco': ('المغرب', 'Morocco'),
  'turkiye': ('رئاسة الشؤون الدينية، تركيا', 'Diyanet, Türkiye'),
  'france': ('اتحاد المنظمات الإسلامية بفرنسا', 'UOIF, France'),
  'singapore': ('سنغافورة', 'Singapore'),
  'moonsightingCommittee': ('لجنة رؤية الهلال', 'Moonsighting Committee'),
  'custom': ('زوايا مخصصة', 'Custom angles'),
};

a.CalculationParameters _params(Settings s, DateTime day) {
  final p = switch (s.method) {
    'ummAlQura' => a.CalculationMethodParameters.ummAlQura(),
    'muslimWorldLeague' => a.CalculationMethodParameters.muslimWorldLeague(),
    'northAmerica' => a.CalculationMethodParameters.northAmerica(),
    'karachi' => a.CalculationMethodParameters.karachi(),
    'dubai' => a.CalculationMethodParameters.dubai(),
    'kuwait' => a.CalculationMethodParameters.kuwait(),
    'qatar' => a.CalculationMethodParameters.qatar(),
    'jordan' => a.CalculationMethodParameters.jordan(),
    'algerian' => a.CalculationMethodParameters.algerian(),
    'tunisia' => a.CalculationMethodParameters.tunisia(),
    'morocco' => a.CalculationMethodParameters.morocco(),
    'turkiye' => a.CalculationMethodParameters.turkiye(),
    'france' => a.CalculationMethodParameters.france(),
    'singapore' => a.CalculationMethodParameters.singapore(),
    'moonsightingCommittee' => a.CalculationMethodParameters.moonsightingCommittee(),
    'custom' => a.CalculationParameters(
        method: a.CalculationMethod.other,
        fajrAngle: s.fajrAngle,
        ishaAngle: s.ishaAngle,
        ishaInterval: s.ishaInterval),
    _ => a.CalculationMethodParameters.egyptian(),
  };
  // Umm al-Qura delays Isha to 120 minutes after Maghrib in Ramadan.
  if (s.method == 'ummAlQura' && hijri(day, s.hijriAdjust).hMonth == 9) p.ishaInterval = 120;
  p.madhab = s.hanafi ? a.Madhab.hanafi : a.Madhab.shafi;
  p.highLatitudeRule = s.highLat == 'auto'
      ? (s.lat!.abs() > 48 ? a.HighLatitudeRule.seventhOfTheNight : a.HighLatitudeRule.middleOfTheNight)
      : a.HighLatitudeRule.values.byName(s.highLat);
  p.polarCircleResolution = a.PolarCircleResolution.aqrabBalad;
  p.adjustments = {
    a.Prayer.sunrise: s.adjustment('sunrise'),
    for (final x in Salah.values) a.Prayer.values.byName(x.name): s.adjustment(x.name),
  };
  return p;
}

/// Times of one civil day at the user's location, as instants in [zone].
class DayTimes {
  DayTimes(Settings s, this.day, this.zone) {
    final t = a.PrayerTimes(
        date: DateTime.utc(day.year, day.month, day.day),
        coordinates: a.Coordinates(s.lat!, s.lng!),
        calculationParameters: _params(s, day));
    tz.TZDateTime z(DateTime d) => tz.TZDateTime.from(d, zone);
    sunrise = z(t.sunrise);
    times = {
      Salah.fajr: z(t.fajr),
      Salah.dhuhr: z(t.dhuhr),
      Salah.asr: z(t.asr),
      Salah.maghrib: z(t.maghrib),
      Salah.isha: z(t.isha),
    };
  }
  final DateTime day;
  final tz.Location zone;
  late final tz.TZDateTime sunrise;
  late final Map<Salah, tz.TZDateTime> times;
  tz.TZDateTime operator [](Salah s) => times[s]!;
}

tz.Location zoneOf(Settings s) {
  try {
    return s.zone == null ? tz.local : tz.getLocation(s.zone!);
  } on tz.LocationNotFoundException {
    return tz.local;
  }
}

/// Civil date arithmetic that is immune to daylight saving shifts.
DateTime addDays(DateTime d, int n) => DateTime.utc(d.year, d.month, d.day + n);

class NextPrayer {
  NextPrayer(Settings s, DateTime now) {
    final zone = zoneOf(s);
    final today = tz.TZDateTime.from(now, zone);
    // Yesterday is included because at high latitudes Isha can fall after midnight.
    final all = [
      for (var d = -1; d <= 1; d++)
        for (final e in DayTimes(s, addDays(today, d), zone).times.entries) (e.key, e.value)
    ]..sort((x, y) => x.$2.compareTo(y.$2));
    final next = all.firstWhere((e) => e.$2.isAfter(now));
    prayer = next.$1;
    at = next.$2;
    current = all.lastWhere((e) => !e.$2.isAfter(now)).$1;
  }
  late final Salah prayer, current;
  late final tz.TZDateTime at;
}

/// The next [count] prayers after [now], in order.
List<(Salah, tz.TZDateTime)> upcomingPrayers(Settings s, DateTime now, int count) {
  final zone = zoneOf(s), today = tz.TZDateTime.from(now, zone), out = <(Salah, tz.TZDateTime)>[];
  for (var d = -1; out.length < count; d++) {
    for (final e in DayTimes(s, addDays(today, d), zone).times.entries) {
      if (e.value.isAfter(now)) out.add((e.key, e.value));
    }
  }
  return (out..sort((x, y) => x.$2.compareTo(y.$2))).take(count).toList();
}

HijriCalendar hijri(DateTime d, int adjust) =>
    HijriCalendar.fromDate(DateTime(d.year, d.month, d.day + adjust));

// Qibla ----------------------------------------------------------------------

const kaabaLat = 21.4225241, kaabaLng = 39.8261818;

/// Initial great-circle bearing to the Kaaba, degrees clockwise from true north.
double qiblaBearing(double lat, double lng) => a.Qibla.qibla(a.Coordinates(lat, lng));

/// Haversine distance to the Kaaba in kilometres.
double qiblaDistanceKm(double lat, double lng) {
  double r(double d) => d * pi / 180;
  final h = pow(sin(r(kaabaLat - lat) / 2), 2) +
      cos(r(lat)) * cos(r(kaabaLat)) * pow(sin(r(kaabaLng - lng) / 2), 2);
  return 2 * 6371.0088 * asin(sqrt(h));
}
