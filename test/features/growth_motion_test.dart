import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/core/theme/app_motion.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/growth/domain/entities/anthropometry_index.dart';
import 'package:cekgizi/features/growth/presentation/providers/growth_providers.dart';
import 'package:cekgizi/features/growth/presentation/widgets/growth_chart.dart';

import '../fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpChart(
    WidgetTester tester, {
    required bool reduceMotion,
  }) async {
    final child = fakeChild();
    final measurement = fakeMeasurement(
      id: 'm1',
      childId: child.id,
      ageMonths: 12,
      lengthHeightCm: 72,
      weightKg: 8.2,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          permenkesTablesProvider.overrideWith(
            (ref) => Future.value(const FakeAnthropometryTables()),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(360, 640),
              disableAnimations: reduceMotion,
            ),
            child: Scaffold(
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
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('grafik memakai animasi normal saat gerak diizinkan', (
    tester,
  ) async {
    await pumpChart(tester, reduceMotion: false);
    final chart = tester.widget<LineChart>(find.byType(LineChart));
    expect(chart.duration, AppMotion.normal);
    expect(chart.curve, AppMotion.easeOutCubic);
    expect(tester.takeException(), isNull);
  });

  testWidgets('grafik langsung final saat kurangi animasi', (tester) async {
    await pumpChart(tester, reduceMotion: true);
    final chart = tester.widget<LineChart>(find.byType(LineChart));
    expect(chart.duration, Duration.zero);
    expect(tester.takeException(), isNull);
  });
}
