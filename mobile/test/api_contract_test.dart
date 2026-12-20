import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakeenah/core/db/user_db.dart';
import 'package:sakeenah/core/settings.dart';
import 'package:sakeenah/core/sync/sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The real client against a running server:
/// flutter test test/api_contract_test.dart --dart-define=API_BASE_URL=http://localhost:5080
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('syncs, registers, recovers from a lost registration and deletes it', () async {
    HttpOverrides.global = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('sakeenah/native'), (_) async => null);
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    final db = UserDb(NativeDatabase.memory());
    final c = ProviderContainer(overrides: [
      prefsProvider.overrideWithValue(await SharedPreferences.getInstance()),
      userDbProvider.overrideWithValue(db),
    ]);
    final sync = c.read(syncProvider.notifier), store = c.read(secureStorageProvider);

    await sync.sync(force: true);
    expect(c.read(syncProvider), SyncState.ok);
    expect(await db.messages(), isNotEmpty);
    expect(int.parse((await db.kv('syncVersion'))!), greaterThan(0));
    expect(await db.kv('schedules'), contains('intervalMinutes'));
    final id = await store.read(key: 'installationId');
    expect(id, isNotNull);

    await sync.sendPushToken('contract-test-token-$id');
    await sync.sync(force: true); // answered with 304
    expect(c.read(syncProvider), SyncState.ok);

    await store.write(key: 'installationSecret', value: 'no longer valid');
    await sync.sync(force: true);
    expect(await store.read(key: 'installationId'), isNull);
    await sync.sync(force: true);
    expect(await store.read(key: 'installationId'), isNot(anyOf(isNull, id)));

    expect(await sync.deleteRegistration(), isTrue);
    c.read(settingsProvider.notifier).set({'unregistered': true});
    await sync.sync(force: true);
    expect(await store.read(key: 'installationId'), isNull, reason: 'a deleted device stays deleted');
    c.dispose();
    await db.close();
  }, skip: apiBaseUrl.isEmpty ? 'needs a running API' : false);
}
