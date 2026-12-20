import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../core/db/content_db.dart';
import '../../core/settings.dart';
import '../../l10n/l10n.dart';
import 'audio.dart';

(String, String) _reciter(Settings s) => reciters[s.reciter] ?? reciters.values.first;

String _time(Duration? d) {
  if (d == null) return '--:--';
  String two(int n) => '$n'.padLeft(2, '0');
  return '${d.inHours > 0 ? '${d.inHours}:' : ''}${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
}

class AudioPlayerPage extends ConsumerWidget {
  const AudioPlayerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(audioProvider), p = audio.player, db = ref.watch(contentProvider);
    final s = ref.watch(settingsProvider), name = _reciter(s), failed = ref.watch(audioErrorProvider);
    final offline = kIsWeb ? ref.watch(offlineProvider).value : null;
    return SubPage(title: context.tr('تلاوة القرآن', 'Recitation'), children: [
      StreamBuilder<int?>(
        stream: p.currentIndexStream,
        builder: (context, snap) {
          final loaded = p.audioSources.isNotEmpty;
          final surah = db.surahs[loaded ? snap.data ?? 0 : (s.lastSurah > 0 ? s.lastSurah - 1 : 0)];
          return Panel(
            gold: true,
            padding: const EdgeInsets.all(18),
            child: Column(children: [
              ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset('assets/images/quran_open.webp',
                      height: 180, width: double.infinity, fit: BoxFit.cover, excludeFromSemantics: true)),
              const SizedBox(height: 14),
              Text(context.tr('سورة ${surah.ar}', surah.en), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              Text(context.isAr ? name.$1 : name.$2, style: TextStyle(color: context.c.gold)),
              StreamBuilder<Duration>(
                  stream: p.positionStream,
                  builder: (context, pos) {
                    final total = p.duration, at = pos.data ?? Duration.zero;
                    final max = (total ?? Duration.zero).inMilliseconds.toDouble();
                    return Column(children: [
                      Slider(
                          max: max <= 0 ? 1 : max,
                          value: at.inMilliseconds.clamp(0, max <= 0 ? 0 : max).toDouble(),
                          semanticFormatterCallback: (_) => _time(at),
                          onChanged: max <= 0 ? null : (v) => p.seek(Duration(milliseconds: v.round()))),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(_time(at)), Text(_time(total))]),
                    ]);
                  }),
              StreamBuilder<PlayerState>(
                  stream: p.playerStateStream,
                  builder: (context, st) {
                    final busy = {ProcessingState.loading, ProcessingState.buffering}.contains(st.data?.processingState);
                    final playing = p.playing && p.processingState != ProcessingState.completed;
                    // Transport controls keep the same left-to-right order in both languages.
                    return FittedBox(fit: BoxFit.scaleDown, child: Row(textDirection: TextDirection.ltr, spacing: 10, children: [
                      CircleAction('previous', label: context.tr('السابق', 'Previous'), onTap: p.seekToPrevious),
                      Semantics(
                          button: true,
                          label: playing ? context.tr('إيقاف مؤقت', 'Pause') : context.tr('تشغيل', 'Play'),
                          child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => playing ? p.pause() : (loaded && audio.ready && !failed && p.processingState != ProcessingState.completed ? p.play() : audio.playSurah(surah.id)),
                              child: Ink(
                                  width: 72,
                                  height: 72,
                                  decoration: const BoxDecoration(shape: BoxShape.circle, gradient: SakColors.goldGradient),
                                  child: Center(
                                      child: busy && playing
                                          ? const CircularProgressIndicator(color: SakColors.ink)
                                          : SIcon(playing ? 'pause' : 'play', size: 32, color: SakColors.ink))))),
                      CircleAction('next', label: context.tr('التالي', 'Next'), onTap: p.seekToNext),
                      StreamBuilder<LoopMode>(
                          stream: p.loopModeStream,
                          builder: (context, m) => CircleAction('repeat',
                              label: context.tr('تكرار السورة', 'Repeat surah'),
                              active: m.data == LoopMode.one,
                              onTap: () => p.setLoopMode(m.data == LoopMode.one ? LoopMode.off : LoopMode.one))),
                    ]));
                  }),
            ]),
          );
        },
      ),
      const SizedBox(height: 14),
      if (failed)
        Note(
            context.tr('تعذّر تشغيل التلاوة. تحقق من الاتصال أو استمع إلى سورة محمّلة على جهازك.',
                'This recitation could not be played. Check your connection or play a downloaded surah.'),
            icon: 'wifi-off'),
      RowTile(
          icon: 'headphones',
          title: context.tr('القارئ', 'Reciter'),
          value: context.isAr ? name.$1 : name.$2,
          onTap: () => context.push('/reciters')),
      if (!kIsWeb) RowTile(icon: 'download', title: context.tr('تحميل التلاوات', 'Download recitations'), onTap: () => context.push('/downloads')),
      SectionTitle(context.tr('السور', 'Surahs')),
      for (final x in db.surahs)
        RowTile(
            title: '${x.id}. ${x.name(context.isAr)}',
            trailing: !kIsWeb
                ? const SIcon('play', size: 20)
                : _OfflineState(url: recitationUrl(s.reciter, x.id), stored: offline?.stored, onSave: () => audio.saveOffline(s.reciter, x.id)),
            onTap: () => audio.playSurah(x.id)),
    ]);
  }
}

class RecitersPage extends ConsumerWidget {
  const RecitersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    return SubPage(title: context.tr('اختيار القارئ', 'Choose a reciter'), children: [
      for (final e in reciters.entries)
        RowTile(
            icon: 'headphones',
            title: context.isAr ? e.value.$1 : e.value.$2,
            subtitle: context.tr('مرتل، رواية حفص عن عاصم', 'Murattal, Hafs from Asim'),
            trailing: e.key == s.reciter ? const SIcon('check') : const SizedBox(width: 24),
            onTap: () {
              ref.read(settingsProvider.notifier).set({'reciter': e.key});
              ref.read(audioProvider).reciterChanged();
            }),
      Note(kIsWeb
          ? context.tr('مصدر التلاوات: mp3quran.net، وتحتاج إلى اتصال بالإنترنت.', 'Recitations come from mp3quran.net and need an internet connection.')
          : context.tr('مصدر التلاوات: mp3quran.net. تُبث عبر الإنترنت، وتعمل دون اتصال بعد تحميلها.',
              'Recitations come from mp3quran.net. They stream online and play offline once downloaded.')),
    ]);
  }
}

class DownloadsPage extends ConsumerWidget {
  const DownloadsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider), name = _reciter(s);
    final done = ref.watch(downloadsProvider).value?[s.reciter] ?? const {};
    final progress = ref.watch(progressProvider), d = ref.read(downloadsProvider.notifier);
    return SubPage(title: context.tr('تحميل التلاوات', 'Downloads'), children: [
      RowTile(
          icon: 'headphones',
          title: context.isAr ? name.$1 : name.$2,
          subtitle: context.tr('${done.length} من 114 سورة · ${megabytes(done.values.fold(0, (a, b) => a + b))}',
              '${done.length} of 114 surahs · ${megabytes(done.values.fold(0, (a, b) => a + b))}'),
          onTap: () => context.push('/reciters')),
      for (final x in ref.watch(contentProvider).surahs)
        RowTile(
          title: '${x.id}. ${x.name(context.isAr)}',
          subtitle: done[x.id] == null ? null : megabytes(done[x.id]!),
          trailing: switch (progress['${s.reciter}/${x.id}']) {
            final double v => Row(mainAxisSize: MainAxisSize.min, children: [
                SizedBox.square(dimension: 24, child: CircularProgressIndicator(value: v == 0 ? null : v, strokeWidth: 3)),
                IconButton(
                    tooltip: context.tr('إلغاء', 'Cancel'),
                    icon: const SIcon('close', size: 20),
                    onPressed: () => d.cancel(s.reciter, x.id)),
              ]),
            null when done.containsKey(x.id) => IconButton(
                tooltip: context.tr('حذف التحميل', 'Delete download'),
                icon: const SIcon('trash', size: 20),
                onPressed: () => d.remove(s.reciter, x.id)),
            null => IconButton(
                tooltip: context.tr('تحميل', 'Download'),
                icon: const SIcon('download'),
                onPressed: () async {
                  final ok = await d.download(s.reciter, x.id);
                  if (!ok && context.mounted) toast(context, context.tr('لم يكتمل التحميل. حاول مرة أخرى.', 'Download failed. Try again.'));
                }),
          },
        ),
    ]);
  }
}

/// Browser only: whether a surah plays offline, how far its download has got, or a button to download it.
class _OfflineState extends ConsumerWidget {
  const _OfflineState({required this.url, required this.stored, required this.onSave});
  final String url;
  final Set<String>? stored;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider.select((m) => m[url]));
    if (stored?.contains(url) ?? false) {
      return Semantics(label: context.tr('محفوظة للاستماع دون إنترنت', 'Saved for offline listening'), child: SIcon('check', size: 22, color: context.c.gold));
    }
    if (progress != null) {
      return SizedBox.square(
          dimension: 40,
          child: Stack(alignment: Alignment.center, children: [
            CircularProgressIndicator(value: progress == 0 ? null : progress, strokeWidth: 2.5, color: context.c.gold),
            Text('${(progress * 100).round()}%', style: const TextStyle(fontSize: 10)),
          ]));
    }
    return IconButton(
        tooltip: context.tr('تنزيل للاستماع دون إنترنت', 'Download for offline listening'), icon: const SIcon('download', size: 22), onPressed: onSave);
  }
}
