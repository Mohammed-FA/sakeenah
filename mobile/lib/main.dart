import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/db/content_db.dart';
import 'core/notify/alerts.dart';
import 'core/settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final (name, file) in const [('Tajawal', 'Tajawal-OFL'), ('Amiri Quran', 'AmiriQuran-OFL')]) {
      yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString('assets/fonts/$file.txt'));
    }
  });
  try {
    if (!kIsWeb) {
      await JustAudioBackground.init(
        androidNotificationChannelId: 'com.sakeenah.audio',
        androidNotificationChannelName: 'تلاوة القرآن',
        androidNotificationIcon: 'drawable/ic_notification',
        androidNotificationOngoing: true);
    }
  } catch (e) {
    debugPrint('background audio unavailable: $e');
  }
  // Everything awaited here is local; the network is never touched before the first frame.
  final (prefs, content, _) =
      await (SharedPreferences.getInstance(), ContentDb.open(), refreshTimeZone()).wait;
  runApp(ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs), contentProvider.overrideWithValue(content)],
      child: const SakeenahApp()));
}
