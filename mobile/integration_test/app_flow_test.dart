import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sakeenah/main.dart' as app;

/// Runs on a device or emulator with a fresh install: flutter test integration_test
/// Deliberately offline-safe: nothing here needs a server or a permission.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('first launch, every tab, and reading work without network or permissions', (tester) async {
    // The countdown and compass never settle, so wait for a widget instead.
    Future<void> waitFor(Finder f) async {
      for (var i = 0; i < 60 && f.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
      expect(f, findsWidgets);
    }

    Future<void> tap(String label) async {
      await waitFor(find.text(label));
      await tester.ensureVisible(find.text(label).last);
      await tester.tap(find.text(label).last);
      await tester.pump(const Duration(milliseconds: 700));
    }

    await app.main();
    for (final l in ['ابدأ', 'لاحقاً', 'لاحقاً', 'التالي', 'ابدأ استخدام سكينة']) {
      await tap(l);
    }
    for (final (tab, shown) in [
      ('القبلة', 'تحديد القبلة'),
      ('التذكيرات', 'تذكيراتي'),
      ('المزيد', 'أسماء الله الحسنى'),
      ('المصحف', 'سورة الفاتحة'),
    ]) {
      await tap(tab);
      await waitFor(find.text(shown));
    }
    await tap('سورة الفاتحة');
    await waitFor(find.byType(PageView));
    expect(tester.takeException(), isNull);
  });
}
