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
    final paper = _Paper.of(s.mushafNight);
    // Taken before the Scaffold, so showing the bars over the page does not move or refit it.
    final edges = MediaQuery.paddingOf(context);
    final set = ref.read(settingsProvider.notifier).set;

    Future<void> pickSurah() async {
      final p = await Navigator.push<int>(
          context, MaterialPageRoute(fullscreenDialog: true, builder: (_) => _SurahIndex(db.surahs, db.surahEnds, surah.id, _page, paper)));
      if (p != null) _go(p);
    }

    Future<void> pickJuz() async {
      final starts = db.juzStarts();
      final i = await choose(context, context.tr('الأجزاء', 'Juz'), {for (var j = 1; j <= 30; j++) j: '${context.tr('الجزء', 'Juz')} $j'}, first.juz);
      if (i != null) _go(starts[i - 1].page);
    }

    Future<void> savedPages() => showModalBottomSheet(
        context: context,
        builder: (x) => SafeArea(
            child: saved.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(x.tr('لا توجد صفحات محفوظة بعد. احفظ الصفحة من زر «حفظ الصفحة».', 'No saved pages yet. Use "Save page".'),
                        textAlign: TextAlign.center))
                : ListView(shrinkWrap: true, children: [
                    for (final n in saved)
                      ListTile(
                          leading: SIcon('bookmark', color: x.c.gold),
                          title: Text(x.tr('صفحة $n', 'Page $n')),
                          subtitle: Text(db.surahs[db.page(n).first.surah - 1].name(x.isAr)),
                          selected: n == _page,
                          onTap: () {
                            Navigator.pop(x);
                            _go(n);
                          },
                          trailing: IconButton(
                              tooltip: x.tr('حذف', 'Delete'),
                              icon: const SIcon('trash', size: 20),
                              onPressed: () {
                                ref.read(userDbProvider).toggleFavorite('page', n);
                                Navigator.pop(x);
                              })),
                  ])));

    final items = <(String, String, VoidCallback)>[
      ('quran', context.tr('الفهرس', 'Index'), pickSurah),
      ('layers', context.tr('الأجزاء', 'Juz'), pickJuz),
      ('bookmark', context.tr('الصفحات', 'Saved pages'), savedPages),
      ('headphones', context.tr('استماع', 'Listen'), () {
        ref.read(audioProvider).playSurah(surah.id);
        context.push('/audio');
      }),
      ('search', context.tr('بحث', 'Search'), () => context.push('/quran-search')),
      (isSaved ? 'check' : 'plus', isSaved ? context.tr('إلغاء حفظ الصفحة', 'Remove saved page') : context.tr('حفظ الصفحة', 'Save page'), () {
        ref.read(userDbProvider).toggleFavorite('page', _page);
        toast(context, isSaved ? context.tr('أُلغي حفظ صفحة $_page.', 'Page $_page removed.') : context.tr('حُفظت صفحة $_page.', 'Page $_page saved.'));
      }),
      ('forward', context.tr('انتقال لصفحة', 'Go to page'), () async {
        final p = await _askPage(context);
        if (p != null) _go(p);
      }),
      (s.mushafNight ? 'sun' : 'moon', s.mushafNight ? context.tr('نهاري', 'Day') : context.tr('ليلي', 'Night'),
          () => set({'mushafNight': !s.mushafNight})),
    ];

    return Scaffold(
      backgroundColor: paper.bg,
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: !_chrome
          ? null
          : AppBar(
              backgroundColor: paper.bar,
              foregroundColor: paper.ink,
              leading: IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: Icon(Icons.arrow_back, color: paper.accent),
                  onPressed: () => goBack(context)),
              title: Text(context.tr('سورة ${surah.ar}', surah.en), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: paper.ink)),
              actions: [
                IconButton(
                    tooltip: context.tr('حجم الخط', 'Text size'),
                    icon: SIcon('text-size', color: paper.accent),
                    onPressed: () => _textSize(context)),
              ],
            ),
      body: GestureDetector(
        onTap: () => setState(() => _chrome = !_chrome),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: PageView.builder(
              controller: _pages,
              itemCount: 604,
              // Lays out the pages on either side while idle, so a swipe does not wait for Arabic text shaping.
              allowImplicitScrolling: true,
              onPageChanged: (i) {
                setState(() => _page = i + 1);
                _save();
              },
              itemBuilder: (_, i) => _MushafPage(page: i + 1, size: s.quranSize, edges: edges, paper: paper)),
        ),
      ),
      bottomNavigationBar: !_chrome
          ? null
          : Material(
              color: paper.bar,
              child: SafeArea(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                Semantics(
                    label: context.tr('تقدم القراءة', 'Reading progress'),
                    value: '$_page / 604',
                    child: LinearProgressIndicator(value: _page / 604, minHeight: 2, color: paper.accent, backgroundColor: paper.bg)),
                Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(context.tr('صفحة $_page من 604', 'Page $_page of 604'), style: TextStyle(fontSize: 13, color: paper.ink))),
                for (final row in [items.sublist(0, 4), items.sublist(4)])
                  Row(children: [
                    for (final (icon, label, onTap) in row)
                      Expanded(
                          child: Tooltip(
                              message: label,
                              child: InkWell(
                                  onTap: onTap,
                                  child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                                        SIcon(icon, size: 22, color: paper.accent),
                                        const SizedBox(height: 4),
                                        Text(label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(fontSize: 12, color: paper.ink)),
                                      ]))))),
                  ]),
              ]))),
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
  const _MushafPage({required this.page, required this.size, required this.edges, required this.paper});
  final int page;
  final double size;
  final EdgeInsets edges;
  final _Paper paper;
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
    final paper = widget.paper, db = ref.watch(contentProvider);
    final marked = ref.watch(favoritesProvider('bookmark')).value ?? const {};
    final blocks = <Widget>[];
    var spans = <InlineSpan>[];
    void flush() {
      if (spans.isEmpty) return;
      blocks.add(Text.rich(TextSpan(children: spans),
          textAlign: TextAlign.justify, style: TextStyle(fontFamily: 'AmiriQuran', fontSize: widget.size, height: 2.15, color: paper.ink)));
      spans = [];
    }

    for (final (i, a) in _ayahs.indexed) {
      if (a.number == 1) {
        flush();
        blocks.add(_SurahHeading(db.surahs[a.surah - 1], basmala: a.hasBasmala ? db.ayah(1, 1).text : null, size: widget.size, paper: paper));
      }
      spans
        ..add(TextSpan(
            text: a.body,
            recognizer: _taps[i],
            style: marked.contains(a.id) ? TextStyle(backgroundColor: paper.accent.withValues(alpha: .2)) : null))
        // U+06DD encloses the verse number that follows it.
        ..add(TextSpan(text: ' \u06dd${_digits(a.number)} ', style: TextStyle(color: paper.accent, fontSize: widget.size * .9)));
    }
    flush();
    final first = _ayahs.first, side = ((MediaQuery.sizeOf(context).width - 640) / 2).clamp(12.0, double.infinity);
    final small = TextStyle(fontSize: 13, color: paper.accent, fontWeight: FontWeight.w700);
    // The running heads of a printed mushaf: surah and juz above, page number below.
    return Padding(
        padding: EdgeInsets.fromLTRB(side, widget.edges.top + 4, side, widget.edges.bottom + 4),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('سورة ${db.surahs[first.surah - 1].ar}', style: small),
            Text('الجزء ${_digits(first.juz)}', style: small),
          ]),
          Divider(color: paper.accent.withValues(alpha: .4), height: 10),
          Expanded(
              child: _FitPage(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: blocks))),
          Text(_digits(widget.page), style: small),
        ]));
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
  const _SurahHeading(this.surah, {required this.basmala, required this.size, required this.paper});
  final Surah surah;
  final String? basmala;
  final double size;
  final _Paper paper;

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(children: [
        Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
                border: Border.all(color: paper.accent, width: 1.2), borderRadius: BorderRadius.circular(10), color: paper.accent.withValues(alpha: .08)),
            child: Semantics(
                header: true,
                child: Text('سورة ${surah.ar}',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: paper.ink)))),
        if (basmala != null)
          Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(basmala!,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'AmiriQuran', fontSize: size, height: 2, color: paper.ink))),
      ]));
}

/// The page colours of a printed mushaf, and a night version of them.
/// Mushaf-style index: number, surah name, verse count, Meccan or Medinan mark, and start page.
/// Tapping a surah lists its pages, one row each.
class _SurahIndex extends StatefulWidget {
  const _SurahIndex(this.surahs, this.ends, this.current, this.page, this.paper);
  final List<Surah> surahs;
  final List<int> ends;
  final int current, page;
  final _Paper paper;
  @override
  State<_SurahIndex> createState() => _SurahIndexState();
}

class _SurahIndexState extends State<_SurahIndex> {
  late int? _open = widget.current;
  // Opens near the surah being read, not at Al-Fatiha; rows are 61 px tall when closed.
  late final _scroll = ScrollController(initialScrollOffset: max(0, (widget.current - 3) * 61.0));

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final paper = widget.paper, line = paper.accent.withValues(alpha: .25);
    final num = TextStyle(color: paper.ink, fontSize: 15, fontWeight: FontWeight.w500);
    final small = TextStyle(color: paper.ink.withValues(alpha: .6), fontSize: 11, height: 1.1);
    return Scaffold(
      backgroundColor: paper.bg,
      appBar: AppBar(
          backgroundColor: paper.bar,
          foregroundColor: paper.ink,
          centerTitle: true,
          title: Text(context.tr('الفهرس', 'Index'), style: TextStyle(color: paper.ink, fontSize: 18, fontWeight: FontWeight.w700))),
      body: ListView.builder(
        controller: _scroll,
        itemCount: widget.surahs.length,
        itemBuilder: (context, i) {
          final x = widget.surahs[i], end = widget.ends[i], open = _open == x.id;
          return DecoratedBox(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: line))),
            child: Column(children: [
              InkWell(
                onTap: () => setState(() => _open = open ? null : x.id),
                child: SizedBox(
                  height: 60,
                  child: Row(children: [
                    SizedBox(width: 44, child: Text('${x.id}', textAlign: TextAlign.center, style: num)),
                    VerticalDivider(width: 1, color: line),
                    if (x.id == widget.current)
                      Container(width: 6, height: 30, margin: const EdgeInsetsDirectional.only(start: 6), color: const Color(0xFFC62828)),
                    Expanded(
                        child: Padding(
                            // AmiriQuran's tall ascent sits the name low in the row.
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                            child: Text(x.name(context.isAr),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontFamily: 'AmiriQuran', fontSize: 24, height: 1.4, color: paper.ink)))),
                    Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(context.tr('آياتها', 'Verses'), style: small),
                      Text('${x.ayahs}', style: num.copyWith(fontSize: 13)),
                    ]),
                    const SizedBox(width: 10),
                    Tooltip(
                        message: x.meccan ? context.tr('مكية', 'Meccan') : context.tr('مدنية', 'Medinan'),
                        child: SIcon(x.meccan ? 'kaaba' : 'mosque', size: 26, color: x.meccan ? paper.ink : const Color(0xFF2E8B57))),
                    const SizedBox(width: 8),
                    VerticalDivider(width: 1, color: line),
                    SizedBox(
                        width: 62,
                        child: Text('${x.page}', textAlign: TextAlign.center, style: num)),
                  ]),
                ),
              ),
              if (open)
                for (var n = x.page; n <= end; n++)
                  InkWell(
                    onTap: () => Navigator.pop(context, n),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                          color: n == widget.page ? paper.accent.withValues(alpha: .18) : paper.bar.withValues(alpha: .5),
                          border: Border(top: BorderSide(color: line.withValues(alpha: .15)))),
                      child: Row(children: [
                        SizedBox(width: 44, child: Text('$n', textAlign: TextAlign.center, style: num)),
                        VerticalDivider(width: 1, color: line),
                        const SizedBox(width: 12),
                        Text(x.name(context.isAr), style: TextStyle(color: paper.ink, fontSize: 17)),
                        const Spacer(),
                        if (n == widget.page) Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: SIcon('bookmark', size: 18, color: paper.accent)),
                        VerticalDivider(width: 1, color: line),
                        SizedBox(width: 62, child: Text('$n', textAlign: TextAlign.center, style: num)),
                      ]),
                    ),
                  ),
            ]),
          );
        },
      ),
    );
  }
}

class _Paper {
  const _Paper(this.bg, this.ink, this.accent, this.bar);
  final Color bg, ink, accent, bar;
  static const _day = _Paper(Color(0xFFFBF5E6), Color(0xFF1E1B16), Color(0xFF9A6A1B), Color(0xFFF2E8CE));
  static const _night = _Paper(Color(0xFF0E1A24), Color(0xFFEAE3D2), Color(0xFFD9AE55), Color(0xFF16242F));
  static _Paper of(bool night) => night ? _night : _day;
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
