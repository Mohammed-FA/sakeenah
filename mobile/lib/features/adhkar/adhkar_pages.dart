import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../core/db/content_db.dart';
import '../../core/db/user_db.dart';
import '../../l10n/l10n.dart';
import '../home/home_page.dart' show PhotoCard;

const adhkarGroups = {
  'morning': ('أذكار الصباح', 'Morning adhkar', 'sunrise'),
  'evening': ('أذكار المساء', 'Evening adhkar', 'moon'),
  'after_prayer': ('أذكار بعد الصلاة', 'After prayer', 'mosque'),
  'sleep': ('أذكار النوم', 'Sleep adhkar', 'star'),
  'wake': ('أذكار الاستيقاظ', 'Wake-up adhkar', 'sun'),
};

String _today() {
  final n = DateTime.now();
  return '${n.year}-${n.month}-${n.day}';
}

/// Repetitions done today, by dhikr id.
final dhikrProgressProvider = StreamProvider.autoDispose<Map<int, int>>((ref) {
  final db = ref.watch(userDbProvider);
  return (db.select(db.dhikrProgress)..where((t) => t.day.equals(_today()))).watch().map((r) => {for (final x in r) x.dhikr: x.done});
});

class AdhkarPage extends ConsumerWidget {
  const AdhkarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(contentProvider), done = ref.watch(dhikrProgressProvider).value ?? const {};
    return SubPage(title: context.tr('الأذكار اليومية', 'Daily adhkar'), children: [
      SizedBox(
          height: 150,
          child: PhotoCard(
              image: 'quran_beads', icon: 'tasbih', label: context.tr('المسبحة الرقمية', 'Digital tasbeeh'), onTap: () => context.push('/tasbeeh'))),
      const SizedBox(height: 14),
      for (final e in adhkarGroups.entries)
        () {
          final items = db.adhkar(db.categories(e.key).single.id), n = items.where((d) => (done[d.id] ?? 0) >= d.count).length;
          return RowTile(
              icon: e.value.$3,
              title: context.isAr ? e.value.$1 : e.value.$2,
              subtitle: context.tr('اكتمل $n من ${items.length}', '$n of ${items.length} completed'),
              onTap: () => context.push('/adhkar/${e.key}'));
        }(),
      RowTile(icon: 'quran', title: context.tr('أدعية من حصن المسلم', 'Supplications from Hisn al-Muslim'), onTap: () => context.push('/duas')),
    ]);
  }
}

class DuasPage extends ConsumerStatefulWidget {
  const DuasPage({super.key});
  @override
  ConsumerState<DuasPage> createState() => _DuasPageState();
}

class _DuasPageState extends ConsumerState<DuasPage> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final n = normalizeArabic(_q.trim());
    final all = ref.watch(contentProvider).categories('dua').where((c) => normalizeArabic(c.title).contains(n)).toList();
    return SubPage(title: context.tr('الأدعية', 'Supplications'), children: [
      TextField(
          onChanged: (v) => setState(() => _q = v),
          decoration: InputDecoration(
              hintText: context.tr('ابحث في الأدعية', 'Search (Arabic)'),
              prefixIcon: const Padding(padding: EdgeInsets.all(12), child: SIcon('search')))),
      const SizedBox(height: 12),
      for (final c in all) RowTile(title: c.title, onTap: () => context.push('/duas/${c.id}')),
      if (all.isEmpty) EmptyState(context.tr('لا توجد نتائج مطابقة.', 'No matching results.'), icon: 'search'),
    ]);
  }
}

class DhikrListPage extends ConsumerWidget {
  const DhikrListPage({super.key, this.categoryKey, this.categoryId});
  final String? categoryKey;
  final int? categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(contentProvider), group = adhkarGroups[categoryKey];
    if (categoryKey != null && group == null) {
      return SubPage(title: context.tr('الأذكار', 'Adhkar'), children: [EmptyState(context.tr('القسم غير موجود.', 'Section not found.'))]);
    }
    final id = categoryId ?? db.categories(categoryKey!).single.id, items = db.adhkar(id);
    final done = ref.watch(dhikrProgressProvider).value ?? const {};
    final finished = items.where((d) => (done[d.id] ?? 0) >= d.count).length;
    final title = group != null
        ? (context.isAr ? group.$1 : group.$2)
        : db.categories('dua').where((c) => c.id == id).firstOrNull?.title ?? context.tr('الأدعية', 'Supplications');
    return SubPage(
      title: title,
      actions: [
        IconButton(
            tooltip: context.tr('تصفير العدّاد', 'Reset counters'),
            icon: const SIcon('repeat'),
            onPressed: () {
              final u = ref.read(userDbProvider);
              (u.delete(u.dhikrProgress)..where((t) => t.dhikr.isIn([for (final d in items) d.id]))).go();
            })
      ],
      children: [
        Text(context.tr('اكتمل $finished من ${items.length}', '$finished of ${items.length} completed'), style: TextStyle(color: context.c.muted)),
        const SizedBox(height: 6),
        LinearProgressIndicator(
            value: items.isEmpty ? 0 : finished / items.length,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            color: context.c.gold,
            backgroundColor: context.c.raised),
        const SizedBox(height: 14),
        for (final d in items) DhikrCard(d, done: done[d.id] ?? 0),
      ],
    );
  }
}

class DhikrCard extends ConsumerWidget {
  const DhikrCard(this.d, {super.key, this.done = 0});
  final Dhikr d;
  final int done;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(userDbProvider), fav = ref.watch(favoritesProvider('dhikr')).value?.contains(d.id) ?? false;
    final complete = done >= d.count;
    void count() {
      if (complete) return;
      done + 1 == d.count ? HapticFeedback.heavyImpact() : HapticFeedback.lightImpact();
      db.into(db.dhikrProgress).insertOnConflictUpdate(DhikrProgressCompanion.insert(dhikr: d.id, day: _today(), done: done + 1));
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        gold: complete,
        onTap: count,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(d.text, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 19, height: 2, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(d.reference, textDirection: TextDirection.rtl, style: TextStyle(color: context.c.muted, fontSize: 12.5, height: 1.6)),
          const SizedBox(height: 8),
          Row(children: [
            IconButton(
                tooltip: context.tr('المفضلة', 'Favorite'),
                isSelected: fav,
                icon: SIcon('heart', color: fav ? context.c.gold : context.c.muted),
                onPressed: () => db.toggleFavorite('dhikr', d.id)),
            IconButton(
                tooltip: context.tr('مشاركة', 'Share'),
                icon: SIcon('share', color: context.c.muted),
                onPressed: () => SharePlus.instance.share(ShareParams(text: '${d.text}\n\n${d.reference}'))),
            const Spacer(),
            Semantics(
              button: true,
              label: context.tr('عدّ التكرار، $done من ${d.count}', 'Count, $done of ${d.count}'),
              excludeSemantics: true,
              child: Container(
                constraints: const BoxConstraints(minWidth: 84, minHeight: 48),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    gradient: complete ? SakColors.goldGradient : null,
                    color: complete ? null : context.c.raised,
                    borderRadius: BorderRadius.circular(24)),
                child: complete
                    ? const SIcon('check', color: SakColors.ink)
                    : Text('$done / ${d.count}', textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

class NamesPage extends ConsumerWidget {
  const NamesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(userDbProvider), fav = ref.watch(favoritesProvider('name')).value ?? const {};
    final names = ref.watch(contentProvider).names;
    return Scaffold(
      appBar: AppBar(
          title: Text(context.tr('أسماء الله الحسنى', 'The Names of Allah')),
          leading: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: Icon(Icons.arrow_back, color: context.c.gold),
              onPressed: () => goBack(context))),
      body: GridView.builder(
        padding: pagePadding(context),
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: MediaQuery.textScalerOf(context).scale(context.isAr ? 118 : 164)),
        itemCount: names.length,
        itemBuilder: (context, i) {
          final n = names[i], on = fav.contains(n.id);
          return Panel(
              gold: on,
              padding: const EdgeInsets.all(8),
              onTap: () => db.toggleFavorite('name', n.id),
              child: Semantics(
                selected: on,
                child: SizedBox.expand(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('${n.id}', style: TextStyle(color: context.c.muted, fontSize: 12)),
                    FittedBox(child: Text(n.name, style: TextStyle(color: context.c.gold, fontSize: 26, height: 1.7, fontWeight: FontWeight.w700))),
                    if (!context.isAr) ...[
                      Text(n.translit, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(n.meaning,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: context.c.muted, fontSize: 12)),
                    ],
                  ]),
                ),
              ));
        },
      ),
    );
  }
}
