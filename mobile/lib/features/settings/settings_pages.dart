import 'dart:convert';
import 'dart:io';
import 'dart:math' show max;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../core/db/user_db.dart';
import '../../core/notify/alerts.dart';
import '../../core/notify/default_reminders.dart';
import '../../core/settings.dart';
import '../../core/sync/push_service.dart';
import '../../core/sync/sync_service.dart';
import '../../l10n/l10n.dart';
import '../prayer/adhan_pages.dart';
import '../quran/audio.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    return SubPage(title: context.tr('الإعدادات', 'Settings'), children: [
      for (final (icon, title, value, route) in [
        ('moon', context.tr('المظهر', 'Appearance'), themeName(context, s.themeMode), '/appearance'),
        ('globe', context.tr('اللغة', 'Language'), s.lang == 'ar' ? 'العربية' : 'English', '/language'),
        ('location', context.tr('الموقع', 'Location'), context.isAr ? s.placeAr : s.placeEn, '/location'),
        ('clock', context.tr('حساب المواقيت', 'Prayer calculation'), '', '/prayer-settings'),
        ('mosque', context.tr('تنبيهات الصلاة', 'Prayer alerts'), '', '/prayer-alerts'),
        ('volume', context.tr('الأذان والصوت', 'Adhan and sound'), '', '/adhan'),
        ('silent', context.tr('الوضع الصامت التلقائي', 'Automatic silent mode'), '', '/silent'),
        ('bell', context.tr('تنبيهات التطبيق', 'App notifications'), '', '/notifications'),
        if (!kIsWeb) ('download', context.tr('تحميل التلاوات', 'Download recitations'), '', '/downloads'),
        ('storage', context.tr('إدارة التخزين والمزامنة', 'Storage and sync'), '', '/storage'),
        ('shield', context.tr('سياسة الخصوصية', 'Privacy policy'), '', '/privacy'),
        ('info', context.tr('عن التطبيق', 'About'), '', '/about'),
      ])
        RowTile(icon: icon, title: title, value: value.isEmpty ? null : value, onTap: () => context.push(route)),
    ]);
  }
}

String themeName(BuildContext context, ThemeMode m) => switch (m) {
      ThemeMode.light => context.tr('فاتح', 'Light'),
      ThemeMode.dark => context.tr('داكن', 'Dark'),
      ThemeMode.system => context.tr('تلقائي حسب النظام', 'System'),
    };

class ThemePicker extends ConsumerWidget {
  const ThemePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(settingsProvider).themeMode;
    Widget card(ThemeMode m, String image, SakColors c) => Expanded(
          child: Semantics(
            selected: m == mode,
            button: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => ref.read(settingsProvider.notifier).set({'theme': m.name}),
              child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                      color: c.bg,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: m == mode ? SakColors.brightGold : context.c.border, width: m == mode ? 3 : 1)),
                  child: Column(children: [
                    Image.asset('assets/images/$image.webp', height: 150, width: double.infinity, fit: BoxFit.cover, cacheWidth: 500, excludeFromSemantics: true),
                    Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(children: [
                          Text(themeName(context, m), style: TextStyle(color: c.text, fontSize: 17, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          Icon(m == mode ? Icons.check_circle : Icons.circle_outlined, color: c.gold),
                        ])),
                  ])),
            ),
          ),
        );
    return Column(children: [
      Row(children: [
        card(ThemeMode.light, 'madinah_sunset', SakColors.light),
        const SizedBox(width: 14),
        card(ThemeMode.dark, 'mosque_night', SakColors.dark),
      ]),
      const SizedBox(height: 14),
      SwitchTile(
          icon: 'settings',
          title: themeName(context, ThemeMode.system),
          value: mode == ThemeMode.system,
          onChanged: (v) => ref
              .read(settingsProvider.notifier)
              .set({'theme': v ? 'system' : (context.isDark ? 'dark' : 'light')})),
    ]);
  }
}

class AppearancePage extends StatelessWidget {
  const AppearancePage({super.key});
  @override
  Widget build(BuildContext context) => SubPage(title: context.tr('المظهر', 'Appearance'), children: [
        const ThemePicker(),
        Note(context.tr('يتبع حجم النص إعدادات جهازك، ويمكن تكبير خط المصحف من داخل صفحة القراءة.',
            'Text follows your device size setting. The Quran text size is set inside the reader.'), icon: 'text-size'),
      ]);
}

class LanguagePage extends ConsumerWidget {
  const LanguagePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => SubPage(title: context.tr('اللغة', 'Language'), children: [
        for (final (code, name) in const [('ar', 'العربية'), ('en', 'English')])
          RowTile(
              icon: 'globe',
              title: name,
              trailing: ref.watch(settingsProvider).lang == code ? const SIcon('check') : const SizedBox(width: 24),
              onTap: () => ref.read(settingsProvider.notifier).set({'lang': code})),
      ]);
}

/// Server categories when synchronised, otherwise the bundled ones.
final categoriesProvider = FutureProvider.autoDispose<Map<String, (String, String)>>((ref) async {
  final raw = await ref.watch(userDbProvider).kv('categories');
  if (raw == null) return {for (final e in defaultCategories.entries) e.key: (e.value.$1, e.value.$2)};
  return {for (final c in jsonDecode(raw) as List) c['key']: (c['nameAr'], c['nameEn'] ?? c['nameAr'])};
});

class NotificationPrefsPage extends ConsumerWidget {
  const NotificationPrefsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider), set = ref.read(settingsProvider.notifier).set;
    final allowed = ref.watch(notificationsAllowedProvider).value ?? true, cats = ref.watch(categoriesProvider).value ?? const {};
    const admin = -1;
    String every(int m) => m == admin
        ? context.tr('حسب إعداد التطبيق', 'App default')
        : m == 2
            ? context.tr('كل دقيقتين', 'Every 2 minutes')
            : m < 60
            ? context.tr('كل ${minutesAr(m)}', 'Every $m minutes')
            : m == 60
                ? context.tr('كل ساعة', 'Every hour')
                : m == 120
                    ? context.tr('كل ساعتين', 'Every 2 hours')
                    : m == 1440
                        ? context.tr('مرة يومياً', 'Once a day')
                        : context.tr('كل ${m ~/ 60} ساعات', 'Every ${m ~/ 60} hours');
    Future<void> quiet(String key, int current) async {
      final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60));
      if (t != null) set({'quietStart': s.quietStart ?? 1320, 'quietEnd': s.quietEnd ?? 420, key: t.hour * 60 + t.minute});
    }

    return SubPage(title: context.tr('تفضيلات الإشعارات', 'Notification preferences'), children: [
      if (kIsWeb)
        const WebAlertsNote()
      else if (!allowed)
        Note(context.tr('إشعارات التطبيق متوقفة من إعدادات الجهاز.', 'Notifications are turned off in the device settings.'),
            icon: 'silent', action: context.tr('فتح الإعدادات', 'Open settings'), onAction: () => ref.read(alertsProvider).openSettings()),
      RowTile(icon: 'mosque', title: context.tr('تنبيهات الصلاة', 'Prayer alerts'), onTap: () => context.push('/prayer-alerts')),
      SwitchTile(
          icon: 'bell',
          title: context.tr('التذكيرات العامة', 'General reminders'),
          subtitle: context.tr('إيقافها لا يؤثر على تنبيهات الصلاة', 'Turning these off does not affect prayer alerts'),
          value: s.reminders,
          onChanged: (v) => set({'reminders': v})),
      if (s.reminders) ...[
        RowTile(
            icon: 'clock',
            title: context.tr('معدل التذكير', 'Frequency'),
            value: every(s.reminderInterval ?? admin),
            onTap: () async {
              final v = await choose(context, context.tr('معدل التذكير', 'Frequency'),
                  {for (final m in [admin, if (!kIsWeb) ...[2, 5, 10, 15], 30, 60, 120, 180, 360, 1440]) m: every(m)}, s.reminderInterval ?? admin);
              if (v != null) set({'reminderInterval': v == admin ? null : v});
            }),
        if (kIsWeb && apiBaseUrl.isNotEmpty) ...[
          // Safari cannot notify while closed; a subscribed calendar can, and it refreshes itself from the server.
          GoldButton(context.tr('اشترك بتقويم الأدعية', 'Subscribe to the dua calendar'), icon: 'calendar', onPressed: () {
            final every = max(30, s.reminderInterval ?? 60);
            launchUrl(Uri.parse('${apiBaseUrl.replaceFirst(RegExp('^https?'), 'webcal')}/api/v1/calendar/duas.ics?every=$every'));
          }),
          for (final (i, t) in (context.isAr
                  ? ['اختر معدل التذكير أعلاه ثم اضغط «اشترك بتقويم الأدعية» ووافق على الاشتراك.', 'افتح الإعدادات ← التقويم ← الحسابات ← التقويمات المشترك بها ← أدعية سكينة، وأوقف «إزالة التنبيهات».', 'يحدّث الآيفون الأدعية بنفسه. لتغيير المعدل احذف الاشتراك القديم واشترك من جديد.']
                  : ['Choose a frequency above, tap "Subscribe to the dua calendar" and accept.', 'Open Settings > Calendar > Accounts > Subscribed Calendars > أدعية سكينة and turn off "Remove Alerts".', 'The iPhone refreshes the duas by itself. To change the frequency, delete the old subscription and subscribe again.'])
              .indexed)
            RowTile(leading: CircleAvatar(child: Text('${i + 1}')), title: t),
        ],
        SwitchTile(
            icon: 'volume',
            title: context.tr('صوت التذكيرات', 'Reminder sound'),
            value: s.reminderSound,
            onChanged: (v) => set({'reminderSound': v})),
        SwitchTile(
            icon: 'silent',
            title: context.tr('ساعات هدوء خاصة بي', 'My quiet hours'),
            value: s.quietStart != null,
            onChanged: (v) => set(v ? {'quietStart': 1320, 'quietEnd': 420} : {'quietStart': null, 'quietEnd': null})),
        if (s.quietStart != null) ...[
          RowTile(title: context.tr('من', 'From'), value: clock(context, s.quietStart!), onTap: () => quiet('quietStart', s.quietStart!)),
          RowTile(title: context.tr('إلى', 'To'), value: clock(context, s.quietEnd ?? 420), onTap: () => quiet('quietEnd', s.quietEnd ?? 420)),
        ],
        SectionTitle(context.tr('التصنيفات', 'Categories'), icon: 'layers'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final e in cats.entries)
            FilterChip(
                label: Text(context.isAr ? e.value.$1 : e.value.$2),
                selected: !s.mutedCategories.contains(e.key),
                onSelected: (on) => set({
                      'mutedCategories': on ? (s.mutedCategories..remove(e.key)) : [...s.mutedCategories, e.key]
                    })),
        ]),
        const SizedBox(height: 14),
      ],
      if (!kIsWeb) SwitchTile(
          icon: 'globe',
          title: context.tr('إعلانات التطبيق', 'App announcements'),
          subtitle: context.tr('إشعارات عامة تصل عبر الإنترنت', 'Occasional announcements delivered online'),
          value: s.pushOn,
          onChanged: (v) async {
            set({'pushOn': v, if (v) 'unregistered': false});
            if (!v) await disablePush();
            // The server must know the choice before it accepts a token.
            await ref.read(syncProvider.notifier).sync(force: true);
            if (v && context.mounted) await initPush(ref);
          }),
    ]);
  }
}

final _storageProvider = FutureProvider.autoDispose<(int, String?)>((ref) async {
  var total = 0;
  final root = kIsWeb ? null : await audioRoot();
  if (root != null && root.existsSync()) {
    await for (final f in root.list(recursive: true)) {
      if (f is File) total += await f.length();
    }
  }
  return (total, await ref.watch(userDbProvider).kv('lastSync'));
});

class StoragePage extends ConsumerWidget {
  const StoragePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(_storageProvider).value, last = DateTime.tryParse(info?.$2 ?? ''), sync = ref.watch(syncProvider);
    final downloads = ref.watch(downloadsProvider).value ?? const {};
    return SubPage(title: context.tr('التخزين والمزامنة', 'Storage and sync'), children: [
      Note(context.tr('المصحف والتفسير والأذكار والأدعية ومواقيت الصلاة والصور محفوظة داخل التطبيق وتعمل دائماً دون اتصال.',
          'The Quran, tafsir, adhkar, supplications, prayer times and photographs are built in and always work offline.'), icon: 'check'),
      if (!kIsWeb) SectionTitle(context.tr('التلاوات المحمّلة', 'Downloaded recitations'), icon: 'download'),
      if (!kIsWeb) RowTile(icon: 'storage', title: context.tr('المساحة المستخدمة', 'Space used'), value: megabytes(info?.$1 ?? 0)),
      for (final e in downloads.entries)
        RowTile(
            title: context.isAr ? reciters[e.key]!.$1 : reciters[e.key]!.$2,
            subtitle: context.tr('${e.value.length} سورة', '${e.value.length} surahs'),
            value: megabytes(e.value.values.fold(0, (a, b) => a + b)),
            trailing: IconButton(
                tooltip: context.tr('حذف', 'Delete'),
                icon: const SIcon('trash', size: 20),
                onPressed: () async {
                  if (!await confirm(context, context.tr('حذف جميع تلاوات هذا القارئ من الجهاز؟', 'Delete all downloads for this reciter?'), context.tr('حذف', 'Delete'))) return;
                  await ref.read(downloadsProvider.notifier).remove(e.key);
                  ref.invalidate(_storageProvider);
                })),
      SectionTitle(context.tr('المزامنة', 'Sync'), icon: 'repeat'),
      RowTile(
          icon: sync == SyncState.offline ? 'wifi-off' : 'globe',
          title: context.tr('مزامنة المحتوى الآن', 'Sync content now'),
          subtitle: apiBaseUrl.isEmpty
              ? context.tr('هذه النسخة تعمل بالمحتوى المدمج فقط.', 'This build uses bundled content only.')
              : switch (sync) {
                  SyncState.running => context.tr('جارٍ التحديث…', 'Updating…'),
                  SyncState.offline => context.tr('تعذّر الاتصال بالخادم. سنعيد المحاولة لاحقاً.', 'Could not reach the server. We will retry later.'),
                  _ => last == null
                      ? context.tr('لم تتم المزامنة بعد', 'Not synced yet')
                      : context.tr('آخر مزامنة: ', 'Last sync: ') + DateFormat('d MMM، h:mm a', context.isAr ? 'ar' : 'en').format(last),
                },
          onTap: apiBaseUrl.isEmpty
              ? null
              : () async {
                  await ref.read(syncProvider.notifier).sync(force: true);
                  ref.invalidate(_storageProvider);
                }),
      if (apiBaseUrl.isNotEmpty)
        RowTile(
            icon: 'trash',
            title: context.tr('حذف سجل الجهاز من الخادم', 'Delete this device from the server'),
            onTap: () async {
              if (!await confirm(context, context.tr('سيُحذف المعرّف العشوائي ورمز الإشعارات من الخادم، وتتوقف الإعلانات العامة.', 'The random identifier and push token will be deleted and announcements will stop.'), context.tr('حذف', 'Delete'))) return;
              final ok = await ref.read(syncProvider.notifier).deleteRegistration();
              if (ok) {
                ref.read(settingsProvider.notifier).set({'pushOn': false, 'unregistered': true});
                await disablePush();
              }
              if (context.mounted) toast(context, ok ? context.tr('تم الحذف.', 'Deleted.') : context.tr('تعذّر الحذف. حاول مع اتصال بالإنترنت.', 'Could not delete. Try again online.'));
            }),
    ]);
  }
}
