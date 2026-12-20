import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/widgets.dart';
import '../../core/db/content_db.dart';
import '../../core/db/user_db.dart';
import '../../l10n/l10n.dart';
import '../adhkar/adhkar_pages.dart';
import '../quran/quran_page.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentProvider), db = ref.watch(userDbProvider);
    Set<int> ids(String k) => ref.watch(favoritesProvider(k)).value ?? const {};
    final ayahs = content.byIds(ids('ayah')), adhkar = content.adhkarByIds(ids('dhikr')), n = ids('name');
    final names = content.names.where((x) => n.contains(x.id)).toList(), done = ref.watch(dhikrProgressProvider).value ?? const {};
    return SubPage(title: context.tr('المفضلة', 'Favorites'), children: [
      if (ayahs.isEmpty && adhkar.isEmpty && names.isEmpty)
        EmptyState(context.tr('أضف آيات وأذكاراً وأسماء إلى المفضلة لتجدها هنا.', 'Verses, adhkar and names you favorite appear here.'), icon: 'heart'),
      if (ayahs.isNotEmpty) SectionTitle(context.tr('الآيات', 'Verses'), icon: 'quran'),
      for (final a in ayahs)
        AyahTile(a,
            trailing: IconButton(
                tooltip: context.tr('إزالة', 'Remove'), icon: const SIcon('trash', size: 20), onPressed: () => db.toggleFavorite('ayah', a.id))),
      if (adhkar.isNotEmpty) SectionTitle(context.tr('الأذكار والأدعية', 'Adhkar'), icon: 'tasbih'),
      for (final d in adhkar) DhikrCard(d, done: done[d.id] ?? 0),
      if (names.isNotEmpty) SectionTitle(context.tr('أسماء الله الحسنى', 'Names of Allah'), icon: 'star'),
      for (final x in names) RowTile(title: x.name, subtitle: context.isAr ? null : x.meaning, onTap: () => context.push('/names')),
    ]);
  }
}
