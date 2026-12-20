import 'dart:typed_data';

import 'package:sqlite3/wasm.dart';

/// The browser has no files, so the database is read into memory at each start.
Future<CommonDatabase> openBundled(String name, Future<Uint8List> Function() load) async {
  final (sqlite, bytes) = await (WasmSqlite3.loadFromUrl(Uri.parse('sqlite3.wasm')), load()).wait;
  final fs = InMemoryFileSystem();
  fs.xOpen(Sqlite3Filename('/$name'), SqlFlag.SQLITE_OPEN_READWRITE | SqlFlag.SQLITE_OPEN_CREATE).file
    ..xWrite(bytes, 0)
    ..xClose();
  sqlite.registerVirtualFileSystem(fs, makeDefault: true);
  return sqlite.open('/$name', mode: OpenMode.readOnly);
}
