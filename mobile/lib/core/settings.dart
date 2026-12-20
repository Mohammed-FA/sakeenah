import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The five prayers that have an adhan. Sunrise is shown but never notified.
enum Salah {
  fajr('الفجر', 'Fajr'),
  dhuhr('الظهر', 'Dhuhr'),
  asr('العصر', 'Asr'),
  maghrib('المغرب', 'Maghrib'),
  isha('العشاء', 'Isha');

  const Salah(this.ar, this.en);
  final String ar, en;
  String label(bool isAr) => isAr ? ar : en;
}

enum PrayerAlert { before, adhan, iqama }

/// Immutable user settings: a string-keyed JSON map with typed getters and defaults.
class Settings {
  const Settings([this.raw = const {}]);
  final Map<String, dynamic> raw;

  T _g<T>(String k, T d) => raw[k] is T ? raw[k] as T : d;
  double? _d(String k) => (raw[k] as num?)?.toDouble();

  bool get onboarded => _g('onboarded', false);
  String get lang => _g('lang', 'ar');
  ThemeMode get themeMode => ThemeMode.values.byName(_g('theme', 'system'));

  // Location
  double? get lat => _d('lat');
  double? get lng => _d('lng');
  bool get hasLocation => lat != null && lng != null;
  String get placeAr => _g('placeAr', '');
  String get placeEn => _g('placeEn', '');
  /// The place came from the device, so it follows the user.
  bool get gps => _g('gps', false);
  /// IANA zone of a manually selected city; null means the device zone.
  String? get zone => raw['zone'] as String?;

  // Prayer calculation
  String get method => _g('method', 'egyptian');
  bool get hanafi => _g('hanafi', false);
  String get highLat => _g('highLat', 'auto');
  double get fajrAngle => _d('fajrAngle') ?? 18;
  double get ishaAngle => _d('ishaAngle') ?? 17;
  int get ishaInterval => _g('ishaInterval', 0);
  /// [name] is a Salah name or 'sunrise'.
  int adjustment(String name) => _g('adj.$name', 0);
  int get hijriAdjust => _g('hijriAdjust', 0);

  // Prayer notifications
  bool get prayerAlerts => _g('prayerAlerts', true);
  bool prayerOn(Salah s) => _g('on.${s.name}', true);
  bool alertOn(PrayerAlert a) => _g('alert.${a.name}', true);
  int get minutesBefore => _g('minutesBefore', 10);
  int iqama(Salah s) => _g('iqama.${s.name}', const {Salah.fajr: 20, Salah.maghrib: 7}[s] ?? 15);
  String get adhanSound => _g('adhanSound', 'adhan_1');
  String get alertSound => _g('alertSound', 'chime');
  bool get vibrate => _g('vibrate', true);
  /// Android: a silent notification counting down to the next prayer, also on the lock screen.
  bool get countdown => _g('countdown', true);

  // Automatic silent mode (Android). Off until the user grants policy access.
  bool get silentOn => _g('silentOn', false);
  int get silentMinutes => _g('silentMinutes', 20);

  // General reminders: null means "follow the administrator default".
  bool get reminders => _g('reminders', true);
  int? get reminderInterval => raw['reminderInterval'] as int?;
  int? get quietStart => raw['quietStart'] as int?;
  int? get quietEnd => raw['quietEnd'] as int?;
  bool get reminderSound => _g('reminderSound', true);
  List<String> get mutedCategories => List<String>.from(raw['mutedCategories'] ?? const []);
  bool get pushOn => _g('pushOn', true);
  bool get unregistered => _g('unregistered', false);

  // Quran
  double get quranSize => _d('quranSize') ?? 26;
  String get reciter => _g('reciter', 'mishary-alafasy/r1');
  bool get mushafNight => _g('mushafNight', false);
  int get lastSurah => _g('lastSurah', 0);
  int get lastAyah => _g('lastAyah', 1);

  Settings copyWith(Map<String, dynamic> changes) =>
      Settings({...raw, ...changes}..removeWhere((_, v) => v == null));
}

final prefsProvider = Provider<SharedPreferences>((_) => throw UnimplementedError('overridden in main'));

class SettingsNotifier extends Notifier<Settings> {
  static const _key = 'settings';

  @override
  Settings build() {
    final s = ref.read(prefsProvider).getString(_key);
    try {
      return Settings(s == null ? {} : Map<String, dynamic>.from(jsonDecode(s)));
    } on FormatException {
      return const Settings();
    }
  }

  /// A null value resets the key to its default.
  void set(Map<String, dynamic> changes) {
    state = state.copyWith(changes);
    ref.read(prefsProvider).setString(_key, jsonEncode(state.raw));
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, Settings>(SettingsNotifier.new);
