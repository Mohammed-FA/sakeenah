import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/db/content_db.dart';
import '../../core/notify/alerts.dart';
import '../../core/settings.dart';
import 'web_audio_stub.dart' if (dart.library.js_interop) 'web_audio_web.dart';

const _host = 'https://cdn.mp3quran.net/audio';

/// Complete recitations (Hafs from Asim) published by mp3quran.net. The key is the server path.
const reciters = <String, (String, String)>{
  'mishary-alafasy/r1': ('مشاري العفاسي', 'Mishary Alafasy'),
  'mahmoud-husary/r1': ('محمود خليل الحصري', 'Mahmoud Khalil Al-Husary'),
  'muhammad-minshawi/r1': ('محمد صديق المنشاوي', 'Muhammad Siddiq Al-Minshawi'),
  'abdulbasit-abdulsamad/r3': ('عبد الباسط عبد الصمد', 'Abdul Basit Abdul Samad'),
  'maher-muaiqly/r1': ('ماهر المعيقلي', 'Maher Al-Muaiqly'),
  'abdulrahman-sudais/r1': ('عبد الرحمن السديس', 'Abdul Rahman Al-Sudais'),
  'saud-shuraim/r1': ('سعود الشريم', 'Saud Al-Shuraim'),
  'saad-ghamdi/r1': ('سعد الغامدي', 'Saad Al-Ghamdi'),
};

String _file(int surah) => '${'$surah'.padLeft(3, '0')}.mp3';
String recitationUrl(String reciter, int surah) => '$_host/$reciter/${_file(surah)}';

class QuranAudio {
  QuranAudio(this._ref);
  final Ref _ref;
  final player = AudioPlayer();
  String? _loaded;

  /// Plays a short clip in place of the recitation; completes when it ends or is stopped.
  Future<void> preview(AudioSource clip) async {
    _loaded = null;
    try {
      // Otherwise a recitation that is playing keeps the player in its playing state, and play() does nothing.
      await player.stop();
      await player.setAudioSource(clip);
      await player.play();
    } on PlayerInterruptedException {
      // Another sound was chosen.
    }
  }

  /// Browser only: stores a whole recitation, reporting progress under its address in [progressProvider].
  Future<void> saveOffline(String reciter, int surah) async {
    final url = recitationUrl(reciter, surah), progress = _ref.read(progressProvider.notifier);
    if (downloadingOffline().contains(url)) return; // already on its way, with its own progress
    progress.put(url, 0);
    final done = keepOffline(url, onProgress: (v) => progress.put(url, v));
    _ref.invalidate(offlineProvider);
    try {
      await done;
    } finally {
      progress.put(url, null);
      _ref.invalidate(offlineProvider);
    }
  }

  /// False when the queue is a preview clip or another reciter's, so play must load it again.
  bool get ready => _loaded != null;

  /// The queue holds the old reciter's files: drop it, and carry on with the new reciter if it was playing.
  Future<void> reciterChanged() async {
    if (player.audioSources.isEmpty) return;
    final wasPlaying = player.playing, surah = (player.currentIndex ?? 0) + 1;
    _loaded = null;
    await player.stop();
    if (wasPlaying) await playSurah(surah);
  }

  /// Queues all surahs so that next and previous also work from the lock screen.
  Future<void> playSurah(int surah) async {
    final s = _ref.read(settingsProvider), key = s.reciter, ar = s.lang == 'ar';
    final local = await _ref.read(downloadsProvider.future);
    final name = reciters[key] ?? reciters.values.first;
    final signature = '$key ${local[key]}';
    // Some brands (Xiaomi, Samsung) also hide the playback controls while the app's notifications are off.
    final alerts = _ref.read(alertsProvider);
    if (!kIsWeb && !await alerts.allowed()) unawaited(alerts.request());
    try {
      if (_loaded != signature) {
        final root = kIsWeb ? null : await audioRoot();
        await player.setAudioSources([
          for (final x in _ref.read(contentProvider).surahs)
            AudioSource.uri(
                local[key]?.containsKey(x.id) ?? false
                    ? Uri.file(p.join(root!.path, key, _file(x.id)))
                    : webAudioUri('$_host/$key/${_file(x.id)}'),
                tag: MediaItem(id: '$key/${x.id}', title: ar ? 'سورة ${x.ar}' : x.en, artist: ar ? name.$1 : name.$2))
        ], initialIndex: surah - 1);
        _loaded = signature;
      } else {
        await player.seek(Duration.zero, index: surah - 1);
      }
      _ref.read(audioErrorProvider.notifier).set(false);
      await player.play();
    } on PlayerInterruptedException {
      // A newer request replaced this one.
    } catch (_) {
      _loaded = null;
      _ref.read(audioErrorProvider.notifier).set(true);
    }
  }
}

final audioProvider = Provider<QuranAudio>((ref) {
  final a = QuranAudio(ref);
  // Errors after loading, for example when the connection drops, arrive on this stream.
  final sub = a.player.errorStream.listen((_) {
    a._loaded = null;
    ref.read(audioErrorProvider.notifier).set(true);
  });
  // The browser has no downloads page, so what is listened to is kept for offline use, with the surah after it.
  final keep = !kIsWeb
      ? null
      : a.player.currentIndexStream.listen((i) async {
          final item = i == null || i >= a.player.sequence.length ? null : a.player.sequence[i].tag;
          // Recitations are "reciter/version/surah"; an adhan preview has a plain name.
          if (item is! MediaItem || !item.id.contains('/')) return;
          final parts = item.id.split('/'), surah = int.parse(parts.removeLast()), key = parts.join('/');
          for (final n in [surah, if (surah < 114) surah + 1]) {
            await a.saveOffline(key, n);
          }
        });
  if (kIsWeb) bindMediaSession(a.player);
  ref.onDispose(() {
    sub.cancel();
    keep?.cancel();
    a.player.dispose();
  });
  return a;
});

class Flag extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool v) => state = v;
}

final audioErrorProvider = NotifierProvider<Flag, bool>(Flag.new);

/// Browser only: recitations stored for offline listening, and those downloading now.
final offlineProvider = FutureProvider<({Set<String> stored, Set<String> downloading})>(
    (ref) async => (stored: await storedOffline(), downloading: downloadingOffline()));

Future<Directory> audioRoot() async => Directory(p.join((await getApplicationSupportDirectory()).path, 'quran_audio'));

/// Downloaded surahs: reciter → surah → bytes. The file system is the only source of truth.
class Downloads extends AsyncNotifier<Map<String, Map<int, int>>> {
  final _cancel = <String, CancelToken>{};

  @override
  Future<Map<String, Map<int, int>>> build() async {
    if (kIsWeb) return const {}; // browsers have no file storage; recitations stream
    final root = await audioRoot(), out = <String, Map<int, int>>{};
    for (final r in reciters.keys) {
      final dir = Directory(p.join(root.path, r));
      if (!dir.existsSync()) continue;
      for (final f in dir.listSync().whereType<File>()) {
        final id = int.tryParse(p.basenameWithoutExtension(f.path));
        if (id != null && f.path.endsWith('.mp3')) (out[r] ??= {})[id] = f.lengthSync();
      }
    }
    return out;
  }

  Future<bool> download(String reciter, int surah) async {
    final id = '$reciter/$surah', progress = ref.read(progressProvider.notifier);
    if (_cancel.containsKey(id)) return false;
    final token = _cancel[id] = CancelToken();
    progress.put(id, 0);
    final target = p.join((await audioRoot()).path, reciter, _file(surah)), part = File('$target.part');
    try {
      await part.parent.create(recursive: true);
      await Dio(BaseOptions(connectTimeout: const Duration(seconds: 15), receiveTimeout: const Duration(seconds: 30)))
          .download('$_host/$reciter/${_file(surah)}', part.path,
              cancelToken: token, onReceiveProgress: (n, total) => total > 0 ? progress.put(id, n / total) : null);
      // Only complete files get the final name, so a broken download is never played.
      await part.rename(target);
      return true;
    } catch (_) {
      if (part.existsSync()) part.deleteSync();
      return token.isCancelled;
    } finally {
      _cancel.remove(id);
      progress.put(id, null);
      ref.invalidateSelf();
    }
  }

  void cancel(String reciter, int surah) => _cancel['$reciter/$surah']?.cancel();

  Future<void> remove(String reciter, [int? surah]) async {
    final path = p.join((await audioRoot()).path, reciter);
    final target = surah == null ? Directory(path) : File(p.join(path, _file(surah)));
    if (target.existsSync()) await target.delete(recursive: true);
    ref.invalidateSelf();
  }
}

final downloadsProvider = AsyncNotifierProvider<Downloads, Map<String, Map<int, int>>>(Downloads.new);

class DownloadProgress extends Notifier<Map<String, double>> {
  @override
  Map<String, double> build() => {};
  void put(String id, double? v) => state = {...state, id: ?v}..removeWhere((k, _) => v == null && k == id);
}

final progressProvider = NotifierProvider<DownloadProgress, Map<String, double>>(DownloadProgress.new);

String megabytes(int bytes) => '${(bytes / 1048576).toStringAsFixed(1)} MB';
