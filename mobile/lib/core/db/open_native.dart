import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/common.dart';
import 'package:sqlite3/sqlite3.dart';

/// Opens the bundled database [name] read-only, copying it out of the app package once.
Future<CommonDatabase> openBundled(String name, Future<Uint8List> Function() load) async {
  final dir = await getApplicationSupportDirectory();
  final file = File(p.join(dir.path, name));
  if (!file.existsSync()) {
    for (final f in dir.listSync().whereType<File>()) {
      if (p.basename(f.path).startsWith('content_v')) f.deleteSync();
    }
    // Rename last, so an interrupted first launch never leaves a truncated database.
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsBytes(await load(), flush: true);
    await tmp.rename(file.path);
  }
  return sqlite3.open(file.path, mode: OpenMode.readOnly);
}
