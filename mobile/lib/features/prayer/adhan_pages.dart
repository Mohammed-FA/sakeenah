import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/widgets.dart';
import '../../core/native.dart';
import '../../core/notify/alerts.dart';
import '../../core/prayer/calendar.dart';
import '../../core/settings.dart';
import '../../l10n/l10n.dart';
import '../quran/audio.dart';
import 'prayer_pages.dart';

/// Android settings the user may change outside the app; refreshed whenever a page returns.
final systemAccessProvider = FutureProvider.autoDispose<({bool dnd, bool exact})>((ref) async {
  final life = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(life.dispose);
  return (dnd: await Native.hasDndAccess(), exact: await Native.canScheduleExact());
});

/// Shown wherever alerts are promised, because a web page cannot keep that promise.
class WebAlertsNote extends StatelessWidget {
  const WebAlertsNote({super.key});
  @override
  Widget build(BuildContext context) => Note(
      context.tr('نسخة المتصفح لا تستطيع تشغيل الأذان أو إرسال التنبيهات وهي مغلقة. أضف المواقيت إلى تقويم هاتفك لينبّهك عند كل صلاة.',
          'The browser version cannot play the adhan or send alerts while closed. Add the times to your phone calendar and it will alert you at each prayer.'),
      icon: 'silent',
      action: context.tr('التنبيه عبر التقويم', 'Alerts through the calendar'),
      onAction: () => context.push('/prayer-alerts'));
}

class PrayerAlertsPage extends ConsumerWidget {
  const PrayerAlertsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider), set = ref.read(settingsProvider.notifier).set, ar = context.isAr;
    final allowed = ref.watch(notificationsAllowedProvider).value ?? true;
    final exact = ref.watch(systemAccessProvider).value?.exact ?? true;
    final on = s.prayerAlerts;
    if (kIsWeb) {
      return SubPage(title: context.tr('تنبيهات الصلاة', 'Prayer alerts'), children: [
        Note(context.tr('لا تستطيع صفحات الويب تشغيل الأذان وهي مغلقة، لكن تقويم هاتفك ينبّهك عند كل صلاة دون إنترنت، بصوت تنبيه التقويم.',
            'A web page cannot play the adhan while closed, but your phone calendar can alert you at each prayer, offline, with its own sound.'), icon: 'bell'),
        if (!s.hasLocation)
          Note(context.tr('حدّد موقعك أولاً.', 'Set your location first.'),
              icon: 'location', action: context.tr('تحديد الموقع', 'Set location'), onAction: () => context.push('/location'))
        else
          GoldButton(context.tr('أضف المواقيت إلى التقويم', 'Add times to the calendar'), icon: 'calendar', onPressed: () async {
            // Built without waiting: Safari opens the share sheet only straight after a tap.
            final bytes = utf8.encode(prayerCalendar(s, DateTime.now()));
            try {
              await SharePlus.instance.share(ShareParams(
                  files: [XFile.fromData(bytes, mimeType: 'text/calendar', name: 'sakeenah.ics')], fileNameOverrides: const ['sakeenah.ics']));
            } catch (_) {
              if (context.mounted) toast(context, context.tr('تعذّر إنشاء الملف. حاول مرة أخرى.', 'The file could not be created. Try again.'));
            }
          }),
        const SizedBox(height: 12),
        SwitchTile(
            icon: 'clock',
            title: context.tr('تنبيه إضافي قبل الأذان بـ ${minutesAr(s.minutesBefore)}', 'Extra alert ${s.minutesBefore} min before'),
            value: s.alertOn(PrayerAlert.before),
            onChanged: (v) => set({'alert.before': v})),
        SectionTitle(context.tr('الخطوات على الآيفون', 'Steps on iPhone'), icon: 'info'),
        for (final (i, t) in (context.isAr
                ? ['اضغط الزر أعلاه ثم «حفظ في الملفات».', 'افتح تطبيق «الملفات» واضغط على sakeenah.ics.', 'اختر «إضافة الكل»، ويُفضّل في تقويم جديد باسم سكينة ليسهل حذفه.', 'كرّر ذلك كل ثلاثة أشهر أو إذا انتقلت إلى مدينة أخرى، بعد حذف التقويم القديم.']
                : ['Tap the button above, then "Save to Files".', 'Open the Files app and tap sakeenah.ics.', 'Choose "Add All", ideally to a new calendar named Sakeenah so it is easy to delete.', 'Repeat every three months, or after moving to another city, once the old calendar is deleted.'])
            .indexed)
          RowTile(leading: CircleAvatar(child: Text('${i + 1}')), title: t),
        RowTile(icon: 'volume', title: context.tr('الاستماع إلى الأذان', 'Listen to the adhan'), onTap: () => context.push('/adhan')),
        RowTile(icon: 'clock', title: context.tr('مدة الإقامة لكل صلاة', 'Iqama time for each prayer'), onTap: () => context.push('/iqama')),
      ]);
    }
    return SubPage(title: context.tr('تنبيهات الصلاة', 'Prayer alerts'), children: [
      if (!allowed)
        Note(context.tr('إشعارات التطبيق متوقفة من إعدادات الجهاز.', 'Notifications are turned off in the device settings.'),
            icon: 'silent', action: context.tr('فتح الإعدادات', 'Open settings'), onAction: () => ref.read(alertsProvider).openSettings()),
      if (!exact)
        Note(
            context.tr('اسمح بالمنبهات الدقيقة ليصلك الأذان في دقيقته. بدونها قد يتأخر التنبيه عدة دقائق.',
                'Allow exact alarms so the adhan arrives on the minute. Without them alerts may be several minutes late.'),
            icon: 'clock',
            action: context.tr('السماح', 'Allow'),
            onAction: Native.openExactAlarmSettings),
      SwitchTile(
          icon: 'bell',
          title: context.tr('تنبيهات مواقيت الصلاة', 'Prayer time alerts'),
          value: on,
          onChanged: (v) => set({'prayerAlerts': v})),
      SwitchTile(
          icon: 'clock',
          title: context.tr('عدّاد الصلاة على شاشة القفل', 'Prayer countdown on the lock screen'),
          subtitle: context.tr('إشعار صامت يعدّ تنازلياً حتى الصلاة القادمة', 'A silent notification counting down to the next prayer'),
          value: s.countdown,
          onChanged: (v) => set({'countdown': v})),
      for (final (a, icon, title) in [
        (PrayerAlert.before, 'clock', context.tr('قبل الأذان بـ ${minutesAr(s.minutesBefore)}', '${s.minutesBefore} min before adhan')),
        (PrayerAlert.adhan, 'mosque', context.tr('الأذان عند دخول الوقت', 'Adhan at prayer time')),
        (PrayerAlert.iqama, 'volume', context.tr('إقامة الصلاة', 'Iqama')),
      ])
        SwitchTile(icon: icon, title: title, value: on && s.alertOn(a), onChanged: !on ? null : (v) => set({'alert.${a.name}': v})),
      StepperTile(
          title: context.tr('مدة التنبيه قبل الأذان', 'Minutes before adhan'),
          value: s.minutesBefore,
          min: 1,
          max: 60,
          onChanged: (v) => set({'minutesBefore': v})),
      RowTile(icon: 'volume', title: context.tr('صوت الأذان والتنبيه', 'Adhan and alert sound'), onTap: () => context.push('/adhan')),
      RowTile(icon: 'clock', title: context.tr('مدة الإقامة لكل صلاة', 'Iqama time for each prayer'), onTap: () => context.push('/iqama')),
      RowTile(icon: 'silent', title: context.tr('الوضع الصامت وقت الصلاة', 'Silent mode during prayer'), onTap: () => context.push('/silent')),
      SectionTitle(context.tr('الصلوات', 'Prayers'), icon: 'mosque'),
      for (final p in Salah.values)
        SwitchTile(title: p.label(ar), value: on && s.prayerOn(p), onChanged: !on ? null : (v) => set({'on.${p.name}': v})),
      Note(isIOS
          ? context.tr('يسمح نظام iOS بعدد محدود من التنبيهات المجدولة، ويكفي ذلك نحو ثلاثة أيام. افتح التطبيق بين حين وآخر ليتجدد الجدول.',
              'iOS allows a limited number of scheduled alerts, enough for about three days. Open the app now and then to renew them.')
          : context.tr('يُجدول التطبيق تنبيهات 14 يوماً مقدماً ويجددها كلما فتحته. بعض الشركات توقف التطبيقات في الخلفية؛ استثنِ سكينة من توفير البطارية إذا تأخرت التنبيهات.',
              'Alerts are scheduled 14 days ahead and renewed whenever you open the app. Some manufacturers stop background apps; exempt Sakeenah from battery saving if alerts are late.'),
          action: isAndroid ? context.tr('إعدادات التطبيق', 'App settings') : null,
          onAction: Native.openBatterySettings),
    ]);
  }
}

const adhanSounds = {
  'adhan_1': ('أذان بصوت عاقب عزيز', 'Adhan by Aaqib Azeez'),
  'adhan_2': ('أذان آخر', 'Second adhan'),
  'chime': ('نغمة هادئة', 'Soft chime'),
  'default': ('صوت الجهاز', 'Device sound'),
  'silent': ('بدون صوت', 'No sound'),
};

class AdhanPage extends ConsumerStatefulWidget {
  const AdhanPage({super.key});
  @override
  ConsumerState<AdhanPage> createState() => _AdhanPageState();
}

class _AdhanPageState extends ConsumerState<AdhanPage> {
  String? _playing;

  Future<void> _preview(String key) async {
    // just_audio_background supports a single player, so the preview borrows the Quran one.
    final audio = ref.read(audioProvider);
    if (_playing == key) {
      setState(() => _playing = null);
      return audio.player.stop();
    }
    setState(() => _playing = key);
    await audio.preview(AudioSource.asset('assets/audio/$key.mp3',
        tag: MediaItem(id: key, title: context.isAr ? adhanSounds[key]!.$1 : adhanSounds[key]!.$2)));
    if (mounted && _playing == key) setState(() => _playing = null);
  }

  @override
  void deactivate() {
    if (_playing != null) ref.read(audioProvider).player.stop();
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider), set = ref.read(settingsProvider.notifier).set;
    Widget option(String key, String setting, String current) => RowTile(
        title: context.isAr ? adhanSounds[key]!.$1 : adhanSounds[key]!.$2,
        leading: key == 'default' || key == 'silent'
            ? const SizedBox(width: 48)
            : IconButton(
                tooltip: context.tr('معاينة', 'Preview'),
                icon: SIcon(_playing == key ? 'pause' : 'play'),
                onPressed: () => _preview(key)),
        trailing: key == current ? const SIcon('check') : const SizedBox(width: 24),
        onTap: () => set({setting: key}));
    return SubPage(title: context.tr('الأذان والصوت', 'Adhan and sound'), children: [
      SectionTitle(context.tr('صوت الأذان', 'Adhan sound'), icon: 'mosque'),
      for (final k in adhanSounds.keys) option(k, 'adhanSound', s.adhanSound),
      SectionTitle(context.tr('صوت التنبيه والإقامة', 'Reminder and iqama sound'), icon: 'bell'),
      for (final k in const ['chime', 'default', 'silent']) option(k, 'alertSound', s.alertSound),
      SwitchTile(icon: 'repeat', title: context.tr('الاهتزاز', 'Vibration'), value: s.vibrate, onChanged: (v) => set({'vibrate': v})),
      if (isIOS)
        Note(context.tr('يحدد نظام iOS صوت الإشعار بثلاثين ثانية، لذلك يُشغَّل مقطع من الأذان. افتح التطبيق لسماعه كاملاً.',
            'iOS limits notification sounds to 30 seconds, so part of the adhan plays. Open the app to hear all of it.')),
    ]);
  }
}

class IqamaPage extends ConsumerWidget {
  const IqamaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    return SubPage(title: context.tr('إعدادات الإقامة', 'Iqama settings'), children: [
      Note(context.tr('عدد الدقائق بين الأذان والإقامة. اضبطها حسب مسجدك.', 'Minutes between adhan and iqama. Match them to your mosque.')),
      for (final p in Salah.values)
        StepperTile(
            title: p.label(context.isAr),
            value: s.iqama(p),
            min: 1,
            max: 90,
            onChanged: (v) => ref.read(settingsProvider.notifier).set({'iqama.${p.name}': v})),
    ]);
  }
}

class SilentPage extends ConsumerWidget {
  const SilentPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = context.tr('الوضع الصامت التلقائي', 'Automatic silent mode');
    if (!isAndroid) {
      return SubPage(title: title, children: [
        Note(context.tr('لا تسمح Apple لأي تطبيق بتشغيل الوضع الصامت أو التركيز بنفسه. يمكنك إعداد ذلك مرة واحدة من تطبيق الاختصارات.',
            'Apple does not let any app turn on silent mode or Focus by itself. You can set it up once in the Shortcuts app.')),
        for (final (i, t) in (context.isAr
                ? ['افتح تطبيق «الاختصارات» ثم «الأتمتة».', 'أضف أتمتة جديدة من نوع «وقت اليوم» واختر وقت الصلاة.', 'أضف إجراء «تعيين التركيز» وشغّل «عدم الإزعاج» حتى وقت محدد بعد 20 دقيقة.', 'اختر «التشغيل فوراً» حتى لا يطلب تأكيداً.', 'حدّث الوقت كلما تغيرت مواقيت الصلاة.']
                : ['Open Shortcuts, then Automation.', 'Add a "Time of Day" automation and pick the prayer time.', 'Add "Set Focus" and turn on Do Not Disturb until a time 20 minutes later.', 'Choose "Run Immediately" so it does not ask.', 'Update the time as prayer times move.'])
            .indexed)
          RowTile(leading: CircleAvatar(child: Text('${i + 1}')), title: t),
      ]);
    }
    final s = ref.watch(settingsProvider), set = ref.read(settingsProvider.notifier).set;
    final access = ref.watch(systemAccessProvider).value?.dnd ?? false;
    const presets = [10, 15, 20, 30];
    return SubPage(title: title, children: [
      Note(context.tr('عند الأذان يفعّل سكينة «عدم الإزعاج» ثم يعيد الصوت بعد انتهاء المدة. إذا غيّرت الوضع بنفسك أثناء الصلاة فلن يغيّره التطبيق.',
          'At adhan Sakeenah turns on Do Not Disturb, then restores your sound when the time is over. If you change the mode yourself, the app leaves it alone.')),
      if (!access)
        Note(context.tr('يحتاج ذلك إلى إذن «الوصول إلى عدم الإزعاج». اختر سكينة من القائمة التي ستظهر.',
            'This needs Do Not Disturb access. Pick Sakeenah in the list that opens.'),
            icon: 'shield', action: context.tr('منح الإذن', 'Grant access'), onAction: Native.openDndSettings),
      SwitchTile(
          icon: 'silent',
          title: context.tr('تفعيل الوضع الصامت وقت الصلاة', 'Silence the phone during prayer'),
          value: access && s.silentOn,
          onChanged: access ? (v) => set({'silentOn': v}) : null),
      SectionTitle(context.tr('المدة', 'Duration'), icon: 'clock'),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final m in presets)
          ChoiceChip(
              label: Text(context.tr(minutesAr(m), '$m min')),
              selected: s.silentMinutes == m,
              onSelected: (_) => set({'silentMinutes': m})),
      ]),
      const SizedBox(height: 12),
      StepperTile(
          title: context.tr('مدة مخصصة بالدقائق', 'Custom minutes'),
          value: s.silentMinutes,
          min: 5,
          max: 120,
          onChanged: (v) => set({'silentMinutes': v})),
      Note(context.tr('يبقى صوت الأذان مسموعاً لأنه يُشغَّل كمنبه، بينما تُكتم المكالمات والإشعارات الأخرى حسب إعدادات جهازك.',
          'The adhan stays audible because it plays as an alarm, while calls and other notifications follow your device settings.')),
    ]);
  }
}
