import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:web/web.dart' as web;

/// Shared with web/sw.js, which serves recitations from it. Kept across app updates.
const _cache = 'quran-audio';
const _cdn = 'https://cdn.mp3quran.net/audio/';

/// Through the service worker, which plays a stored recitation offline and relays the rest to the CDN.
/// Straight to the CDN on the first visit, before a service worker controls the page.
Uri webAudioUri(String cdn) => web.window.navigator.serviceWorker.controller == null
    ? Uri.parse(cdn)
    : Uri.parse(web.document.baseURI).resolve('qaudio/${cdn.substring(_cdn.length)}');

final _busy = <String>{};

Set<String> downloadingOffline() => Set.of(_busy);

Future<Set<String>> storedOffline() async {
  try {
    final cache = await web.window.caches.open(_cache).toDart;
    return {for (final r in (await cache.keys().toDart).toDart) r.url};
  } catch (_) {
    return const {};
  }
}

/// Stores a whole recitation while the app is open, retrying a dropped connection with growing pauses.
Future<void> keepOffline(String cdn, {void Function(double)? onProgress}) async {
  if (!_busy.add(cdn)) return;
  try {
    final cache = await web.window.caches.open(_cache).toDart;
    if (await cache.match(cdn.toJS).toDart != null) return;
    for (var attempt = 0; attempt < 6; attempt++) {
      try {
        final r = await web.window.fetch(cdn.toJS).toDart;
        if (r.ok && r.body != null) {
          // One copy streams to disk through put(), so a long surah is never held in memory;
          // the other is only counted, for the progress shown next to the surah.
          final copies = r.body!.tee().toDart;
          final saved = cache.put(cdn.toJS, web.Response(copies[0], web.ResponseInit(headers: r.headers))).toDart;
          final total = int.tryParse(r.headers.get('content-length') ?? '') ?? 0;
          final reader = copies[1].getReader() as web.ReadableStreamDefaultReader;
          var received = 0, shown = -1;
          while (true) {
            final chunk = await reader.read().toDart;
            if (chunk.done) break;
            received += (chunk.value as JSUint8Array).toDart.length;
            final percent = total > 0 ? received * 100 ~/ total : 0;
            if (percent != shown) onProgress?.call((shown = percent) / 100);
          }
          await saved;
          return;
        }
        if (r.status == 404) return;
      } catch (_) {
        // Offline or cut off: try again below.
      }
      await Future.delayed(Duration(seconds: 5 << attempt));
    }
  } catch (_) {
    // No storage (private browsing) or the quota is full: the recitation still streams.
  } finally {
    _busy.remove(cdn);
  }
}

/// Lock screen buttons go through the player. Acting on the audio element directly left the player
/// believing it was still playing, so the next play did nothing.
void bindMediaSession(AudioPlayer player) {
  final session = web.window.navigator.mediaSession;
  // The details are read by name: this version of package:web has no type for them.
  double seconds(JSObject d, String key) => (d.getProperty<JSNumber?>(key.toJS)?.toDartDouble) ?? 0;
  void on(String action, void Function(JSObject) f) {
    try {
      session.setActionHandler(action, f.toJS);
    } catch (_) {
      // Unsupported action in this browser.
    }
  }

  Duration by(JSObject d, int sign) {
    final offset = seconds(d, 'seekOffset');
    return player.position + Duration(milliseconds: (sign * (offset == 0 ? 10 : offset) * 1000).round());
  }

  on('play', (_) => player.play());
  on('pause', (_) => player.pause());
  on('previoustrack', (_) => player.seekToPrevious());
  on('nexttrack', (_) => player.seekToNext());
  on('seekbackward', (d) => player.seek(by(d, -1)));
  on('seekforward', (d) => player.seek(by(d, 1)));
  on('seekto', (d) => player.seek(Duration(milliseconds: (seconds(d, 'seekTime') * 1000).round())));
  player.sequenceStateStream.listen((s) {
    final item = s.currentSource?.tag;
    if (item is! MediaItem) return;
    session.metadata = web.MediaMetadata(web.MediaMetadataInit(
        title: item.title,
        artist: item.artist ?? '',
        artwork: [web.MediaImage(src: 'icon-512.png', sizes: '512x512', type: 'image/png')].toJS));
  });
}
