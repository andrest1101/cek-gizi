import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/meals/presentation/widgets/plate_scan_guide.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpGuide(
    WidgetTester tester, {
    required Brightness brightness,
    double size = 288,
    bool disableAnimations = false,
  }) async {
    if (disableAnimations) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: brightness == Brightness.dark
            ? ThemeMode.dark
            : ThemeMode.light,
        home: Scaffold(
          backgroundColor: AppTheme.paletteOf(brightness).textPrimary,
          body: Center(child: PlateScanGuide(size: size)),
        ),
      ),
    );
  }

  for (final brightness in [Brightness.light, Brightness.dark]) {
    testWidgets(
      'PlateScanGuide rapi di ukuran kecil–besar (${brightness.name})',
      (tester) async {
        for (final size in const [96.0, 160.0, 288.0]) {
          await pumpGuide(tester, brightness: brightness, size: size);
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull);
          expect(find.byType(CustomPaint), findsWidgets);
        }
      },
    );
  }

  testWidgets('PlateScanGuide menghormati kurangi animasi', (tester) async {
    await pumpGuide(
      tester,
      brightness: Brightness.light,
      disableAnimations: true,
    );
    // Tanpa animasi berulang, seluruh frame bisa selesai tenang.
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(PlateScanGuide), findsOneWidget);
  });
}
