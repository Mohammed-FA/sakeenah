import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../core/sync/sync_service.dart' show appVersion;
import '../../l10n/l10n.dart';
import '../home/home_page.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('tasbih', context.tr('الأذكار', 'Adhkar'), '/adhkar'),
      ('quran', context.tr('الأدعية', 'Supplications'), '/duas'),
      ('star', context.tr('أسماء الله الحسنى', 'Names of Allah'), '/names'),
      ('repeat', context.tr('التسبيح الرقمي', 'Tasbeeh'), '/tasbeeh'),
      ('moon', context.tr('التقويم الهجري', 'Hijri calendar'), '/hijri'),
      ('heart', context.tr('المفضلة', 'Favorites'), '/favorites'),
      ('clock', context.tr('مواقيت الصلاة', 'Prayer times'), '/prayers'),
      ('headphones', context.tr('التلاوات', 'Recitations'), '/audio'),
      ('mosque', context.tr('معرض المساجد', 'Mosque gallery'), '/gallery'),
    ];
    final c = context.c;
    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        PhotoHeader(
            image: context.isDark ? 'madinah_dome_night' : 'hassan_ii',
            height: 220,
            title: context.tr('المزيد', 'More'),
            start: CircleAction('settings', label: context.tr('الإعدادات', 'Settings'), onTap: () => context.push('/settings'))),
        Padding(
          padding: pagePadding(context),
          child: Column(children: [
            LayoutBuilder(builder: (context, box) {
              final cols = box.maxWidth > 520 ? 4 : 3, w = (box.maxWidth - 12 * (cols - 1)) / cols;
              return Wrap(spacing: 12, runSpacing: 12, children: [
                for (final (icon, label, route) in items)
                  SizedBox(
                      width: w,
                      child: Panel(
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
                          onTap: () => context.push(route),
                          child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 84),
                              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                SIcon(icon, size: 34),
                                const SizedBox(height: 10),
                                Text(label,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: c.text, fontSize: 14, height: 1.3, fontWeight: FontWeight.w700)),
                              ])))),
              ]);
            }),
            const SizedBox(height: 18),
            RowTile(icon: 'settings', title: context.tr('الإعدادات', 'Settings'), onTap: () => context.push('/settings')),
            RowTile(icon: 'shield', title: context.tr('سياسة الخصوصية', 'Privacy policy'), onTap: () => context.push('/privacy')),
            RowTile(icon: 'info', title: context.tr('عن التطبيق', 'About'), onTap: () => context.push('/about')),
          ]),
        ),
      ]),
    );
  }
}

const gallery = {
  'mosque_night': ('جامع الشيخ زايد، أبوظبي', 'Sheikh Zayed Grand Mosque, Abu Dhabi'),
  'kaaba': ('الكعبة المشرفة، مكة المكرمة', 'The Kaaba, Makkah'),
  'kaaba_night': ('المسجد الحرام ليلاً', 'Masjid al-Haram at night'),
  'kaaba_door': ('باب الكعبة المشرفة', 'Door of the Kaaba'),
  'makkah_sunset': ('غروب فوق مكة المكرمة', 'Sunset over Makkah'),
  'madinah_sunset': ('المسجد النبوي عند الغروب', "The Prophet's Mosque at sunset"),
  'madinah_day': ('القبة الخضراء، المدينة المنورة', 'The Green Dome, Madinah'),
  'madinah_dome_night': ('القبة الخضراء ليلاً', 'The Green Dome at night'),
  'madinah_minaret': ('مئذنة المسجد النبوي', "Minaret of the Prophet's Mosque"),
  'madinah_dusk': ('مآذن المدينة المنورة', 'Minarets of Madinah'),
  'hassan_ii': ('مسجد الحسن الثاني، الدار البيضاء', 'Hassan II Mosque, Casablanca'),
  'hassan_ii_minaret': ('مئذنة مسجد الحسن الثاني', 'Minaret of the Hassan II Mosque'),
};

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final keys = gallery.keys.toList();
    return Scaffold(
      appBar: AppBar(
          title: Text(context.tr('معرض المساجد', 'Mosque gallery')),
          leading: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: Icon(Icons.arrow_back, color: context.c.gold),
              onPressed: () => goBack(context))),
      body: GridView.builder(
          padding: pagePadding(context),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 260, mainAxisExtent: 200, mainAxisSpacing: 12, crossAxisSpacing: 12),
          itemCount: keys.length,
          itemBuilder: (context, i) => PhotoCard(
              image: keys[i],
              label: context.isAr ? gallery[keys[i]]!.$1 : gallery[keys[i]]!.$2,
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _Viewer(keys, i))))),
    );
  }
}

class _Viewer extends StatelessWidget {
  const _Viewer(this.keys, this.start);
  final List<String> keys;
  final int start;

  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, foregroundColor: Colors.white),
      body: PageView.builder(
          controller: PageController(initialPage: start),
          itemCount: keys.length,
          itemBuilder: (context, i) {
            final t = gallery[keys[i]]!, label = context.isAr ? t.$1 : t.$2;
            return Column(children: [
              Expanded(
                  child: InteractiveViewer(
                      maxScale: 4, child: Center(child: Image.asset('assets/images/${keys[i]}.webp', semanticLabel: label)))),
              SafeArea(
                  child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 17)))),
            ]);
          }));
}

class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remote = ref.watch(contentItemsProvider).value?['about'];
    return SubPage(title: context.tr('عن التطبيق', 'About'), children: [
      Panel(
          gold: true,
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            Brand(onDark: context.isDark, scale: 1.3),
            const SizedBox(height: 12),
            Text(context.tr('الإصدار $appVersion', 'Version $appVersion'), style: TextStyle(color: context.c.muted)),
          ])),
      const SizedBox(height: 14),
      Note(remote != null
          ? ((context.isAr ? remote['bodyAr'] : remote['bodyEn']) ?? remote['bodyAr'])
          : context.tr('سكينة رفيق يومي للمسلم: مواقيت الصلاة والأذان والمصحف والقبلة والأذكار، ويعمل بالكامل دون اتصال أو حساب.',
              'Sakeenah is a daily companion for prayer times, adhan, Quran, Qibla and adhkar. It works fully offline, with no account.')),
      SectionTitle(context.tr('مصادر المحتوى', 'Content sources'), icon: 'shield'),
      for (final (t, d) in [
        (context.tr('نص القرآن الكريم', 'Quran text'), 'Tanzil.net · Uthmani 1.1 · CC BY 3.0'),
        (context.tr('التفسير الميسر', 'Tafsir al-Muyassar'), context.tr('مجمع الملك فهد، عبر Tanzil.net', 'King Fahd Complex, via Tanzil.net')),
        (context.tr('الأذكار والأدعية', 'Adhkar'), context.tr('حصن المسلم، سعيد بن علي بن وهف القحطاني', "Hisn al-Muslim, Sa'id al-Qahtani")),
        (context.tr('التلاوات', 'Recitations'), 'mp3quran.net'),
        (context.tr('المدن', 'Cities'), 'GeoNames.org · CC BY 4.0'),
        (context.tr('صور المساجد', 'Mosque photographs'), 'rawpixel, WordPress Photos · CC0'),
        (context.tr('الخطوط', 'Fonts'), 'Tajawal, Amiri Quran · OFL 1.1'),
      ])
        RowTile(title: t, subtitle: d),
      RowTile(
          icon: 'info',
          title: context.tr('تراخيص البرمجيات', 'Software licenses'),
          onTap: () => showLicensePage(context: context, applicationName: context.tr('سكينة', 'Sakeenah'), applicationVersion: appVersion)),
    ]);
  }
}

class PrivacyPage extends ConsumerWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remote = ref.watch(contentItemsProvider).value?['privacy'];
    final text = remote != null ? ((context.isAr ? remote['bodyAr'] : remote['bodyEn']) ?? remote['bodyAr']) as String : null;
    final sections = [
      (
        context.tr('ما يبقى على جهازك', 'What stays on your device'),
        context.tr('موقعك وإعداداتك وسجل قراءتك وعلاماتك وأذكارك وتذكيراتك الشخصية. لا تُرسل إلى أي خادم.',
            'Your location, settings, reading history, bookmarks, adhkar progress and personal reminders. None of it is sent to a server.')
      ),
      (
        context.tr('ما يُرسل عند المزامنة', 'What is sent when syncing'),
        context.tr('معرّف عشوائي لنسخة التطبيق، ونوع النظام، وإصدار التطبيق، واللغة، وحالة تفعيل الإشعارات، ورمز الإشعارات إن فعّلتها. لا نطلب اسماً أو بريداً أو رقم هاتف.',
            'A random installation identifier, the platform, app version, language, whether notifications are on, and a push token if you enable push. We never ask for a name, email or phone number.')
      ),
      (
        context.tr('خدمات أخرى', 'Other services'),
        context.tr('عند الاستماع أو التحميل يتصل التطبيق بـ mp3quran.net، وتصل الإشعارات العامة عبر Firebase من Google. لا يوجد تتبع ولا إعلانات.',
            'Streaming and downloads connect to mp3quran.net, and announcements are delivered by Google Firebase. There is no tracking and no advertising.')
      ),
      (
        context.tr('الحذف', 'Deletion'),
        context.tr('يمكنك حذف سجل جهازك من الخادم في أي وقت من: الإعدادات، ثم إدارة التخزين. وحذف التطبيق يزيل كل البيانات المحلية.',
            'Delete your server record at any time in Settings, Storage. Removing the app erases all local data.')
      ),
    ];
    return SubPage(title: context.tr('سياسة الخصوصية', 'Privacy policy'), children: [
      if (text != null) Note(text, icon: 'shield'),
      for (final (t, b) in sections) ...[SectionTitle(t, icon: 'shield'), Text(b, style: const TextStyle(fontSize: 16, height: 1.8))],
    ]);
  }
}
