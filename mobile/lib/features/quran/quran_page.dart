import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../core/db/content_db.dart';
import '../../core/db/user_db.dart';
import '../../core/settings.dart';
import '../../l10n/l10n.dart';
import 'audio.dart';

class QuranPage extends ConsumerStatefulWidget {
  const QuranPage({super.key});
  @override
  ConsumerState<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends ConsumerState<QuranPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(contentProvider), s = ref.watch(settingsProvider), c = context.c;
    final pad = pagePadding(context, top: 0);
    final tabs = [
      ('quran', context.tr('السور', 'Surahs')),
      ('layers', context.tr('الأجزاء', 'Juz')),
      ('bookmark', context.tr('الأحزاب', 'Hizb')),
      ('text-size', context.tr('صفحة', 'Page')),
    ];
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(
            child: PhotoHeader(
                image: 'quran_stand',
                title: context.tr('المصحف الشريف', 'The Holy Quran'),
                start: CircleAction('headphones', label: context.tr('الاستماع', 'Listen'), onTap: () => context.push('/audio')),
                end: CircleAction('bookmark',
                    label: context.tr('العلامات', 'Bookmarks'), onTap: () => context.push('/bookmarks')))),
        SliverPadding(
          padding: pad.copyWith(bottom: 0),
          sliver: SliverToBoxAdapter(
            child: Column(children: [
              TextField(
                  readOnly: true,
                  onTap: () => context.push('/quran-search'),
                  decoration: InputDecoration(
                      hintText: context.tr('ابحث عن سورة أو آية…', 'Search for a surah or verse…'),
                      prefixIcon: const Padding(padding: EdgeInsets.all(12), child: SIcon('search')))),
              const SizedBox(height: 12),
              Row(children: [
                for (final (i, (icon, label)) in tabs.indexed)
                  Expanded(
                      child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Semantics(
                      selected: i == _tab,
                      button: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => setState(() => _tab = i),
                        child: Ink(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: i == _tab ? Colors.transparent : c.border),
                              color: i == _tab ? null : c.surface,
                              gradient: i == _tab ? SakColors.goldGradient : null),
                          child: Column(children: [
                            SIcon(icon, color: i == _tab ? SakColors.ink : c.gold),
                            FittedBox(
                                child: Text(label,
                                    style: TextStyle(fontWeight: FontWeight.w700, color: i == _tab ? SakColors.ink : c.text))),
                          ]),
                        ),
                      ),
                    ),
                  )),
              ]),
              const SizedBox(height: 12),
              if (s.lastSurah > 0)
                RowTile(
                    icon: 'repeat',
                    title: context.tr('متابعة القراءة', 'Continue reading'),
                    subtitle: '${db.surahs[s.lastSurah - 1].name(context.isAr)} · ${s.lastAyah}',
                    onTap: () => context.push('/reader/${db.ayah(s.lastSurah, s.lastAyah).page}')),
            ]),
          ),
        ),
        SliverPadding(
          padding: pad,
          sliver: switch (_tab) {
            0 => SliverList.builder(itemCount: 114, itemBuilder: (_, i) => SurahTile(db.surahs[i])),
            1 => _starts(db, db.juzStarts(), context.tr('الجزء', 'Juz')),
            2 => _starts(db, db.hizbStarts(), context.tr('الحزب', 'Hizb')),
            _ => SliverGrid.builder(
                gridDelegate:
                    const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 72, mainAxisExtent: 52, mainAxisSpacing: 8, crossAxisSpacing: 8),
                itemCount: 604,
                itemBuilder: (_, i) => Panel(
                    radius: 12,
                    padding: EdgeInsets.zero,
                    onTap: () => context.push('/reader/${i + 1}'),
                    child: SizedBox(height: 50, child: Center(child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.w700)))))),
          },
        ),
      ]),
    );
  }

  Widget _starts(ContentDb db, List<Ayah> starts, String name) => SliverList.builder(
      itemCount: starts.length,
      itemBuilder: (context, i) {
        final a = starts[i];
        return RowTile(
            leading: NumberBadge(i + 1),
            title: '$name ${i + 1}',
            subtitle: context.tr('${db.surahs[a.surah - 1].ar}، الآية ${a.number}، صفحة ${a.page}',
                '${db.surahs[a.surah - 1].en}, verse ${a.number}, page ${a.page}'),
            onTap: () => context.push('/reader/${a.page}'));
      });
}

/// Eight-pointed star with a number.
class NumberBadge extends StatelessWidget {
  const NumberBadge(this.n, {super.key});
  final int n;
  @override
  Widget build(BuildContext context) => SizedBox.square(
      dimension: 44,
      child: Stack(alignment: Alignment.center, children: [
        for (final turn in const [0.0, .125])
          RotationTransition(
              turns: AlwaysStoppedAnimation(turn),
              child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(border: Border.all(color: context.c.gold, width: 1.1), borderRadius: BorderRadius.circular(3)))),
        FittedBox(child: Text('$n', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))),
      ]));
}

class SurahTile extends ConsumerWidget {
  const SurahTile(this.surah, {super.key});
  final Surah surah;

  @override
  Widget build(BuildContext context, WidgetRef ref) => RowTile(
      leading: NumberBadge(surah.id),
      title: context.tr('سورة ${surah.ar}', surah.en),
      subtitle: context.tr(
          '${surah.meccan ? 'مكية' : 'مدنية'} · ${surah.ayahs} ${surah.ayahs <= 10 ? 'آيات' : 'آية'} · صفحة ${surah.page}',
          '${surah.meaning} · ${surah.ayahs} verses · page ${surah.page}'),
      trailing: IconButton(
          tooltip: context.tr('استماع', 'Listen'),
          icon: const SIcon('play'),
          onPressed: () {
            ref.read(audioProvider).playSurah(surah.id);
            context.push('/audio');
          }),
      onTap: () => context.push('/reader/${surah.page}'));
}

class QuranSearchPage extends ConsumerStatefulWidget {
  const QuranSearchPage({super.key});
  @override
  ConsumerState<QuranSearchPage> createState() => _QuranSearchPageState();
}

class _QuranSearchPageState extends ConsumerState<QuranSearchPage> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(contentProvider), n = normalizeArabic(_q.trim()).toLowerCase();
    final surahs = n.isEmpty
        ? const <Surah>[]
        : db.surahs.where((s) => normalizeArabic(s.ar).contains(n) || s.en.toLowerCase().contains(n) || '${s.id}' == n).toList();
    final ayahs = db.search(_q);
    return SubPage(title: context.tr('البحث في القرآن', 'Search the Quran'), children: [
      TextField(
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: (v) => setState(() => _q = v),
          decoration: InputDecoration(
              hintText: context.tr('اكتب كلمة أو جزءاً من آية', 'Type a word or part of a verse in Arabic'),
              prefixIcon: const Padding(padding: EdgeInsets.all(12), child: SIcon('search')))),
      const SizedBox(height: 14),
      for (final s in surahs) SurahTile(s),
      if (ayahs.isNotEmpty)
        SectionTitle(ayahs.length == 200
            ? context.tr('أول 200 نتيجة', 'First 200 results')
            : context.tr('${ayahs.length} من الآيات', '${ayahs.length} verses')),
      for (final a in ayahs) AyahTile(a),
      if (n.length > 1 && surahs.isEmpty && ayahs.isEmpty)
        EmptyState(context.tr('لا توجد نتائج مطابقة.', 'No matching results.'), icon: 'search'),
    ]);
  }
}

class AyahTile extends ConsumerWidget {
  const AyahTile(this.a, {super.key, this.trailing});
  final Ayah a;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Panel(
          radius: 16,
          onTap: () => context.push('/reader/${a.page}'),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(a.body,
                textDirection: TextDirection.rtl, style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 21, height: 2)),
            Row(children: [
              Expanded(
                  child: Text('${ref.watch(contentProvider).surahs[a.surah - 1].name(context.isAr)} · ${a.number}',
                      style: TextStyle(color: context.c.gold, fontWeight: FontWeight.w700))),
              ?trailing,
            ]),
          ])));
}

class BookmarksPage extends ConsumerWidget {
  const BookmarksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(contentProvider), s = ref.watch(settingsProvider);
    final marks = db.byIds(ref.watch(favoritesProvider('bookmark')).value ?? const {});
    final pages = [...?ref.watch(favoritesProvider('page')).value]..sort();
    return SubPage(title: context.tr('العلامات المرجعية', 'Bookmarks'), children: [
      if (s.lastSurah > 0) ...[
        SectionTitle(context.tr('آخر موضع قراءة', 'Last reading position'), icon: 'repeat'),
        AyahTile(db.ayah(s.lastSurah, s.lastAyah)),
      ],
      SectionTitle(context.tr('الصفحات المحفوظة', 'Saved pages'), icon: 'bookmark'),
      if (pages.isEmpty)
        EmptyState(context.tr('اضغط على علامة الحفظ أسفل صفحة المصحف لإضافتها هنا.', 'Tap the bookmark below a Quran page to add it here.'), icon: 'bookmark'),
      for (final n in pages)
        RowTile(
            leading: NumberBadge(n),
            title: context.tr('صفحة $n', 'Page $n'),
            subtitle: _place(context, db, n),
            trailing: IconButton(
                tooltip: context.tr('حذف', 'Remove'),
                icon: const SIcon('trash', size: 20),
                onPressed: () => ref.read(userDbProvider).toggleFavorite('page', n)),
            onTap: () => context.push('/reader/$n')),
      SectionTitle(context.tr('الآيات المحفوظة', 'Saved verses'), icon: 'bookmark'),
      if (marks.isEmpty)
        EmptyState(context.tr('اضغط على أي آية أثناء القراءة لإضافتها هنا.', 'Tap any verse while reading to add it here.'), icon: 'bookmark'),
      for (final a in marks)
        AyahTile(a,
            trailing: IconButton(
                tooltip: context.tr('حذف', 'Remove'),
                icon: const SIcon('trash', size: 20),
                onPressed: () => ref.read(userDbProvider).toggleFavorite('bookmark', a.id))),
    ]);
  }

  static String _place(BuildContext context, ContentDb db, int page) {
    final a = db.page(page).first, s = db.surahs[a.surah - 1];
    return context.tr('سورة ${s.ar} · الجزء ${a.juz}', '${s.en} · Juz ${a.juz}');
  }
}
