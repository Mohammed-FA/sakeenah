import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../notify/default_reminders.dart';
import '../notify/planner.dart';

part 'user_db.g.dart';

/// Reminder texts: bundled rows (id `b…`) until the server provides its own.
class RemoteReminders extends Table {
  TextColumn get id => text()();
  TextColumn get category => text()();
  TextColumn get titleAr => text()();
  TextColumn get bodyAr => text()();
  TextColumn get titleEn => text().nullable()();
  TextColumn get bodyEn => text().nullable()();
  TextColumn get icon => text().withDefault(const Constant('bell'))();
  TextColumn get sound => text().withDefault(const Constant('default'))();
  IntColumn get priority => integer().withDefault(const Constant(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get startAt => dateTime().nullable()();
  DateTimeColumn get expireAt => dateTime().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PersonalReminderRow')
class PersonalReminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  IntColumn get minute => integer()();
  IntColumn get days => integer().withDefault(const Constant(127))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  TextColumn get route => text().withDefault(const Constant('/reminders'))();
  TextColumn get icon => text().withDefault(const Constant('bell'))();
}

/// kind: bookmark (a verse) | page (of the mushaf) | ayah | dhikr | name
class Favorites extends Table {
  TextColumn get kind => text()();
  IntColumn get ref => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  @override
  Set<Column> get primaryKey => {kind, ref};
}

/// Holds delivered and upcoming messages; the UI shows only rows whose time has come.
class Inbox extends Table {
  TextColumn get id => text()();
  DateTimeColumn get at => dateTime()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get route => text()();
  TextColumn get category => text().withDefault(const Constant(''))();
  BoolColumn get read => boolean().withDefault(const Constant(false))();

  /// True for rows generated from the local schedule, which replanning may replace.
  BoolColumn get planned => boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {id};
}

class TasbeehSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get phrase => text()();
  IntColumn get count => integer()();
  DateTimeColumn get at => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('DhikrProgressRow')
class DhikrProgress extends Table {
  IntColumn get dhikr => integer()();
  TextColumn get day => text()();
  IntColumn get done => integer()();
  @override
  Set<Column> get primaryKey => {dhikr, day};
}

class KeyValues extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [RemoteReminders, PersonalReminders, Favorites, Inbox, TasbeehSessions, DhikrProgress, KeyValues])
class UserDb extends _$UserDb {
  UserDb([QueryExecutor? e]) : super(e ?? 
            driftDatabase(
                name: 'sakeenah_user',
                web: DriftWebOptions(sqlite3Wasm: Uri.parse('sqlite3.wasm'), driftWorker: Uri.parse('drift_worker.js'))));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(onCreate: (m) async {
        await m.createAll();
        await batch((b) {
          b.insertAll(remoteReminders, defaultReminders.map(reminderRow));
          PersonalRemindersCompanion r(String t, String body, int min, String icon, String route, {int days = 127, bool on = true}) =>
              PersonalRemindersCompanion.insert(
                  title: t, body: body, minute: min, icon: Value(icon), route: Value(route), days: Value(days), enabled: Value(on));
          b.insertAll(personalReminders, [
            r('أذكار الصباح', 'حان وقت أذكار الصباح.', 7 * 60, 'sunrise', '/adhkar/morning'),
            r('أذكار المساء', 'حان وقت أذكار المساء.', 17 * 60, 'moon', '/adhkar/evening'),
            r('قراءة القرآن اليومية', 'لا تنسَ قراءة وردك اليومي من القرآن.', 20 * 60, 'quran', '/quran'),
            r('قيام الليل', 'اجعل لك نصيباً من قيام الليل.', 2 * 60 + 30, 'star', '/reminders', on: false),
            // Sunday and Wednesday evenings, ahead of the Monday and Thursday fasts.
            r('صيام الاثنين والخميس', 'غداً من أيام الصيام المستحبة.', 20 * 60 + 30, 'calendar', '/reminders',
                days: 1 << 6 | 1 << 2, on: false),
          ]);
        });
      });

  Future<String?> kv(String k) async =>
      (await (select(keyValues)..where((t) => t.key.equals(k))).getSingleOrNull())?.value;
  Future<void> setKv(String k, String v) =>
      into(keyValues).insertOnConflictUpdate(KeyValuesCompanion.insert(key: k, value: v));

  Future<List<ReminderMessage>> messages() async => [
        for (final r in await select(remoteReminders).get())
          ReminderMessage(
              id: r.id,
              category: r.category,
              titleAr: r.titleAr,
              bodyAr: r.bodyAr,
              titleEn: r.titleEn,
              bodyEn: r.bodyEn,
              icon: r.icon,
              sound: r.sound,
              priority: r.priority,
              sortOrder: r.sortOrder,
              startAt: r.startAt,
              expireAt: r.expireAt)
      ];

  Stream<Set<int>> watchFavorites(String kind) => (select(favorites)
        ..where((t) => t.kind.equals(kind))
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
      .watch()
      .map((r) => {for (final f in r) f.ref});

  Future<void> toggleFavorite(String kind, int ref) async {
    final n = await (delete(favorites)..where((t) => t.kind.equals(kind) & t.ref.equals(ref))).go();
    if (n == 0) await into(favorites).insert(FavoritesCompanion.insert(kind: kind, ref: ref));
  }

  Stream<List<InboxData>> watchInbox() => (select(inbox)..orderBy([(t) => OrderingTerm.desc(t.at)])).watch();

  /// Swaps the future part of the inbox for a new plan; what already fired is kept for 30 days.
  Future<void> replacePlannedInbox(List<InboxCompanion> rows, DateTime now) => transaction(() async {
        await (delete(inbox)
              ..where((t) =>
                  (t.planned.equals(true) & t.at.isBiggerThanValue(now)) |
                  t.at.isSmallerThanValue(now.subtract(const Duration(days: 30)))))
            .go();
        await batch((b) => b.insertAll(inbox, rows, mode: InsertMode.insertOrIgnore));
      });
}

RemoteRemindersCompanion reminderRow(ReminderMessage m) => RemoteRemindersCompanion.insert(
    id: m.id,
    category: m.category,
    titleAr: m.titleAr,
    bodyAr: m.bodyAr,
    titleEn: Value(m.titleEn),
    bodyEn: Value(m.bodyEn),
    icon: Value(m.icon),
    sound: Value(m.sound),
    priority: Value(m.priority),
    sortOrder: Value(m.sortOrder),
    startAt: Value(m.startAt),
    expireAt: Value(m.expireAt));

final userDbProvider = Provider<UserDb>((ref) {
  final db = UserDb();
  ref.onDispose(db.close);
  return db;
});
final favoritesProvider =
    StreamProvider.family<Set<int>, String>((ref, kind) => ref.watch(userDbProvider).watchFavorites(kind));
final inboxProvider = StreamProvider<List<InboxData>>((ref) => ref.watch(userDbProvider).watchInbox());
final personalProvider = StreamProvider<List<PersonalReminderRow>>((ref) {
  final db = ref.watch(userDbProvider);
  return db.select(db.personalReminders).watch();
});
