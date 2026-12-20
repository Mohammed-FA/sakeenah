import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../core/native.dart';
import '../../core/prayer/prayer_times.dart';
import '../../core/settings.dart';
import '../../l10n/l10n.dart';

final headingProvider = StreamProvider.autoDispose<Heading>((ref) {
  final s = ref.watch(settingsProvider.select((s) => (s.lat, s.lng)));
  if (Native.compassNeedsTap) return const Stream.empty();
  return Native.compass(s.$1 ?? 0, s.$2 ?? 0);
});

String compassPoint(BuildContext context, double deg) {
  final i = ((deg + 22.5) % 360) ~/ 45;
  return context.isAr
      ? const ['شمال', 'شمال شرق', 'شرق', 'جنوب شرق', 'جنوب', 'جنوب غرب', 'غرب', 'شمال غرب'][i]
      : const ['North', 'North-east', 'East', 'South-east', 'South', 'South-west', 'West', 'North-west'][i];
}

/// Signed turn from [from] to [to], in -180…180; positive means clockwise.
double turn(double from, double to) => (to - from + 540) % 360 - 180;

class QiblaPage extends ConsumerStatefulWidget {
  const QiblaPage({super.key});
  @override
  ConsumerState<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends ConsumerState<QiblaPage> {
  bool _aligned = false;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    // The shell keeps this page alive; the sensor runs only while the tab is visible.
    final visible = TickerMode.valuesOf(context).enabled && s.hasLocation;
    final h = visible ? ref.watch(headingProvider) : const AsyncValue<Heading>.loading();
    final bearing = s.hasLocation ? qiblaBearing(s.lat!, s.lng!) : 0.0, heading = h.value;
    final off = heading == null ? null : turn(heading.degrees, bearing);
    final aligned = off != null && off.abs() <= 3;
    if (aligned && !_aligned) HapticFeedback.mediumImpact();
    _aligned = aligned;

    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        PhotoHeader(
            image: 'kaaba',
            height: 210,
            title: context.tr('تحديد القبلة', 'Qibla direction'),
            slogan: false,
            start: CircleAction('location', label: context.tr('الموقع', 'Location'), onTap: () => context.push('/location')),
            end: CircleAction('info', label: context.tr('تفاصيل القبلة', 'Qibla details'), onTap: () => context.push('/qibla-details'))),
        Padding(
          padding: pagePadding(context),
          child: !s.hasLocation
              ? Note(context.tr('نحتاج إلى موقعك لحساب اتجاه القبلة.', 'Your location is needed to calculate the Qibla.'),
                  icon: 'location', action: context.tr('تحديد الموقع', 'Set location'), onAction: () => context.push('/location'))
              : Column(children: [
                  Center(
                      child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 340),
                          child: CompassDial(heading: heading?.degrees ?? 0, qibla: bearing, aligned: aligned))),
                  const SizedBox(height: 14),
                  Text('${bearing.round()}° ${compassPoint(context, bearing)}',
                      style: TextStyle(color: context.c.gold, fontSize: 26, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                      switch (off) {
                        null => h.hasError
                            ? context.tr('هذا الجهاز لا يحتوي على بوصلة. وجّه نفسك إلى ${bearing.round()}° من الشمال الحقيقي باتجاه عقارب الساعة.',
                                'This device has no compass. Face ${bearing.round()}° clockwise from true north.')
                            : Native.compassNeedsTap
                                ? context.tr('شغّل البوصلة ليدور المؤشر مع هاتفك.', 'Turn on the compass so the dial follows your phone.')
                                : context.tr('جارٍ قراءة البوصلة…', 'Reading the compass…'),
                        _ when aligned => context.tr('أنت باتجاه القبلة', 'You are facing the Qibla'),
                        > 0 => context.tr('استدر ${off.abs().round()}° إلى اليمين', 'Turn ${off.abs().round()}° to the right'),
                        _ => context.tr('استدر ${off.abs().round()}° إلى اليسار', 'Turn ${off.abs().round()}° to the left'),
                      },
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 16),
                  if (Native.compassNeedsTap)
                    Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: GoldButton(context.tr('تشغيل البوصلة', 'Turn on the compass'), icon: 'compass', onPressed: () async {
                          final ok = await Native.allowCompass();
                          if (!context.mounted) return;
                          if (!ok) {
                            toast(context, context.tr('لم يُسمح بالبوصلة. أغلق التطبيق وافتحه ثم حاول مجدداً.', 'The compass was not allowed. Close the app, open it and try again.'));
                          }
                          ref.invalidate(headingProvider);
                          setState(() {});
                        })),
                  if (heading != null)
                    RowTile(
                        icon: 'compass',
                        title: context.tr('دقة البوصلة', 'Compass accuracy'),
                        value: accuracyText(context, heading.accuracy),
                        onTap: () => context.push('/calibration')),
                  RowTile(
                      icon: 'location',
                      title: context.tr('موقعي الحالي', 'My location'),
                      subtitle: context.isAr ? s.placeAr : s.placeEn,
                      onTap: () => context.push('/location')),
                ]),
        ),
      ]),
    );
  }
}

String accuracyText(BuildContext context, int a) => switch (a) {
      3 => context.tr('عالية', 'High'),
      2 => context.tr('متوسطة', 'Medium'),
      1 => context.tr('منخفضة، عاير البوصلة', 'Low, please calibrate'),
      _ => context.tr('غير موثوقة، عاير البوصلة', 'Unreliable, please calibrate'),
    };

class CompassDial extends StatelessWidget {
  const CompassDial({super.key, required this.heading, required this.qibla, required this.aligned});
  final double heading, qibla;
  final bool aligned;

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 1,
        child: Stack(alignment: Alignment.center, children: [
          Positioned.fill(
              child: CustomPaint(
                  painter: _DialPainter(heading, qibla, aligned, context.c, context.isAr ? const ['ش', 'ق', 'ج', 'غ'] : const ['N', 'E', 'S', 'W']))),
          FractionallySizedBox(
              widthFactor: .34,
              child: AspectRatio(
                  aspectRatio: 1,
                  child: DecoratedBox(
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: context.c.gold, width: 2),
                          image: const DecorationImage(image: AssetImage('assets/images/kaaba_close.webp'), fit: BoxFit.cover))))),
        ]),
      );
}

class _DialPainter extends CustomPainter {
  _DialPainter(this.heading, this.qibla, this.aligned, this.c, this.letters);
  final double heading, qibla;
  final bool aligned;
  final SakColors c;
  final List<String> letters;

  @override
  void paint(Canvas canvas, Size s) {
    final o = s.center(Offset.zero), r = s.width / 2 * .94, rect = Rect.fromCircle(center: o, radius: r);
    canvas.drawCircle(o, r, Paint()..shader = RadialGradient(colors: [c.raised, c.surface]).createShader(rect));
    canvas.drawCircle(
        o,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * .045
          ..shader = SakColors.goldGradient.createShader(rect));
    Offset at(double deg, double k) {
      final a = (deg - heading - 90) * pi / 180;
      return o + Offset(cos(a), sin(a)) * r * k;
    }

    for (var d = 0; d < 360; d += 5) {
      canvas.drawLine(
          at(d.toDouble(), .92),
          at(d.toDouble(), d % 30 == 0 ? .84 : .88),
          Paint()
            ..color = d % 30 == 0 ? c.gold : c.muted.withValues(alpha: .5)
            ..strokeWidth = d % 30 == 0 ? 2 : 1);
    }
    for (var i = 0; i < 4; i++) {
      final t = TextPainter(
          text: TextSpan(
              text: letters[i],
              style: TextStyle(fontFamily: 'Tajawal', fontSize: r * .13, fontWeight: FontWeight.w700, color: i == 0 ? c.gold : c.text)),
          textDirection: TextDirection.rtl)
        ..layout();
      t.paint(canvas, at(i * 90, .72) - Offset(t.width / 2, t.height / 2));
    }
    // Qibla arrow.
    final tip = at(qibla, .82), side = (qibla - heading) * pi / 180, n = Offset(cos(side), sin(side)) * r * .085;
    final base = at(qibla, .4);
    final arrow = Path()..moveTo(tip.dx, tip.dy)..lineTo((base + n).dx, (base + n).dy)..lineTo((base - n).dx, (base - n).dy)..close();
    canvas.drawPath(arrow, Paint()..shader = aligned ? null : SakColors.goldGradient.createShader(rect)..color = const Color(0xFF3FBF7F));
    // Fixed marker: the top of the phone.
    final top = o - Offset(0, r * 1.0);
    canvas.drawPath(
        Path()..moveTo(top.dx, top.dy + r * .09)..lineTo(top.dx - r * .05, top.dy - r * .03)..lineTo(top.dx + r * .05, top.dy - r * .03)..close(),
        Paint()..color = c.text);
  }

  @override
  bool shouldRepaint(_DialPainter o) => o.heading != heading || o.qibla != qibla || o.aligned != aligned || o.c != c;
}

class QiblaDetailsPage extends ConsumerWidget {
  const QiblaDetailsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    if (!s.hasLocation) {
      return SubPage(title: context.tr('تفاصيل القبلة', 'Qibla details'), children: [
        Note(context.tr('حدّد موقعك أولاً.', 'Set your location first.'),
            icon: 'location', action: context.tr('تحديد الموقع', 'Set location'), onAction: () => context.push('/location'))
      ]);
    }
    final b = qiblaBearing(s.lat!, s.lng!), h = ref.watch(headingProvider);
    return SubPage(title: context.tr('تفاصيل القبلة', 'Qibla details'), children: [
      ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.asset('assets/images/kaaba_night.webp', height: 170, fit: BoxFit.cover, excludeFromSemantics: true)),
      const SizedBox(height: 14),
      RowTile(
          icon: 'compass',
          title: context.tr('الاتجاه من الشمال الحقيقي', 'Bearing from true north'),
          value: '${b.toStringAsFixed(1)}° ${compassPoint(context, b)}'),
      RowTile(
          icon: 'kaaba',
          title: context.tr('المسافة إلى الكعبة المشرفة', 'Distance to the Kaaba'),
          value: '${NumberFormat.decimalPattern('en').format(qiblaDistanceKm(s.lat!, s.lng!).round())} ${context.tr('كم', 'km')}'),
      RowTile(
          icon: 'location',
          title: context.tr('الموقع', 'Location'),
          subtitle: context.isAr ? s.placeAr : s.placeEn,
          value: '${s.lat!.toStringAsFixed(3)}, ${s.lng!.toStringAsFixed(3)}'),
      if (h.value case final v?) ...[
        RowTile(icon: 'sun', title: context.tr('اتجاه الجهاز الآن', 'Device heading now'), value: '${v.degrees.round()}°'),
        RowTile(
            icon: 'globe',
            title: context.tr('مرجع البوصلة', 'Compass reference'),
            value: v.trueNorth ? context.tr('الشمال الحقيقي', 'True north') : context.tr('الشمال المغناطيسي', 'Magnetic north')),
        RowTile(icon: 'check', title: context.tr('دقة المستشعر', 'Sensor accuracy'), value: accuracyText(context, v.accuracy)),
      ] else if (h.hasError)
        Note(context.tr('لا توجد بوصلة في هذا الجهاز. استخدم الدرجة أعلاه مع بوصلة خارجية أو خريطة يكون الشمال أعلاها.',
            'This device has no compass. Use the bearing above with a separate compass or a north-up map.')),
      Note(context.tr('يُحسب الاتجاه على أقصر مسار فوق سطح الأرض (الدائرة العظمى) من إحداثياتك إلى الكعبة المشرفة.',
          'The direction follows the shortest path over the Earth (great circle) from your coordinates to the Kaaba.')),
    ]);
  }
}

class CalibrationPage extends ConsumerWidget {
  const CalibrationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final h = ref.watch(headingProvider), c = context.c;
    final steps = context.isAr
        ? ['ابتعد عن المعادن والمغناطيس والسماعات وأغطية الهاتف المغناطيسية.', 'أمسك الهاتف وحرّكه في الهواء على شكل الرقم 8 عدة مرات.', 'أدر الهاتف ببطء حول محاوره الثلاثة حتى ترتفع الدقة.', 'ضع الهاتف أفقياً عند قراءة اتجاه القبلة.']
        : ['Move away from metal, magnets, speakers and magnetic phone cases.', 'Wave the phone in the air in a figure 8 several times.', 'Slowly rotate it around all three axes until accuracy improves.', 'Hold the phone flat when you read the Qibla.'];
    return SubPage(title: context.tr('معايرة البوصلة', 'Compass calibration'), children: [
      Panel(
          gold: true,
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            SizedBox(height: 120, width: double.infinity, child: CustomPaint(painter: _EightPainter(c.gold))),
            const SizedBox(height: 16),
            Text(
                h.hasError
                    ? context.tr('لا توجد بوصلة في هذا الجهاز', 'This device has no compass')
                    : h.value == null
                        ? context.tr('جارٍ قراءة البوصلة…', 'Reading the compass…')
                        : accuracyText(context, h.value!.accuracy),
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: c.gold)),
            const SizedBox(height: 10),
            LinearProgressIndicator(value: (h.value?.accuracy ?? 0) / 3, minHeight: 8, borderRadius: BorderRadius.circular(8)),
          ])),
      const SizedBox(height: 14),
      for (final (i, t) in steps.indexed)
        RowTile(
            leading: CircleAvatar(
                backgroundColor: c.gold.withValues(alpha: .2), child: Text('${i + 1}', style: TextStyle(color: c.gold, fontWeight: FontWeight.w700))),
            title: t),
    ]);
  }
}

class _EightPainter extends CustomPainter {
  const _EightPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size s) {
    final p = Path(), o = s.center(Offset.zero), a = min(s.width / 2, s.height) * .9;
    for (var i = 0; i <= 100; i++) {
      final t = i / 100 * 2 * pi, pt = o + Offset(a * sin(t), a * .5 * sin(2 * t));
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    canvas.drawPath(
        p,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4);
  }

  @override
  bool shouldRepaint(_EightPainter old) => old.color != color;
}
