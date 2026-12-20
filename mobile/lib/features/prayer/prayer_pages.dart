import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../core/prayer/prayer_times.dart';
import '../../core/settings.dart';
import '../../l10n/l10n.dart';
import '../home/home_page.dart';

String _clock(BuildContext context, DateTime t) =>
    DateFormat(MediaQuery.alwaysUse24HourFormatOf(context) ? 'HH:mm' : 'h:mm a', context.isAr ? 'ar' : 'en').format(t);

class NeedsLocation extends StatelessWidget {
  const NeedsLocation({super.key});
  @override
  Widget build(BuildContext context) => Note(
      context.tr('حدّد موقعك لحساب المواقيت.', 'Set your location to calculate prayer times.'),
      icon: 'location',
      action: context.tr('تحديد الموقع', 'Set location'),
      onAction: () => context.push('/location'));
}

class PrayerTimesPage extends ConsumerStatefulWidget {
  const PrayerTimesPage({super.key});
  @override
  ConsumerState<PrayerTimesPage> createState() => _PrayerTimesPageState();
}

class _PrayerTimesPageState extends ConsumerState<PrayerTimesPage> {
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider), ar = context.isAr;
    final title = context.tr('مواقيت الصلاة', 'Prayer times');
    if (!s.hasLocation) return SubPage(title: title, children: const [NeedsLocation()]);
    final day = addDays(DateTime.now(), _offset), t = DayTimes(s, day, zoneOf(s)), next = NextPrayer(s, DateTime.now());
    Widget row(String icon, String name, DateTime at, {String? note, bool active = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Panel(
            radius: 16,
            gold: active,
            child: Row(children: [
              SIcon(icon),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                if (note != null) Text(note, style: TextStyle(color: context.c.muted, fontSize: 13)),
              ])),
              Text(_clock(context, at),
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: active ? context.c.gold : null)),
            ])));
    return SubPage(
      title: title,
      actions: [
        IconButton(
            tooltip: context.tr('إعدادات الحساب', 'Calculation settings'),
            icon: const SIcon('settings'),
            onPressed: () => context.push('/prayer-settings'))
      ],
      children: [
        Row(children: [
          IconButton(
              tooltip: context.tr('اليوم السابق', 'Previous day'),
              icon: const Icon(Icons.chevron_left),
              onPressed: () => setState(() => _offset--)),
          Expanded(
              child: InkWell(
                  onTap: () => setState(() => _offset = 0),
                  child: Column(children: [
                    Text(DateFormat('EEEE d MMMM y', ar ? 'ar' : 'en').format(day),
                        textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(hijriText(context, day, s.hijriAdjust), style: TextStyle(color: context.c.gold)),
                  ]))),
          IconButton(
              tooltip: context.tr('اليوم التالي', 'Next day'),
              icon: const Icon(Icons.chevron_right),
              onPressed: () => setState(() => _offset++)),
        ]),
        const SizedBox(height: 12),
        for (final p in Salah.values) ...[
          row(prayerIcons[p]!, p.label(ar), t[p],
              active: t[p] == next.at,
              note: context.tr('الإقامة ${_clock(context, t[p].add(Duration(minutes: s.iqama(p))))}',
                  'Iqama ${_clock(context, t[p].add(Duration(minutes: s.iqama(p))))}')),
          if (p == Salah.fajr) row('sunrise', context.tr('الشروق', 'Sunrise'), t.sunrise),
        ],
        RowTile(icon: 'calendar', title: context.tr('جدول الشهر', 'Monthly timetable'), onTap: () => context.push('/prayers-month')),
        RowTile(icon: 'bell', title: context.tr('تنبيهات الصلاة', 'Prayer alerts'), onTap: () => context.push('/prayer-alerts')),
        RowTile(
            icon: 'location',
            title: context.tr('الموقع', 'Location'),
            subtitle: '${ar ? s.placeAr : s.placeEn} · ${zoneOf(s).name}',
            onTap: () => context.push('/location')),
      ],
    );
  }
}

class MonthlyPage extends ConsumerStatefulWidget {
  const MonthlyPage({super.key});
  @override
  ConsumerState<MonthlyPage> createState() => _MonthlyPageState();
}

class _MonthlyPageState extends ConsumerState<MonthlyPage> {
  late DateTime _month = DateTime.utc(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider), ar = context.isAr, title = context.tr('جدول الشهر', 'Monthly timetable');
    if (!s.hasLocation) return SubPage(title: title, children: const [NeedsLocation()]);
    final days = DateTime.utc(_month.year, _month.month + 1, 0).day, now = DateTime.now(), f = DateFormat('HH:mm', 'en');
    Widget cells(List<String> v, {bool head = false, bool today = false}) => Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
            color: head ? SakColors.navy : (today ? context.c.gold.withValues(alpha: .22) : null),
            borderRadius: BorderRadius.circular(8),
            border: head ? null : Border(bottom: BorderSide(color: context.c.border.withValues(alpha: .4)))),
        child: Row(children: [
          for (final x in v)
            Expanded(
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(x,
                        style: TextStyle(
                            fontSize: 13,
                            color: head ? SakColors.brightGold : null,
                            fontWeight: head || today ? FontWeight.w700 : FontWeight.w500)))),
        ]));
    return SubPage(title: title, children: [
      Row(children: [
        IconButton(
            tooltip: context.tr('الشهر السابق', 'Previous month'),
            icon: const Icon(Icons.chevron_left),
            onPressed: () => setState(() => _month = DateTime.utc(_month.year, _month.month - 1))),
        Expanded(
            child: Text(DateFormat('MMMM y', ar ? 'ar' : 'en').format(_month),
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
        IconButton(
            tooltip: context.tr('الشهر التالي', 'Next month'),
            icon: const Icon(Icons.chevron_right),
            onPressed: () => setState(() => _month = DateTime.utc(_month.year, _month.month + 1))),
      ]),
      cells([context.tr('اليوم', 'Day'), Salah.fajr.label(ar), context.tr('الشروق', 'Sunrise'), for (final p in Salah.values.skip(1)) p.label(ar)],
          head: true),
      for (var d = 1; d <= days; d++)
        () {
          final day = DateTime.utc(_month.year, _month.month, d), t = DayTimes(s, day, zoneOf(s));
          return cells(
              ['$d', f.format(t[Salah.fajr]), f.format(t.sunrise), for (final p in Salah.values.skip(1)) f.format(t[p])],
              today: day.year == now.year && day.month == now.month && d == now.day);
        }(),
    ]);
  }
}

/// Minus / value / plus row for small integers.
class StepperTile extends StatelessWidget {
  const StepperTile(
      {super.key, required this.title, this.icon, required this.value, required this.onChanged, this.min = -30, this.max = 30, this.text});
  final String title;
  final String? icon, text;
  final int value, min, max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => RowTile(
      title: title,
      icon: icon,
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(
            tooltip: '$title −', icon: const Icon(Icons.remove), onPressed: value <= min ? null : () => onChanged(value - 1)),
        ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 40),
            child: Text(text ?? '$value',
                textDirection: TextDirection.ltr, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700))),
        IconButton(tooltip: '$title +', icon: const Icon(Icons.add), onPressed: value >= max ? null : () => onChanged(value + 1)),
      ]));
}

class CalculationPage extends ConsumerWidget {
  const CalculationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider), set = ref.read(settingsProvider.notifier).set, ar = context.isAr;
    final rules = {
      'auto': context.tr('تلقائي حسب خط العرض', 'Automatic by latitude'),
      'middleOfTheNight': context.tr('منتصف الليل', 'Middle of the night'),
      'seventhOfTheNight': context.tr('سُبع الليل', 'One seventh of the night'),
      'twilightAngle': context.tr('زاوية الشفق', 'Twilight angle'),
    };
    final names = {for (final e in methods.entries) e.key: ar ? e.value.$1 : e.value.$2};
    return SubPage(title: context.tr('حساب المواقيت', 'Prayer calculation'), children: [
      RowTile(
          icon: 'globe',
          title: context.tr('طريقة الحساب', 'Calculation method'),
          subtitle: names[s.method],
          onTap: () async {
            final v = await choose(context, context.tr('طريقة الحساب', 'Calculation method'), names, s.method);
            if (v != null) set({'method': v});
          }),
      if (s.method == 'custom') ...[
        StepperTile(
            title: context.tr('زاوية الفجر', 'Fajr angle'),
            value: (s.fajrAngle * 2).round(),
            min: 18,
            max: 44,
            text: '${s.fajrAngle}°',
            onChanged: (v) => set({'fajrAngle': v / 2})),
        StepperTile(
            title: context.tr('زاوية العشاء', 'Isha angle'),
            value: (s.ishaAngle * 2).round(),
            min: 18,
            max: 44,
            text: '${s.ishaAngle}°',
            onChanged: (v) => set({'ishaAngle': v / 2})),
        StepperTile(
            title: context.tr('العشاء بعد المغرب (بالدقائق، 0 لاستخدام الزاوية)', 'Isha minutes after Maghrib (0 uses the angle)'),
            value: s.ishaInterval ~/ 5,
            min: 0,
            max: 30,
            text: '${s.ishaInterval}',
            onChanged: (v) => set({'ishaInterval': v * 5})),
      ],
      SwitchTile(
          icon: 'sunset',
          title: context.tr('العصر على المذهب الحنفي', 'Hanafi Asr'),
          subtitle: context.tr('عند الإيقاف يُستخدم رأي الجمهور', 'When off, the standard (majority) time is used'),
          value: s.hanafi,
          onChanged: (v) => set({'hanafi': v})),
      RowTile(
          icon: 'moon',
          title: context.tr('المناطق ذات خطوط العرض العالية', 'High-latitude rule'),
          subtitle: rules[s.highLat],
          onTap: () async {
            final v = await choose(context, context.tr('قاعدة خطوط العرض العالية', 'High-latitude rule'), rules, s.highLat);
            if (v != null) set({'highLat': v});
          }),
      SectionTitle(context.tr('تعديل يدوي بالدقائق', 'Manual adjustment in minutes'), icon: 'clock'),
      for (final (key, label) in [
        ('fajr', Salah.fajr.label(ar)),
        ('sunrise', context.tr('الشروق', 'Sunrise')),
        for (final p in Salah.values.skip(1)) (p.name, p.label(ar)),
      ])
        StepperTile(
            title: label,
            value: s.adjustment(key),
            text: s.adjustment(key) > 0 ? '+${s.adjustment(key)}' : null,
            onChanged: (v) => set({'adj.$key': v})),
      Note(context.tr('اختر الطريقة المعتمدة لدى الجهة الدينية في بلدك، ثم قارن النتيجة بمواقيت مسجدك وعدّلها عند الحاجة.',
          'Choose the method used by your local religious authority, then compare with your mosque and adjust if needed.')),
    ]);
  }
}
