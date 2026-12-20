import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/settings.dart';
import '../features/adhkar/adhkar_pages.dart';
import '../features/adhkar/tasbeeh_page.dart';
import '../features/calendar/hijri_page.dart';
import '../features/home/home_page.dart';
import '../features/more/favorites_page.dart';
import '../features/more/more_pages.dart';
import '../features/onboarding/onboarding_page.dart';
import '../features/prayer/adhan_pages.dart';
import '../features/prayer/prayer_pages.dart';
import '../features/qibla/qibla_pages.dart';
import '../features/quran/audio_pages.dart';
import '../features/quran/quran_page.dart';
import '../features/quran/reader_page.dart';
import '../features/reminders/inbox_page.dart';
import '../features/reminders/reminders_pages.dart';
import '../features/settings/location_page.dart';
import '../features/settings/settings_pages.dart';
import '../l10n/l10n.dart';
import 'theme.dart';
import 'widgets.dart';

const tabs = ['/home', '/quran', '/qibla', '/reminders', '/more'];

/// Routes arrive from notifications and the server, so only internal paths are followed.
String safeRoute(String? r) => r != null && RegExp(r'^/[a-z0-9/_-]+$').hasMatch(r) ? r : '/home';

final routerProvider = Provider<GoRouter>((ref) {
  GoRoute page(String path, Widget Function(GoRouterState) f) => GoRoute(path: path, builder: (_, s) => f(s));
  int arg(GoRouterState s, String k, int max) => (int.tryParse(s.pathParameters[k] ?? '') ?? 1).clamp(1, max);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (_, s) {
      final open =
          s.matchedLocation == '/onboarding' || s.matchedLocation == '/splash' || s.matchedLocation == '/location';
      return open || ref.read(settingsProvider).onboarded ? null : '/onboarding';
    },
    errorBuilder: (context, _) => SubPage(
      title: context.tr('الصفحة غير موجودة', 'Page not found'),
      children: [GoldButton(context.tr('العودة للرئيسية', 'Back to home'), onPressed: () => context.go('/home'))],
    ),
    routes: [
      page('/splash', (_) => const SplashPage()),
      page('/onboarding', (_) => const OnboardingPage()),
      StatefulShellRoute(
        builder: (_, _, shell) => Shell(shell),
        navigatorContainerBuilder: (_, shell, children) => _TabPager(shell, children),
        branches: [
          for (final (path, child) in const [
            ('/home', HomePage()),
            ('/quran', QuranPage()),
            ('/qibla', QiblaPage()),
            ('/reminders', RemindersPage()),
            ('/more', MorePage()),
          ])
            StatefulShellBranch(
              preload: true,
              routes: [page(path, (_) => child)],
            ), // a swipe shows the neighbour at once,
        ],
      ),
      page('/reader/:page', (s) => ReaderPage(key: ValueKey(arg(s, 'page', 604)), page: arg(s, 'page', 604))),
      page('/quran-search', (_) => const QuranSearchPage()),
      page('/bookmarks', (_) => const BookmarksPage()),
      page('/audio', (_) => const AudioPlayerPage()),
      page('/reciters', (_) => const RecitersPage()),
      page('/downloads', (_) => const DownloadsPage()),
      page('/qibla-details', (_) => const QiblaDetailsPage()),
      page('/calibration', (_) => const CalibrationPage()),
      page('/prayers', (_) => const PrayerTimesPage()),
      page('/prayers-month', (_) => const MonthlyPage()),
      page('/prayer-settings', (_) => const CalculationPage()),
      page('/prayer-alerts', (_) => const PrayerAlertsPage()),
      page('/adhan', (_) => const AdhanPage()),
      page('/iqama', (_) => const IqamaPage()),
      page('/silent', (_) => const SilentPage()),
      page('/reminders/new', (_) => const ReminderEditPage()),
      page('/reminders/edit/:id', (s) => ReminderEditPage(id: int.tryParse(s.pathParameters['id']!))),
      page('/inbox', (_) => const InboxPage()),
      page('/adhkar', (_) => const AdhkarPage()),
      page('/adhkar/:key', (s) => DhikrListPage(categoryKey: s.pathParameters['key']!)),
      page('/duas', (_) => const DuasPage()),
      page('/duas/:id', (s) => DhikrListPage(categoryId: int.tryParse(s.pathParameters['id']!) ?? 0)),
      page('/tasbeeh', (_) => const TasbeehPage()),
      page('/hijri', (_) => const HijriPage()),
      page('/names', (_) => const NamesPage()),
      page('/favorites', (_) => const FavoritesPage()),
      page('/gallery', (_) => const GalleryPage()),
      page('/settings', (_) => const SettingsPage()),
      page('/appearance', (_) => const AppearancePage()),
      page('/language', (_) => const LanguagePage()),
      page('/location', (_) => const LocationPage()),
      page('/storage', (_) => const StoragePage()),
      page('/notifications', (_) => const NotificationPrefsPage()),
      page('/about', (_) => const AboutPage()),
      page('/privacy', (_) => const PrivacyPage()),
    ],
  );
});

/// The tabs side by side in the order of the bar, so a swipe leads to the neighbour on that side.
class _TabPager extends StatefulWidget {
  const _TabPager(this.shell, this.children);
  final StatefulNavigationShell shell;
  final List<Widget> children;
  @override
  State<_TabPager> createState() => _TabPagerState();
}

class _TabPagerState extends State<_TabPager> {
  late final _pages = PageController(initialPage: widget.shell.currentIndex);

  @override
  void didUpdateWidget(_TabPager old) {
    super.didUpdateWidget(old);
    final i = widget.shell.currentIndex;
    if (_pages.hasClients && _pages.page!.round() != i) _pages.jumpToPage(i);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageView(
    controller: _pages,
    onPageChanged: (i) {
      if (i != widget.shell.currentIndex) widget.shell.goBranch(i);
    },
    children: [
      for (final (i, child) in widget.children.indexed)
        // Hidden tabs keep their state but stop their animations and the compass.
        _KeepAlive(
          child: TickerMode(enabled: i == widget.shell.currentIndex, child: child),
        ),
    ],
  );
}

class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});
  final Widget child;
  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

class Shell extends StatelessWidget {
  const Shell(this.shell, {super.key});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final items = [
      ('home', context.tr('الرئيسية', 'Home')),
      ('quran', context.tr('المصحف', 'Quran')),
      ('compass', context.tr('القبلة', 'Qibla')),
      ('bell', context.tr('التذكيرات', 'Reminders')),
      ('more', context.tr('المزيد', 'More')),
    ];
    return PopScope(
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) shell.goBranch(0);
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0B3A58), SakColors.navy],
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(top: BorderSide(color: Color(0x99F4C66D))),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
              // Labels may grow with the system font, but never enough to break five columns.
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.25,
                child: Row(
                  children: [
                    for (final (i, (icon, label)) in items.indexed)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: i == shell.currentIndex,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => shell.goBranch(i, initialLocation: i == shell.currentIndex),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              constraints: const BoxConstraints(minHeight: 56),
                              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                gradient: i == shell.currentIndex ? SakColors.goldGradient : null,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SIcon(icon, color: i == shell.currentIndex ? SakColors.ink : SakColors.ivory),
                                  const SizedBox(height: 3),
                                  // Shrinks a long label to its own column rather than touching its neighbour.
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      label,
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontSize: 12,
                                        height: 1.2,
                                        fontWeight: i == shell.currentIndex ? FontWeight.w700 : FontWeight.w500,
                                        color: i == shell.currentIndex ? SakColors.ink : SakColors.ivory,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
