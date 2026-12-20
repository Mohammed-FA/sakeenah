import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../app/widgets.dart';
import '../../core/db/content_db.dart';
import '../../core/settings.dart';
import '../../l10n/l10n.dart';

enum LocateResult { ok, serviceOff, denied, deniedForever, failed }

/// Asks for permission when needed and stores the fix on this device only.
Future<LocateResult> locate(WidgetRef ref) async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return LocateResult.serviceOff;
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied) return LocateResult.denied;
    if (p == LocationPermission.deniedForever) return LocateResult.deniedForever;
    Position pos;
    try {
      pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 20)));
    } catch (_) {
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) return LocateResult.failed;
      pos = last;
    }
    if (!ref.context.mounted) return LocateResult.failed;
    saveLocation(ref, pos.latitude, pos.longitude, gps: true);
    return LocateResult.ok;
  } catch (_) {
    return LocateResult.failed;
  }
}

/// Keeps prayer times right while travelling. Never asks for permission, and never replaces a place chosen by hand.
Future<void> followLocation(WidgetRef ref) async {
  final s = ref.read(settingsProvider);
  if (!s.gps || !s.hasLocation) return;
  try {
    final p = await Geolocator.checkPermission();
    if (p != LocationPermission.always && p != LocationPermission.whileInUse) return;
    final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 20)));
    // The user may have picked a city while the fix was on its way.
    if (!ref.context.mounted || !ref.read(settingsProvider).gps) return;
    if (Geolocator.distanceBetween(s.lat!, s.lng!, pos.latitude, pos.longitude) > 5000) {
      saveLocation(ref, pos.latitude, pos.longitude, gps: true);
    }
  } catch (_) {
    // No fix now; the saved place stays in use.
  }
}

/// [city] is set only for a manual choice, whose time zone then replaces the device's.
void saveLocation(WidgetRef ref, double lat, double lng, {City? city, bool gps = false}) {
  final near = city ?? ref.read(contentProvider).nearestCity(lat, lng);
  final coords = '${lat.toStringAsFixed(2)}, ${lng.toStringAsFixed(2)}';
  ref.read(settingsProvider.notifier).set(
      {'lat': lat, 'lng': lng, 'gps': gps, 'zone': city?.zone, 'placeAr': near?.ar ?? coords, 'placeEn': near?.en ?? coords});
}

String locateMessage(BuildContext context, LocateResult r) => switch (r) {
      LocateResult.ok => context.tr('تم تحديد موقعك.', 'Your location is set.'),
      LocateResult.serviceOff => context.tr('خدمة الموقع متوقفة في جهازك. شغّلها أو اختر مدينتك.', 'Location services are off. Turn them on or choose your city.'),
      LocateResult.denied => context.tr('لم يُمنح إذن الموقع. يمكنك اختيار مدينتك يدوياً.', 'Location permission was not given. You can choose your city instead.'),
      LocateResult.deniedForever => context.tr('إذن الموقع مرفوض من إعدادات الجهاز. اختر مدينتك أو فعّله من الإعدادات.',
          'Location is blocked in the device settings. Choose your city or enable it there.'),
      LocateResult.failed => context.tr('تعذّر تحديد الموقع الآن. جرّب في مكان مفتوح أو اختر مدينتك.', 'Could not get a location fix. Try outdoors or choose your city.'),
    };

class LocationPage extends ConsumerStatefulWidget {
  const LocationPage({super.key});
  @override
  ConsumerState<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends ConsumerState<LocationPage> {
  String _q = '';
  bool _busy = false;
  LocateResult? _result;

  Future<void> _gps() async {
    setState(() => _busy = true);
    final r = await locate(ref);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _result = r;
    });
    if (r == LocateResult.ok) goBack(context);
  }

  Future<void> _coordinates() async {
    final form = GlobalKey<FormState>(), lat = TextEditingController(), lng = TextEditingController();
    String? Function(String?) range(double max) => (v) {
          final n = double.tryParse((v ?? '').trim());
          return n == null || n.abs() > max ? context.tr('أدخل رقماً بين -${max.round()} و${max.round()}', 'Enter a number from -${max.round()} to ${max.round()}') : null;
        };
    const kb = TextInputType.numberWithOptions(decimal: true, signed: true);
    final ok = await showDialog<bool>(
        context: context,
        builder: (x) => AlertDialog(
                title: Text(x.tr('إدخال الإحداثيات', 'Enter coordinates')),
                content: Form(
                    key: form,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      TextFormField(
                          controller: lat,
                          keyboardType: kb,
                          textDirection: TextDirection.ltr,
                          validator: range(90),
                          decoration: InputDecoration(labelText: x.tr('خط العرض', 'Latitude'), hintText: '30.0444')),
                      const SizedBox(height: 12),
                      TextFormField(
                          controller: lng,
                          keyboardType: kb,
                          textDirection: TextDirection.ltr,
                          validator: range(180),
                          decoration: InputDecoration(labelText: x.tr('خط الطول', 'Longitude'), hintText: '31.2357')),
                    ])),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(x), child: Text(x.tr('إلغاء', 'Cancel'))),
                  TextButton(
                      onPressed: () {
                        if (form.currentState!.validate()) Navigator.pop(x, true);
                      },
                      child: Text(x.tr('حفظ', 'Save'))),
                ]));
    if (ok != true || !mounted) return;
    saveLocation(ref, double.parse(lat.text.trim()), double.parse(lng.text.trim()));
    goBack(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider), cities = ref.watch(contentProvider).searchCities(_q);
    return SubPage(title: context.tr('الموقع', 'Location'), children: [
      GoldButton(_busy ? context.tr('جارٍ تحديد الموقع…', 'Locating…') : context.tr('استخدام موقعي الحالي', 'Use my current location'),
          icon: 'location', onPressed: _busy ? null : _gps),
      const SizedBox(height: 12),
      if (_result != null && _result != LocateResult.ok)
        Note(locateMessage(context, _result!),
            icon: 'location',
            action: _result == LocateResult.deniedForever || _result == LocateResult.serviceOff ? context.tr('فتح الإعدادات', 'Open settings') : null,
            onAction: () => _result == LocateResult.serviceOff ? Geolocator.openLocationSettings() : Geolocator.openAppSettings()),
      if (s.hasLocation)
        RowTile(
            icon: 'check',
            title: context.isAr ? s.placeAr : s.placeEn,
            subtitle: '${s.lat!.toStringAsFixed(3)}, ${s.lng!.toStringAsFixed(3)}'),
      RowTile(icon: 'globe', title: context.tr('إدخال الإحداثيات يدوياً', 'Enter coordinates manually'), onTap: _coordinates),
      SectionTitle(context.tr('أو اختر مدينتك', 'Or choose your city'), icon: 'search'),
      TextField(
          onChanged: (v) => setState(() => _q = v),
          decoration: InputDecoration(
              hintText: context.tr('ابحث بالعربية أو الإنجليزية', 'Search in Arabic or English'),
              prefixIcon: const Padding(padding: EdgeInsets.all(12), child: SIcon('search')))),
      const SizedBox(height: 10),
      for (final c in cities)
        RowTile(
            title: context.isAr ? c.ar : c.en,
            subtitle: c.zone.replaceAll('_', ' '),
            onTap: () {
              saveLocation(ref, c.lat, c.lng, city: c);
              goBack(context);
            }),
      if (cities.isEmpty) EmptyState(context.tr('لم نجد هذه المدينة. جرّب أقرب مدينة كبيرة.', 'City not found. Try the nearest large city.'), icon: 'search'),
    ]);
  }
}
