import 'package:just_audio/just_audio.dart';

/// Native apps stream from the CDN or play their own downloads.
Uri webAudioUri(String cdn) => Uri.parse(cdn);
Future<void> keepOffline(String cdn, {void Function(double)? onProgress}) async {}
Future<Set<String>> storedOffline() async => const {};
Set<String> downloadingOffline() => const {};
void bindMediaSession(AudioPlayer player) {}
