import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../core/db/content_db.dart';
import '../../core/db/user_db.dart';
import '../../core/settings.dart';
import '../../l10n/l10n.dart';
import 'audio.dart';

/// Reads by Madinah mushaf page; swiping follows the natural right-to-left order.
class ReaderPage extends ConsumerStatefulWidget {
  const ReaderPage({super.key, required this.page});
  final int page;
  @override
  ConsumerState<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends ConsumerState<ReaderPage> {
  late final _pages = PageController(initialPage: widget.page - 1);
  late int _page = widget.page;
  // Hidden while reading, as in a printed mushaf; one tap shows them.
  bool _chrome = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _save());
  }

  void _save() {
    final s = ref.read(settingsProvider), db = ref.read(contentProvider);
    // Keep an exact verse when it is already on this page.
    if (s.lastSurah > 0 && db.ayah(s.lastSurah, s.lastAyah).page == _page) return;
    final a = db.page(_page).first;
    ref.read(settingsProvider.notifier).set({'lastSurah': a.surah, 'lastAyah': a.number});
  }

  void _go(int page) => _pages.jumpToPage(page - 1);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(contentProvider), s = ref.watch(settingsProvider), first = db.page(_page).first;
    final surah = db.surahs[first.surah - 1];
    final saved = [...?ref.watch(favoritesProvider('page')).value]..sort();
    final isSaved = saved.contains(_page);
    // Taken before the Scaffold, so showing the bars over the page does not move or refit it.
    final edges = MediaQuery.paddingOf(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: !_chrome ? null : AppBar(
        leading: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: Icon(Icons.arrow_back, color: context.c.gold),
            onPressed: () => goBack(context)),
        title: TextButton(
            onPressed: () async {
              final i = await choose(context, context.tr('السورة', 'Surah'), {for (final x in db.surahs) x.id: '${x.id}. ${x.name(context.isAr)}'}, surah.id);
              if (i != null) _go(db.surahs[i - 1].page);
            },
            child: Text(context.tr('سورة ${surah.ar}', surah.en),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.c.text))),
        actions: [
          TextButton(
              onPressed: () async {
                final starts = db.juzStarts();
                final i = await choose(context, context.tr('الجزء', 'Juz'),
                    {for (var j = 1; j <= 30; j++) j: '${context.tr('الجزء', 'Juz')} $j'}, first.juz);
                if (i != null) _go(starts[i - 1].page);
              },
              child: Text(context.tr('جزء ${first.juz}', 'Juz ${first.juz}'))),
          IconButton(
              tooltip: context.tr('حجم الخط', 'Text size'), icon: const SIcon('text-size'), onPressed: () => _textSize(context)),
        ],
      ),
      body: GestureDetector(
        onTap: () => setState(() => _chrome = !_chrome),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: PageView.builder(
              controller: _pages,
              itemCount: 604,
              onPageChanged: (i) {
                setState(() => _page = i + 1);
                _save();
              },
              itemBuilder: (_, i) => _MushafPage(page: i + 1, size: s.quranSize, edges: edges)),
        ),
      ),
      bottomNavigationBar: !_chrome ? null : Material(
        color: context.c.surface,
        child: SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Semantics(
              label: context.tr('تقدم القراءة', 'Reading progress'),
              value: '$_page / 604',
              child: LinearProgressIndicator(value: _page / 604, minHeight: 3, color: context.c.gold, backgroundColor: context.c.raised)),
          if (saved.isNotEmpty)
            SizedBox(
                height: 52,
                child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: saved.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => Center(
                        child: ChoiceChip(
                            showCheckmark: false,
                            label: Text(context.tr('صفحة ${saved[i]}', 'Page ${saved[i]}')),
                            selected: saved[i] == _page,
                            onSelected: (_) => _go(saved[i]))))),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            IconButton(
                tooltip: context.tr('الاستماع للسورة', 'Listen to this surah'),
                icon: const SIcon('headphones'),
                onPressed: () {
                  ref.read(audioProvider).playSurah(surah.id);
                  context.push('/audio');
                }),
            TextButton(
                onPressed: () async {
                  final p = await _askPage(context);
                  if (p != null) _go(p);
                },
                child: Text(context.tr('صفحة $_page من 604', 'Page $_page of 604'))),
            IconButton(
                tooltip: context.tr('العلامات', 'Bookmarks'),
                icon: const SIcon('layers'),
                onPressed: () => context.push('/bookmarks')),
            IconButton(
                isSelected: isSaved,
                tooltip: isSaved ? context.tr('إلغاء حفظ الصفحة', 'Remove saved page') : context.tr('حفظ الصفحة', 'Save page'),
                icon: Icon(Icons.bookmark_border, color: context.c.gold),
                selectedIcon: Icon(Icons.bookmark, color: context.c.gold),
                onPressed: () {
                  ref.read(userDbProvider).toggleFavorite('page', _page);
                  toast(context, isSaved ? context.tr('أُلغي حفظ صفحة $_page.', 'Page $_page removed.') : context.tr('حُفظت صفحة $_page.', 'Page $_page saved.'));
                }),
          ]),
        ]),
      )),
    );
  }

  Future<int?> _askPage(BuildContext context) {
    final field = TextEditingController();
    void submit(BuildContext x) {
      final p = int.tryParse(field.text);
      Navigator.pop(x, p != null && p >= 1 && p <= 604 ? p : null);
    }

    return showDialog<int>(
        context: context,
        builder: (x) => AlertDialog(
                title: Text(x.tr('الانتقال إلى صفحة', 'Go to page')),
                content: TextField(
                    controller: field,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onSubmitted: (_) => submit(x),
                    decoration: const InputDecoration(hintText: '1 - 604')),
                actions: [TextButton(onPressed: () => submit(x), child: Text(x.tr('انتقال', 'Go')))]));
  }

  void _textSize(BuildContext context) => showModalBottomSheet(
      context: context,
      builder: (_) => Consumer(
          builder: (x, ref, _) => SafeArea(
              child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(children: [
                    const Text('أ', style: TextStyle(fontSize: 18)),
                    Expanded(
                        child: Slider(
                            min: 18,
                            max: 48,
                            divisions: 15,
                            label: '${ref.watch(settingsProvider).quranSize.round()}',
                            value: ref.watch(settingsProvider).quranSize,
                            onChanged: (v) => ref.read(settingsProvider.notifier).set({'quranSize': v}))),
                    const Text('أ', style: TextStyle(fontSize: 34)),
                  ])))));
}

class _MushafPage extends ConsumerStatefulWidget {
  const _MushafPage({required this.page, required this.size, required this.edges});
  final int page;
  final double size;
  final EdgeInsets edges;
  @override
  ConsumerState<_MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends ConsumerState<_MushafPage> {
  late final List<Ayah> _ayahs = ref.read(contentProvider).page(widget.page);
  // A tap shows the reader's bars, so a verse's options open with a long press.
  late final _taps = [for (final a in _ayahs) LongPressGestureRecognizer()..onLongPress = () => _actions(a)];

  @override
  void dispose() {
    for (final t in _taps) {
      t.dispose();
    }
    super.dispose();
  }

  static String _digits(int n) => '$n'.split('').map((d) => String.fromCharCode(0x0660 + int.parse(d))).join();

  @override
  Widget build(BuildContext context) {
    final c = context.c, db = ref.watch(contentProvider);
    final marked = ref.watch(favoritesProvider('bookmark')).value ?? const {};
    final blocks = <Widget>[];
    var spans = <InlineSpan>[];
    void flush() {
      if (spans.isEmpty) return;
      blocks.add(Text.rich(TextSpan(children: spans),
          textAlign: TextAlign.justify, style: TextStyle(fontFamily: 'AmiriQuran', fontSize: widget.size, height: 2.15, color: c.text)));
      spans = [];
    }

    for (final (i, a) in _ayahs.indexed) {
      if (a.number == 1) {
        flush();
        blocks.add(_SurahHeading(db.surahs[a.surah - 1], basmala: a.hasBasmala ? db.ayah(1, 1).text : null, size: widget.size));
      }
      spans
        ..add(TextSpan(
            text: a.body,
            recognizer: _taps[i],
            style: marked.contains(a.id) ? TextStyle(backgroundColor: c.gold.withValues(alpha: .2)) : null))
        // U+06DD encloses the verse number that follows it.
        ..add(TextSpan(text: ' \u06dd${_digits(a.number)} ', style: TextStyle(color: c.gold, fontSize: widget.size * .9)));
    }
    flush();
    final side = ((MediaQuery.sizeOf(context).width - 640) / 2).clamp(8.0, double.infinity);
    return Padding(
        padding: EdgeInsets.fromLTRB(side, widget.edges.top + 8, side, widget.edges.bottom + 8),
        child: _FitPage(
            child: Panel(
                gold: true,
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: blocks))));
  }

  void _actions(Ayah a) {
    ref.read(settingsProvider.notifier).set({'lastSurah': a.surah, 'lastAyah': a.number});
    final surah = ref.read(contentProvider).surahs[a.surah - 1];
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .85, maxWidth: 640),
        builder: (_) => Consumer(builder: (x, ref, _) {
              final db = ref.read(userDbProvider);
              Widget toggle(String kind, String icon, String label) {
                final on = ref.watch(favoritesProvider(kind)).value?.contains(a.id) ?? false;
                return FilterChip(
                    selected: on,
                    showCheckmark: false,
                    avatar: SIcon(icon, size: 18),
                    label: Text(label),
                    onSelected: (_) => db.toggleFavorite(kind, a.id));
              }

              final copy = '﴿${a.body}﴾ [${surah.ar}: ${a.number}]';
              return SafeArea(
                  child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 0, 20, 20), children: [
                Text(x.tr('سورة ${surah.ar}، الآية ${a.number}', '${surah.en}, verse ${a.number}'),
                    style: TextStyle(color: x.c.gold, fontSize: 17, fontWeight: FontWeight.w700)),
                if (a.sajda) Text(x.tr('موضع سجدة', 'Place of prostration'), style: TextStyle(color: x.c.muted)),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  toggle('bookmark', 'bookmark', x.tr('علامة', 'Bookmark')),
                  toggle('ayah', 'heart', x.tr('المفضلة', 'Favorite')),
                  ActionChip(
                      avatar: const SIcon('share', size: 18),
                      label: Text(x.tr('مشاركة', 'Share')),
                      onPressed: () => SharePlus.instance.share(ShareParams(text: copy))),
                  ActionChip(
                      avatar: const SIcon('layers', size: 18),
                      label: Text(x.tr('نسخ', 'Copy')),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: copy));
                        Navigator.pop(x);
                      }),
                ]),
                SectionTitle(x.tr('التفسير الميسر', 'Tafsir al-Muyassar (Arabic)')),
                Text(a.tafsir, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 16, height: 1.9)),
              ]));
            }));
  }
}

class _SurahHeading extends StatelessWidget {
  const _SurahHeading(this.surah, {required this.basmala, required this.size});
  final Surah surah;
  final String? basmala;
  final double size;

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(children: [
        Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
            decoration: BoxDecoration(
                border: Border.all(color: context.c.gold), borderRadius: BorderRadius.circular(14), color: context.c.gold.withValues(alpha: .1)),
            child: Semantics(
                header: true, child: Text('سورة ${surah.ar}', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)))),
        if (basmala != null)
          Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(basmala!,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'AmiriQuran', fontSize: size, height: 2, color: context.c.gold))),
      ]));
}

/// Shows the whole page on one screen. A page that is too tall is laid out wider and scaled down,
/// so the text shrinks evenly and still fills the width.
class _FitPage extends SingleChildRenderObjectWidget {
  const _FitPage({required super.child});
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFitPage();
}

class _RenderFitPage extends RenderProxyBox {
  Matrix4 _transform = Matrix4.identity();

  @override
  void performLayout() {
    final w = constraints.maxWidth, h = constraints.maxHeight;
    var scale = 1.0;
    // Height grows about as fast as width shrinks, so each pass needs the square root of the excess.
    for (var i = 0; i < 4; i++) {
      child!.layout(BoxConstraints.tightFor(width: w / scale), parentUsesSize: true);
      final tall = child!.size.height * scale;
      if (tall <= h) break;
      scale *= sqrt(h / tall) * .99;
    }
    scale = min(scale, h / child!.size.height);
    size = constraints.biggest;
    final dx = (w - child!.size.width * scale) / 2, dy = (h - child!.size.height * scale) / 2;
    _transform = Matrix4.translationValues(dx, dy, 0)..multiply(Matrix4.diagonal3Values(scale, scale, 1));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      layer = context.pushTransform(needsCompositing, offset, _transform, super.paint, oldLayer: layer as TransformLayer?);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => result.addWithPaintTransform(
      transform: _transform, position: position, hitTest: (r, p) => super.hitTestChildren(r, position: p));

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) => transform.multiply(_transform);
}
