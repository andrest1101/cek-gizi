import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/growth/domain/entities/anthropometry_index.dart';
import 'package:cekgizi/features/growth/presentation/providers/growth_providers.dart';
import 'package:cekgizi/features/growth/presentation/widgets/chart_error_card.dart';
import 'package:cekgizi/features/growth/presentation/widgets/growth_chart.dart';

import '../../fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpCard(
    WidgetTester tester, {
    required VoidCallback onRetry,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: ChartErrorCard(onRetry: onRetry),
          ),
        ),
      ),
    );
  }

  testWidgets('ChartErrorCard menampilkan pesan + coba lagi yang bisa ditekan', (
    tester,
  ) async {
    var retries = 0;
    await pumpCard(tester, onRetry: () => retries++);

    expect(find.text(AppStrings.growthReferenceError), findsOneWidget);
    expect(find.text(AppStrings.retry), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off_rounded), findsOneWidget);
    final retrySize = tester.getSize(
      find.widgetWithText(TextButton, AppStrings.retry),
    );
    expect(retrySize.height, greaterThanOrEqualTo(48));

    await tester.tap(find.text(AppStrings.retry));
    await tester.pump();
    expect(retries, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ChartErrorCard aman di 360dp @1,3', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpCard(tester, onRetry: () {});
    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.growthReferenceError), findsOneWidget);
  });

  testWidgets('GrowthChart memakai ChartErrorCard saat tabel rujukan gagal', (
    tester,
  ) async {
    final child = fakeChild();
    final measurement = fakeMeasurement(id: 'm1', childId: child.id);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          permenkesTablesProvider.overrideWith(
            (ref) => Future<FakeAnthropometryTables>.error(
              StateError('tables unavailable'),
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SizedBox(
              height: 300,
              child: GrowthChart(
                child: child,
                measurements: [measurement],
                index: AnthropometryIndex.haz,
                semanticsLabel: 'Grafik pertumbuhan.',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ChartErrorCard), findsOneWidget);
    expect(find.text(AppStrings.growthReferenceError), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
