import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../core/prayer/prayer_times.dart';
import '../../core/settings.dart';
import '../../l10n/l10n.dart';
import '../home/home_page.dart' show hijriText;
import '../prayer/prayer_pages.dart' show StepperTile;

/// (month, day) → name
const _events = {
  (1, 1): ('رأس السنة الهجرية', 'Islamic new year'),
  (1, 10): ('يوم عاشوراء', 'Day of Ashura'),
  (9, 1): ('أول رمضان', 'First day of Ramadan'),
  (10, 1): ('عيد الفطر', 'Eid al-Fitr'),
  (12, 9): ('يوم عرفة', 'Day of Arafah'),
  (12, 10): ('عيد الأضحى', 'Eid al-Adha'),
};

class HijriPage extends ConsumerStatefulWidget {
  const HijriPage({super.key});
  @override
  ConsumerState<HijriPage> createState() => _HijriPageState();
}

class _HijriPageState extends ConsumerState<HijriPage> {
  int? _y, _m;

  void _move(int d) => setState(() {
        final i = _y! * 12 + _m! - 1 + d;
        // The Umm al-Qura tables cover 1356 to 1500.
        if (i < 1356 * 12 || i >= 1500 * 12) return;
        _y = i ~/ 12;
        _m = i % 12 + 1;
      });

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider), now = DateTime.now(), today = hijri(now, s.hijriAdjust), ar = context.isAr, c = context.c;
    _y ??= today.hYear;
    _m ??= today.hMonth;
    final y = _y!, m = _m!, cal = HijriCalendar(), len = cal.getDaysInMonth(y, m);
    DateTime greg(int day) => addDays(cal.hijriToGregorian(y, m, day), -s.hijriAdjust);
    final lead = greg(1).weekday % 7; // weeks start on Sunday
    final f = DateFormat('d MMMM', ar ? 'ar' : 'en');
    final events = {for (final e in _events.entries) if (e.key.$1 == m) e.key.$2: ar ? e.value.$1 : e.value.$2};
    return SubPage(title: context.tr('التقويم الهجري', 'Hijri calendar'), children: [
      Panel(
          gold: true,
          child: Column(children: [
            Text(hijriText(context, now, s.hijriAdjust), style: TextStyle(color: c.gold, fontSize: 24, fontWeight: FontWeight.w700)),
            Text(DateFormat('EEEE d MMMM y', ar ? 'ar' : 'en').format(now), style: TextStyle(color: c.muted)),
          ])),
      const SizedBox(height: 12),
      Row(children: [
        IconButton(tooltip: context.tr('الشهر السابق', 'Previous month'), icon: const Icon(Icons.chevron_left), onPressed: () => _move(-1)),
        Expanded(
            child: Column(children: [
          Text('${(ar ? hijriMonthsAr : hijriMonthsEn)[m - 1]} $y', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
          Text('${f.format(greg(1))} - ${DateFormat('d MMMM y', ar ? 'ar' : 'en').format(greg(len))}', style: TextStyle(color: c.muted, fontSize: 13)),
        ])),
        IconButton(tooltip: context.tr('الشهر التالي', 'Next month'), icon: const Icon(Icons.chevron_right), onPressed: () => _move(1)),
      ]),
      const SizedBox(height: 8),
      MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Column(children: [
          Row(children: [
            for (final d in ar ? const ['ح', 'ن', 'ث', 'ر', 'خ', 'ج', 'س'] : const ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
              Expanded(child: Center(child: Text(d, style: TextStyle(color: c.gold, fontWeight: FontWeight.w700)))),
          ]),
          for (var w = 0; w * 7 < lead + len; w++)
            Row(children: [
              for (var i = 0; i < 7; i++)
                Expanded(child: () {
                  final d = w * 7 + i - lead + 1;
                  if (d < 1 || d > len) return const SizedBox(height: 54);
                  final isToday = d == today.hDay && m == today.hMonth && y == today.hYear;
                  final white = d >= 13 && d <= 15 && m != 12;
                  return Container(
                      height: 50,
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: isToday ? SakColors.goldGradient : null,
                          color: isToday ? null : (white ? c.raised : c.surface),
                          border: Border.all(color: events.containsKey(d) ? c.gold : c.border.withValues(alpha: .5))),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('$d', style: TextStyle(height: 1.2, fontWeight: FontWeight.w700, color: isToday ? SakColors.ink : null)),
                        Text('${greg(d).day}', style: TextStyle(height: 1.1, fontSize: 11, color: isToday ? SakColors.ink : c.muted)),
                      ]));
                }()),
            ]),
        ]),
      ),
      const SizedBox(height: 10),
      for (final e in events.entries)
        RowTile(icon: 'star', title: e.value, subtitle: '${e.key} ${(ar ? hijriMonthsAr : hijriMonthsEn)[m - 1]} · ${f.format(greg(e.key))}'),
      StepperTile(
          icon: 'moon',
          title: context.tr('تعديل حسب رؤية الهلال (أيام)', 'Moon sighting adjustment (days)'),
          value: s.hijriAdjust,
          min: -2,
          max: 2,
          onChanged: (v) => ref.read(settingsProvider.notifier).set({'hijriAdjust': v})),
      Note(context.tr('التقويم محسوب وفق أم القرى، وقد يختلف يوماً عن الرؤية المعلنة في بلدك. الأيام المظللة هي الأيام البيض.',
          'The calendar follows Umm al-Qura and may differ by a day from the sighting announced in your country. Shaded days are the White Days.')),
    ]);
  }
}
