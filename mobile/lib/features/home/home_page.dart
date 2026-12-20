import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../core/db/content_db.dart';
import '../../core/db/user_db.dart';
import '../../core/notify/alerts.dart';
import '../../core/prayer/prayer_times.dart';
import '../../core/settings.dart';
import '../../core/sync/sync_service.dart';
import '../../l10n/l10n.dart';

const prayerIcons = {
  Salah.fajr: 'sunrise',
  Salah.dhuhr: 'sun',
  Salah.asr: 'sunset',
  Salah.maghrib: 'sunset',
  Salah.isha: 'moon',
};

String hijriText(BuildContext context, DateTime d, int adjust) {
  final h = hijri(d, adjust);
  return context.isAr
      ? '${h.hDay} ${hijriMonthsAr[h.hMonth - 1]} ${h.hYear} هـ'
      : '${h.hDay} ${hijriMonthsEn[h.hMonth - 1]} ${h.hYear} AH';
}

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final pad = pagePadding(context, top: 0);
    final allowed = ref.watch(notificationsAllowedProvider).value ?? true;
    final unread = ref.watch(inboxProvider).value?.any((m) => !m.read && m.at.isBefore(DateTime.now())) ?? false;
    final offline = ref.watch(syncProvider) == SyncState.offline;
    const gap = SizedBox(height: 14);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => ref.read(syncProvider.notifier).sync(force: true),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            PhotoHeader(
              image: context.isDark ? 'mosque_night' : 'madinah_sunset',
              alignment: context.isDark ? Alignment.bottomCenter : const Alignment(0, .5),
              start: CircleAction(
                'settings',
                label: context.tr('الإعدادات', 'Settings'),
                onTap: () => context.push('/settings'),
              ),
              end: CircleAction(
                'bell',
                label: context.tr('الإشعارات', 'Notifications'),
                dot: unread,
                onTap: () => context.push('/inbox'),
              ),
            ),
            Padding(
              padding: pad,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _DateBar(s),
                  gap,
                  if (!allowed && !kIsWeb)
                    Note(
                      context.tr(
                        'الإشعارات متوقفة، لذلك لن تصلك تنبيهات الصلاة والتذكيرات.',
                        'Notifications are off, so prayer alerts and reminders will not reach you.',
                      ),
                      icon: 'silent',
                      action: context.tr('فتح الإعدادات', 'Open settings'),
                      onAction: () => ref.read(alertsProvider).openSettings(),
                    ),
                  if (s.hasLocation) ...[
                    _NextCard(s),
                    gap,
                    _Today(s),
                  ] else
                    Note(
                      context.tr(
                        'حدّد موقعك لحساب مواقيت الصلاة واتجاه القبلة.',
                        'Set your location to calculate prayer times and the Qibla.',
                      ),
                      icon: 'location',
                      action: context.tr('تحديد الموقع', 'Set location'),
                      onAction: () => context.push('/location'),
                    ),
                  gap,
                  const _Shortcuts(),
                  gap,
                  const _DailyReminder(),
                  if (s.lastSurah > 0) ...[gap, _LastReading(s)],
                  if (offline) ...[
                    gap,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SIcon('wifi-off', size: 18, color: context.c.muted),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            context.tr(
                              'تعمل الآن بدون اتصال، وكل المحتوى الأساسي متاح.',
                              'Working offline. All essential content is available.',
                            ),
                            style: TextStyle(color: context.c.muted, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateBar extends StatelessWidget {
  const _DateBar(this.s);
  final Settings s;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now(), lang = context.isAr ? 'ar' : 'en';
    final place = context.isAr ? s.placeAr : s.placeEn;
    Widget cell(String icon, String text, VoidCallback onTap) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SIcon(icon, color: SakColors.brightGold, size: 22),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(color: SakColors.ivory, fontSize: 14, height: 1.35, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
    final hijriCell = cell('moon', hijriText(context, now, s.hijriAdjust), () => context.push('/hijri'));
    final dateCell = cell(
      'calendar',
      DateFormat('EEEE d MMMM y', lang).format(now),
      () => context.push('/prayers-month'),
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        color: SakColors.navy,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0x99F4C66D)),
      ),
      child: Column(
        children: [
          // Side by side, each date needs about 190 logical pixels; below that each gets its own line instead of wrapping.
          LayoutBuilder(
            builder: (context, c) => c.maxWidth < MediaQuery.textScalerOf(context).scale(380)
                ? Column(
                    children: [
                      hijriCell,
                      Container(
                        height: 1,
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        color: const Color(0x33F4C66D),
                      ),
                      dateCell,
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: hijriCell),
                      Container(width: 1, height: 32, color: const Color(0x66F4C66D)),
                      Expanded(child: dateCell),
                    ],
                  ),
          ),
          if (place.isNotEmpty)
            InkWell(
              onTap: () => context.push('/location'),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SIcon('location', size: 16, color: SakColors.brightGold),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(place, style: const TextStyle(color: SakColors.ivory, fontSize: 13)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Rebuilds once per second, and only itself.
class Ticker1s extends StatefulWidget {
  const Ticker1s({super.key, required this.builder});
  final Widget Function(BuildContext, DateTime now) builder;
  @override
  State<Ticker1s> createState() => _Ticker1sState();
}

class _Ticker1sState extends State<Ticker1s> {
  late final Timer _t = Timer.periodic(const Duration(seconds: 1), (_) {
    if (TickerMode.valuesOf(context).enabled) setState(() {});
  });
  @override
  void initState() {
    super.initState();
    _t;
  }

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, DateTime.now());
}

class _NextCard extends StatefulWidget {
  const _NextCard(this.s);
  final Settings s;
  @override
  State<_NextCard> createState() => _NextCardState();
}

class _NextCardState extends State<_NextCard> {
  late NextPrayer _next = NextPrayer(widget.s, DateTime.now());
  @override
  void didUpdateWidget(_NextCard old) {
    super.didUpdateWidget(old);
    if (old.s != widget.s) _next = NextPrayer(widget.s, DateTime.now());
  }

  @override
  Widget build(BuildContext context) => Panel(
    gold: true,
    radius: 26,
    onTap: () => context.push('/prayers'),
    child: Ticker1s(
      builder: (context, now) {
        if (!_next.at.isAfter(now)) _next = NextPrayer(widget.s, now);
        final left = _next.at.difference(now);
        final parts = [
          left.inHours,
          left.inMinutes % 60,
          left.inSeconds % 60,
        ].map((n) => n.toString().padLeft(2, '0')).toList();
        final units = [context.tr('ساعة', 'hr'), context.tr('دقيقة', 'min'), context.tr('ثانية', 'sec')];
        return Row(
          children: [
            Expanded(
              flex: 3,
              child: MergeSemantics(
                child: Column(
                  children: [
                    Text(
                      context.tr('الصلاة القادمة', 'Next prayer'),
                      style: TextStyle(color: context.c.gold, fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      _next.prayer.label(context.isAr),
                      style: TextStyle(color: context.c.gold, fontSize: 36, height: 1.3, fontWeight: FontWeight.w700),
                    ),
                    FittedBox(
                      // Hours stay on the left in both languages, as on a clock.
                      child: Row(
                        textDirection: TextDirection.ltr,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < 3; i++) ...[
                            if (i > 0)
                              const Text(
                                ' : ',
                                style: TextStyle(fontSize: 28, height: 1.2, fontWeight: FontWeight.w700),
                              ),
                            Column(
                              children: [
                                Text(
                                  parts[i],
                                  style: const TextStyle(
                                    fontSize: 30,
                                    height: 1.2,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                                Text(units[i], style: TextStyle(color: context.c.muted, fontSize: 12)),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Expanded(
              flex: 2,
              child: AspectRatio(aspectRatio: 1.05, child: CustomPaint(painter: ArchPainter())),
            ),
          ],
        );
      },
    ),
  );
}

/// Glowing mihrab with a mosque silhouette.
class ArchPainter extends CustomPainter {
  const ArchPainter();

  Path _arch(Size s, double inset) {
    final l = inset, r = s.width - inset, b = s.height * .92, t = inset, m = s.width / 2;
    return Path()
      ..moveTo(l, b)
      ..lineTo(l, s.height * .55)
      ..cubicTo(l, s.height * .34, m * .72, s.height * .32, m, t)
      ..cubicTo(m * 1.28, s.height * .32, r, s.height * .34, r, s.height * .55)
      ..lineTo(r, b)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size s) {
    final rect = Offset.zero & s;
    canvas.drawPath(_arch(s, 0), Paint()..shader = SakColors.goldGradient.createShader(rect));
    final inner = _arch(s, s.width * .07);
    canvas.drawPath(
      inner,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, .3),
          radius: .8,
          colors: [Color(0xFFFFE9B8), Color(0xFFB9781F)],
        ).createShader(rect),
    );
    canvas.save();
    canvas.clipPath(inner);
    final navy = Paint()..color = SakColors.navy, w = s.width, h = s.height, base = h * .92;
    canvas.drawRect(Rect.fromLTRB(w * .2, h * .7, w * .8, base), navy);
    canvas.drawPath(
      Path()
        ..moveTo(w * .34, h * .71)
        ..cubicTo(w * .28, h * .52, w * .46, h * .5, w * .5, h * .38)
        ..cubicTo(w * .54, h * .5, w * .72, h * .52, w * .66, h * .71)
        ..close(),
      navy,
    );
    for (final x in [.2, .76]) {
      canvas.drawRect(Rect.fromLTWH(w * x, h * .5, w * .045, h * .5), navy);
      canvas.drawPath(
        Path()
          ..moveTo(w * (x - .015), h * .5)
          ..lineTo(w * (x + .0225), h * .4)
          ..lineTo(w * (x + .06), h * .5)
          ..close(),
        navy,
      );
    }
    canvas.drawPath(
      Path()
        ..addArc(Rect.fromLTRB(w * .44, h * .76, w * .56, h * .9), pi, pi)
        ..lineTo(w * .56, base)
        ..lineTo(w * .44, base)
        ..close(),
      Paint()..color = const Color(0xFFFFD88A),
    );
    canvas.restore();
    canvas.drawRRect(
      RRect.fromLTRBR(0, h * .92, w, h * .97, const Radius.circular(3)),
      Paint()..shader = SakColors.goldGradient.createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

class _Today extends StatelessWidget {
  const _Today(this.s);
  final Settings s;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.fromLTRB(10, 4, 10, 12),
    child: Column(
      children: [
        SectionTitle(
          context.tr('مواقيت الصلاة اليوم', "Today's prayer times"),
          icon: 'calendar',
          action: TextButton(onPressed: () => context.push('/prayers'), child: Text(context.tr('التفاصيل', 'Details'))),
        ),
        Ticker1s(
          builder: (context, now) {
            final t = DayTimes(s, now, zoneOf(s)), next = NextPrayer(s, now);
            // The next prayer is highlighted only while it belongs to the displayed day.
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final p in Salah.values)
                  Expanded(
                    child: PrayerCell(
                      label: p.label(context.isAr),
                      time: DateFormat('hh:mm', 'en').format(t[p]),
                      icon: prayerIcons[p]!,
                      active: p == next.prayer,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );
}

class PrayerCell extends StatelessWidget {
  const PrayerCell({super.key, required this.label, required this.time, required this.icon, required this.active});
  final String label, time, icon;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = context.c, fg = active ? SakColors.ink : c.text;
    return Semantics(
      selected: active,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: active ? SakColors.goldGradient : null,
          color: active ? null : c.raised.withValues(alpha: .5),
          border: Border.all(color: active ? Colors.transparent : c.border.withValues(alpha: .6)),
        ),
        child: Column(
          children: [
            SIcon(icon, color: active ? SakColors.ink : c.gold),
            const SizedBox(height: 6),
            FittedBox(
              child: Text(
                label,
                style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              child: Text(
                time,
                style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Shortcuts extends StatelessWidget {
  const _Shortcuts();

  @override
  Widget build(BuildContext context) {
    final items = [
      ('quran_stand', 'quran', context.tr('المصحف الشريف', 'Holy Quran'), '/quran'),
      ('kaaba', 'compass', context.tr('تحديد القبلة', 'Qibla'), '/qibla'),
      ('quran_beads', 'tasbih', context.tr('الأذكار اليومية', 'Daily adhkar'), '/adhkar'),
      ('madinah_dusk', 'bell', context.tr('التذكيرات', 'Reminders'), '/reminders'),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final cols = box.maxWidth > 520 ? 4 : 2, w = (box.maxWidth - 12 * (cols - 1)) / cols;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final (image, icon, label, route) in items)
              SizedBox(
                width: w,
                height: 118,
                child: PhotoCard(
                  image: image,
                  icon: icon,
                  label: label,
                  onTap: () => route == '/adhkar' ? context.push(route) : context.go(route),
                ),
              ),
          ],
        );
      },
    );
  }
}

class PhotoCard extends StatelessWidget {
  const PhotoCard({super.key, required this.image, required this.label, required this.onTap, this.icon});
  final String image, label;
  final String? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      clipBehavior: Clip.antiAlias,
      color: SakColors.navy,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: context.c.gold.withValues(alpha: .7)),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/$image.webp', fit: BoxFit.cover, cacheWidth: 640, excludeFromSemantics: true),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [.15, .75],
                colors: [Color(0x2205263D), Color(0xF205263D)],
              ),
            ),
          ),
          PositionedDirectional(
            start: 12,
            end: 12,
            bottom: 10,
            child: Row(
              children: [
                if (icon != null) ...[SIcon(icon!, color: SakColors.brightGold), const SizedBox(width: 8)],
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: SakColors.ivory,
                      fontSize: 16,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: InkWell(onTap: onTap),
          ),
        ],
      ),
    ),
  );
}

/// One administrator-managed message per day, from the local database.
final _dailyProvider = StreamProvider((ref) {
  final db = ref.watch(userDbProvider);
  return db.select(db.remoteReminders).watch().asyncMap((_) async {
    final now = DateTime.now();
    final live = (await db.messages()).where((m) => m.activeAt(now)).toList()
      ..sort((a, b) => a.sortOrder - b.sortOrder);
    return live.isEmpty
        ? null
        : live[DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/
              Duration.millisecondsPerDay %
              live.length];
  });
});

class _DailyReminder extends ConsumerWidget {
  const _DailyReminder();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(_dailyProvider).value;
    if (m == null) return const SizedBox.shrink();
    return Panel(
      gold: true,
      onTap: () => context.push('/inbox'),
      child: Row(
        children: [
          SIcon(m.icon, size: 38),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('تذكير اليوم', "Today's reminder"),
                  style: TextStyle(color: context.c.gold, fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(m.body(context.isAr), style: const TextStyle(fontSize: 15, height: 1.6)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LastReading extends ConsumerWidget {
  const _LastReading(this.s);
  final Settings s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentProvider), a = content.ayah(s.lastSurah, s.lastAyah);
    return RowTile(
      icon: 'bookmark',
      title: context.tr('متابعة القراءة', 'Continue reading'),
      subtitle: context.tr(
        'سورة ${content.surahs[a.surah - 1].ar}، الآية ${a.number}، صفحة ${a.page}',
        '${content.surahs[a.surah - 1].en}, verse ${a.number}, page ${a.page}',
      ),
      onTap: () => context.push('/reader/${a.page}'),
    );
  }
}

/// Dashboard-managed text blocks (key → item), cached by the last sync.
final contentItemsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final raw = await ref.watch(userDbProvider).kv('content');
  return raw == null ? {} : {for (final x in jsonDecode(raw) as List) x['key'] as String: x};
});
