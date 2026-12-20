import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../core/native.dart';
import '../../core/notify/alerts.dart';
import '../../core/settings.dart';
import '../../l10n/l10n.dart';
import '../prayer/adhan_pages.dart' show systemAccessProvider;
import '../settings/location_page.dart';
import '../settings/settings_pages.dart' show ThemePicker;

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  late final Timer _t;
  @override
  void initState() {
    super.initState();
    _t = Timer(const Duration(milliseconds: 1100), () => context.go('/home'));
  }

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: SakColors.dark.bg,
      body: Stack(fit: StackFit.expand, children: [
        Image.asset('assets/images/mosque_night.webp', fit: BoxFit.cover, alignment: Alignment.bottomCenter, excludeFromSemantics: true),
        const ColoredBox(color: Color(0xA603182B)),
        const Center(child: Brand(scale: 1.6)),
      ]));
}

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _pages = PageController();
  int _i = 0;

  /// The browser version has no alerts, so it leaves those steps out; only Android has the extra permissions step.
  int get _last => kIsWeb ? 2 : isAndroid ? 5 : 4;
  bool _busy = false;

  void _next() {
    if (_i < _last) {
      _pages.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    } else {
      ref.read(settingsProvider.notifier).set({'onboarded': true});
      context.go('/home');
    }
  }

  Future<void> _notifications() async {
    setState(() => _busy = true);
    bool ok = false;
    try {
      ok = await ref.read(alertsProvider).request();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    if (!ok) {
      toast(context, context.tr('يمكنك تفعيل الإشعارات لاحقاً من الإعدادات. بقية التطبيق تعمل كاملة.', 'You can enable notifications later in Settings. Everything else works.'));
    }
    _next();
  }

  Future<void> _location() async {
    setState(() => _busy = true);
    final r = await locate(ref);
    if (!mounted) return;
    setState(() => _busy = false);
    toast(context, locateMessage(context, r));
    if (r == LocateResult.ok) _next();
  }

  Future<void> _city() async {
    await context.push('/location');
    if (mounted && ref.read(settingsProvider).hasLocation) _next();
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider), set = ref.read(settingsProvider.notifier).set;
    final steps = [
      _Step(
        image: 'mosque_night',
        title: context.tr('أهلاً بك في سكينة', 'Welcome to Sakeenah'),
        body: context.tr('مواقيت الصلاة والأذان، والمصحف الشريف، والقبلة، والأذكار في مكان واحد.', 'Prayer times and adhan, the Holy Quran, Qibla and adhkar in one place.'),
        points: [
          ('wifi-off', context.tr('يعمل دون إنترنت ودون حساب', 'Works offline, with no account')),
          ('quran', context.tr('المصحف كاملاً مع التفسير الميسر', 'The complete Quran with tafsir')),
          ('shield', context.tr('موقعك وقراءتك لا تغادر جهازك', 'Your location and reading never leave your device')),
        ],
        actions: [
          GoldButton(context.tr('ابدأ', 'Get started'), onPressed: _next),
          TextButton(
              onPressed: () => set({'lang': s.lang == 'ar' ? 'en' : 'ar'}),
              child: Text(s.lang == 'ar' ? 'English' : 'العربية')),
        ],
      ),
      if (!kIsWeb) _Step(
        image: 'madinah_dusk',
        title: context.tr('لا تفوّت صلاة', 'Never miss a prayer'),
        body: context.tr('فعّل الإشعارات ليصلك تنبيه قبل الصلاة وعند الأذان والإقامة، بالإضافة إلى الأذكار والتذكيرات اليومية.',
            'Turn on notifications to be alerted before each prayer, at the adhan and at the iqama, along with daily adhkar and reminders.'),
        points: [
          ('clock', context.tr('تنبيه قبل الأذان بعشر دقائق', 'Ten minutes before the adhan')),
          ('mosque', context.tr('الأذان عند دخول الوقت', 'The adhan at prayer time')),
          ('bell', context.tr('الإقامة والتذكيرات اليومية', 'Iqama and daily reminders')),
        ],
        actions: [
          GoldButton(context.tr('تفعيل الإشعارات', 'Turn on notifications'), icon: 'bell', onPressed: _busy ? null : _notifications),
          TextButton(onPressed: _next, child: Text(context.tr('لاحقاً', 'Later'))),
        ],
      ),
      if (!kIsWeb && isAndroid) _Step(
        title: context.tr('أذونات إضافية', 'More permissions'),
        body: context.tr('يفتح كل زر صفحة في إعدادات الجهاز: فعّل سكينة فيها ثم ارجع. يمكنك تخطي أي منها.',
            'Each one opens a page in the device settings: turn Sakeenah on there and come back. Any of them can be skipped.'),
        child: Consumer(builder: (context, ref, _) {
          // Refreshes on return from the settings page.
          final access = ref.watch(systemAccessProvider).value;
          return Column(children: [
            SwitchTile(
                icon: 'clock',
                title: context.tr('المنبهات الدقيقة', 'Exact alarms'),
                subtitle: context.tr('ليصلك الأذان في دقيقته دون تأخير', 'So the adhan arrives on the minute'),
                value: access?.exact ?? false,
                onChanged: access?.exact ?? true ? null : (_) => Native.openExactAlarmSettings()),
            SwitchTile(
                icon: 'silent',
                title: context.tr('الوضع الصامت وقت الصلاة', 'Silent mode during prayer'),
                subtitle: context.tr('يحتاج إذن «الوصول إلى عدم الإزعاج»', 'Needs Do Not Disturb access'),
                value: (access?.dnd ?? false) && s.silentOn,
                onChanged: (v) {
                  set({'silentOn': v});
                  if (v && !(access?.dnd ?? false)) Native.openDndSettings();
                }),
            RowTile(
                icon: 'shield',
                title: context.tr('استثناء من توفير البطارية', 'Exempt from battery saving'),
                value: context.tr('بعض الأجهزة', 'Some phones'),
                onTap: Native.openBatterySettings),
          ]);
        }),
        actions: [
          GoldButton(context.tr('التالي', 'Next'), onPressed: _next),
        ],
      ),
      _Step(
        image: 'kaaba',
        title: context.tr('مواقيت دقيقة واتجاه صحيح', 'Accurate times and direction'),
        body: context.tr('نستخدم موقعك على جهازك فقط لحساب مواقيت الصلاة واتجاه القبلة.', 'Your location is used only on this device to calculate prayer times and the Qibla.'),
        actions: [
          GoldButton(_busy ? context.tr('جارٍ تحديد الموقع…', 'Locating…') : context.tr('تحديد موقعي', 'Use my location'),
              icon: 'location', onPressed: _busy ? null : _location),
          TextButton(onPressed: _city, child: Text(context.tr('اختيار المدينة يدوياً', 'Choose a city manually'))),
          TextButton(onPressed: _next, child: Text(context.tr('لاحقاً', 'Later'))),
        ],
      ),
      _Step(
        title: context.tr('اختر المظهر', 'Choose an appearance'),
        child: const ThemePicker(),
        actions: [GoldButton(kIsWeb ? context.tr('ابدأ استخدام سكينة', 'Start using Sakeenah') : context.tr('التالي', 'Next'), onPressed: _next)],
      ),
      if (!kIsWeb) _Step(
        title: context.tr('تنبيهات الصلاة', 'Prayer alerts'),
        body: context.tr('يمكنك تغيير كل شيء لاحقاً من الإعدادات.', 'Everything can be changed later in Settings.'),
        child: Column(children: [
          for (final (a, icon, t) in [
            (PrayerAlert.before, 'clock', context.tr('قبل الأذان بـ ${minutesAr(s.minutesBefore)}', '${s.minutesBefore} minutes before')),
            (PrayerAlert.adhan, 'mosque', context.tr('عند الأذان', 'At the adhan')),
            (PrayerAlert.iqama, 'volume', context.tr('عند الإقامة', 'At the iqama')),
          ])
            SwitchTile(icon: icon, title: t, value: s.alertOn(a), onChanged: (v) => set({'alert.${a.name}': v})),
          SwitchTile(
              icon: 'tasbih', title: context.tr('تذكيرات وأذكار يومية', 'Daily reminders'), value: s.reminders, onChanged: (v) => set({'reminders': v})),
        ]),
        actions: [GoldButton(context.tr('ابدأ استخدام سكينة', 'Start using Sakeenah'), onPressed: _next)],
      ),
    ];
    return PopScope(
      canPop: _i == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _pages.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      },
      child: Scaffold(
        body: Column(children: [
          Expanded(
              child: PageView(
                  controller: _pages, physics: const NeverScrollableScrollPhysics(), onPageChanged: (i) => setState(() => _i = i), children: steps)),
          SafeArea(
            top: false,
            child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Semantics(
                    label: context.tr('الخطوة ${_i + 1} من ${_last + 1}', 'Step ${_i + 1} of ${_last + 1}'),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      for (var i = 0; i <= _last; i++)
                        AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: i == _i ? 26 : 8,
                            height: 8,
                            decoration: BoxDecoration(color: i == _i ? context.c.gold : context.c.border, borderRadius: BorderRadius.circular(8))),
                    ]))),
          ),
        ]),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({this.image, required this.title, this.body, this.points = const [], this.child, required this.actions});
  final String? image, body;
  final String title;
  final List<(String, String)> points;
  final Widget? child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => ListView(padding: EdgeInsets.zero, children: [
        if (image != null)
          PhotoHeader(image: image!, height: 300)
        else
          SafeArea(bottom: false, child: Padding(padding: const EdgeInsets.only(top: 20), child: Center(child: Brand(onDark: context.isDark)))),
        Padding(
          padding: pagePadding(context),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Semantics(
                header: true,
                child: Text(title,
                    textAlign: TextAlign.center, style: TextStyle(color: context.c.gold, fontSize: 27, height: 1.4, fontWeight: FontWeight.w700))),
            if (body != null)
              Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 18),
                  child: Text(body!, textAlign: TextAlign.center, style: TextStyle(color: context.c.muted, fontSize: 16, height: 1.7)))
            else
              const SizedBox(height: 18),
            for (final (icon, t) in points)
              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(children: [SIcon(icon), const SizedBox(width: 14), Expanded(child: Text(t, style: const TextStyle(fontSize: 16)))])),
            ?child,
            const SizedBox(height: 18),
            ...actions,
          ]),
        ),
      ]);
}
