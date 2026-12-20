import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqlite3/common.dart';

import 'open_native.dart' if (dart.library.js_interop) 'open_web.dart';

/// Bump whenever tools/build_content.py produces a new content.db.
const _version = 2;

class Surah {
  Surah(Row r)
      : id = r['id'],
        ar = r['name_ar'],
        en = r['name_en'],
        meaning = r['meaning_en'],
        meccan = r['type'] == 'Meccan',
        ayahs = r['ayahs'],
        page = r['page'];
  final int id, ayahs, page;
  final String ar, en, meaning;
  final bool meccan;
  String name(bool isAr) => isAr ? ar : en;
}

class Ayah {
  Ayah(Row r)
      : id = r['id'],
        surah = r['surah'],
        number = r['ayah'],
        text = r['text'],
        tafsir = r['tafsir'],
        page = r['page'],
        juz = r['juz'],
        quarter = r['quarter'],
        sajda = r['sajda'] == 1;
  final int id, surah, number, page, juz, quarter;
  final String text, tafsir;
  final bool sajda;

  /// Tanzil stores the basmala in front of verse 1 of every surah except 1 and 9.
  /// It is shown as a heading, so only the display string leaves it out.
  bool get hasBasmala => number == 1 && surah != 1 && surah != 9;
  String get body => hasBasmala ? text.split(' ').skip(4).join(' ') : text;
}

class Dhikr {
  Dhikr(Row r)
      : id = r['id'],
        category = r['category'],
        text = r['text'],
        count = r['count'],
        reference = r['reference'];
  final int id, category, count;
  final String text, reference;
}

typedef AdhkarCategory = ({int id, String key, String title});
typedef City = ({String ar, String en, String zone, double lat, double lng});
typedef NameOfAllah = ({int id, String name, String translit, String meaning});

final _marks = RegExp('[\u0610-\u061a\u064b-\u065f\u0670\u06d6-\u06ed\u0640]');

/// Keep identical to norm() in tools/build_content.py.
String normalizeArabic(String s) => s
    .replaceAll(_marks, '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll('ؤ', 'و')
    .replaceAll('ئ', 'ي');

/// Read-only bundled content: Quran, tafsir, adhkar and the names of Allah.
class ContentDb {
  ContentDb(this._db);
  final CommonDatabase _db;

  static Future<ContentDb> open() async => ContentDb(await openBundled('content_v$_version.db', () async {
        final data = await rootBundle.load('assets/data/content.db');
        return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      }));

  late final List<Surah> surahs = _db.select('SELECT * FROM surah ORDER BY id').map(Surah.new).toList();

  List<Ayah> _ayahs(String where, [List<Object?> a = const []]) =>
      _db.select('SELECT * FROM ayah $where', a).map(Ayah.new).toList();
  String _marksFor(Iterable<int> ids) => List.filled(ids.length, '?').join(',');

  /// Last page of each surah, in surah order.
  late final List<int> surahEnds = [for (final r in _db.select('SELECT MAX(page) p FROM ayah GROUP BY surah ORDER BY surah')) r['p'] as int];
  List<Ayah> page(int n) => _ayahs('WHERE page=? ORDER BY id', [n]);
  List<Ayah> byIds(Iterable<int> ids) =>
      ids.isEmpty ? [] : _ayahs('WHERE id IN (${_marksFor(ids)}) ORDER BY id', [...ids]);
  Ayah ayah(int surah, int number) => _ayahs('WHERE surah=? AND ayah=?', [surah, number]).first;
  List<Ayah> juzStarts() => _ayahs('WHERE id IN (SELECT MIN(id) FROM ayah GROUP BY juz) ORDER BY id');
  List<Ayah> hizbStarts() => _ayahs('WHERE id IN (SELECT MIN(id) FROM ayah GROUP BY (quarter-1)/4) ORDER BY id');

  List<Ayah> search(String q) {
    final n = normalizeArabic(q.trim()).replaceAll(RegExp(r'[%_]'), '');
    return n.length < 2 ? [] : _ayahs('WHERE norm LIKE ? ORDER BY id LIMIT 200', ['%$n%']);
  }

  List<AdhkarCategory> categories(String key) => [
        for (final r in _db.select('SELECT * FROM adhkar_category WHERE key=? ORDER BY id', [key]))
          (id: r['id'], key: r['key'], title: r['title'])
      ];
  List<Dhikr> adhkar(int category) =>
      _db.select('SELECT * FROM dhikr WHERE category=? ORDER BY id', [category]).map(Dhikr.new).toList();
  List<Dhikr> adhkarByIds(Iterable<int> ids) => ids.isEmpty
      ? []
      : _db.select('SELECT * FROM dhikr WHERE id IN (${_marksFor(ids)})', [...ids]).map(Dhikr.new).toList();

  List<City> _cities(String tail, List<Object?> a) => [
        for (final r in _db.select('SELECT * FROM city $tail', a))
          (ar: r['name_ar'], en: r['name_en'], zone: r['zone'], lat: r['lat'], lng: r['lng'])
      ];

  List<City> searchCities(String q) =>
      _cities('WHERE norm LIKE ? ORDER BY population DESC LIMIT 40', ['%${normalizeArabic(q.trim()).toLowerCase().replaceAll(RegExp('[%_]'), '')}%']);

  /// Names a GPS fix offline. Null when no listed city is within about 60 km.
  City? nearestCity(double lat, double lng) {
    final k = cos(lat * pi / 180);
    final c = _cities('WHERE lat BETWEEN ?1-1 AND ?1+1 ORDER BY (lat-?1)*(lat-?1)+(lng-?2)*(lng-?2)*?3 LIMIT 1', [lat, lng, k * k]).firstOrNull;
    if (c == null) return null;
    return sqrt(pow(c.lat - lat, 2) + pow((c.lng - lng) * k, 2)) < .55 ? c : null;
  }

  late final List<NameOfAllah> names = [
    for (final r in _db.select('SELECT * FROM name_of_allah ORDER BY id'))
      (id: r['id'], name: r['name'], translit: r['translit'], meaning: r['meaning_en'])
  ];
}

final contentProvider = Provider<ContentDb>((_) => throw UnimplementedError('overridden in main'));
