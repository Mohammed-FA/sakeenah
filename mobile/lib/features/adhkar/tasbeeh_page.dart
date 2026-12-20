import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../core/db/user_db.dart';
import '../../core/settings.dart';
import '../../l10n/l10n.dart';

const _phrases = [
  'سبحان الله',
  'الحمد لله',
  'الله أكبر',
  'لا إله إلا الله',
  'أستغفر الله',
  'سبحان الله وبحمده',
  'لا حول ولا قوة إلا بالله',
  'اللهم صلِّ وسلم على نبينا محمد',
];

final _sessionsProvider = StreamProvider.autoDispose((ref) {
  final db = ref.watch(userDbProvider);
  return (db.select(db.tasbeehSessions)
        ..orderBy([(t) => OrderingTerm.desc(t.at)])
        ..limit(50))
      .watch();
});

class TasbeehPage extends ConsumerStatefulWidget {
  const TasbeehPage({super.key});
  @override
  ConsumerState<TasbeehPage> createState() => _TasbeehPageState();
}

class _TasbeehPageState extends ConsumerState<TasbeehPage> {
  late final _prefs = ref.read(prefsProvider);
  // The running count survives leaving the page or losing the app.
  late int _count = _prefs.getInt('tasbeeh.count') ?? 0, _target = _prefs.getInt('tasbeeh.target') ?? 33;
  late String _phrase = _prefs.getString('tasbeeh.phrase') ?? _phrases.first;

  void _tap() {
    setState(() => _count++);
    _prefs.setInt('tasbeeh.count', _count);
    _target > 0 && _count % _target == 0 ? HapticFeedback.heavyImpact() : HapticFeedback.selectionClick();
  }

  void _reset() {
    setState(() => _count = 0);
    _prefs.setInt('tasbeeh.count', 0);
  }

  Future<void> _save() async {
    final db = ref.read(userDbProvider);
    await db.into(db.tasbeehSessions).insert(TasbeehSessionsCompanion.insert(phrase: _phrase, count: _count));
    _reset();
    if (mounted) toast(context, context.tr('حُفظت الجلسة.', 'Session saved.'));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c, sessions = ref.watch(_sessionsProvider).value ?? const [], db = ref.watch(userDbProvider);
    final round = _target == 0 ? 1.0 : (_count % _target == 0 && _count > 0 ? 1.0 : _count % _target / _target);
    return SubPage(title: context.tr('التسبيح الرقمي', 'Digital tasbeeh'), children: [
      RowTile(
          icon: 'tasbih',
          title: _phrase,
          onTap: () async {
            final v = await choose(context, context.tr('اختر الذكر', 'Choose a phrase'), {for (final p in _phrases) p: p}, _phrase);
            if (v == null) return;
            setState(() => _phrase = v);
            _prefs.setString('tasbeeh.phrase', v);
          }),
      Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
        for (final t in const [33, 99, 100, 0])
          ChoiceChip(
              label: Text(t == 0 ? context.tr('بلا حد', 'No limit') : '$t'),
              selected: _target == t,
              onSelected: (_) {
                setState(() => _target = t);
                _prefs.setInt('tasbeeh.target', t);
              }),
      ]),
      const SizedBox(height: 20),
      Center(
        child: Semantics(
          button: true,
          label: context.tr('سبّح، العدد $_count', 'Count, $_count'),
          excludeSemantics: true,
          child: SizedBox.square(
            dimension: 250,
            child: Stack(fit: StackFit.expand, children: [
              CircularProgressIndicator(value: round, strokeWidth: 10, color: c.gold, backgroundColor: c.raised, strokeCap: StrokeCap.round),
              Padding(
                  padding: const EdgeInsets.all(18),
                  child: Material(
                      color: c.surface,
                      shape: CircleBorder(side: BorderSide(color: c.gold.withValues(alpha: .5))),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                          onTap: _tap,
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            FittedBox(child: Text('$_count', style: TextStyle(fontSize: 68, height: 1.2, fontWeight: FontWeight.w700, color: c.gold))),
                            if (_target > 0)
                              Text(context.tr('الدورة ${_count ~/ _target} · الهدف $_target', 'Round ${_count ~/ _target} · target $_target'),
                                  style: TextStyle(color: c.muted)),
                          ])))),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 18),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        TextButton.icon(
            onPressed: _count == 0 ? null : _reset, icon: const SIcon('repeat', size: 20), label: Text(context.tr('تصفير', 'Reset'))),
        const SizedBox(width: 12),
        TextButton.icon(
            onPressed: _count == 0 ? null : _save, icon: const SIcon('check', size: 20), label: Text(context.tr('حفظ الجلسة', 'Save session'))),
      ]),
      if (sessions.isNotEmpty) SectionTitle(context.tr('الجلسات المحفوظة', 'Saved sessions'), icon: 'clock'),
      for (final s in sessions)
        RowTile(
            title: s.phrase,
            subtitle: DateFormat('d MMMM، h:mm a', context.isAr ? 'ar' : 'en').format(s.at),
            value: '${s.count}',
            trailing: IconButton(
                tooltip: context.tr('حذف', 'Delete'),
                icon: const SIcon('trash', size: 20),
                onPressed: () => (db.delete(db.tasbeehSessions)..where((t) => t.id.equals(s.id))).go())),
    ]);
  }
}
