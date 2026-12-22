import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cekgizi/app.dart';
import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/storage/local_prefs.dart';
import 'package:cekgizi/features/children/presentation/providers/children_providers.dart';
import 'package:cekgizi/features/growth/presentation/providers/growth_providers.dart';
import 'package:cekgizi/features/growth/presentation/widgets/zscore_summary_strip.dart';
import 'package:cekgizi/features/meals/presentation/providers/meals_providers.dart';

import '../fakes.dart';

/// Grafik harus menjelaskan sumbu X/Y dan memberi tahu cara melihat detail.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('grafik Tumbuh menampilkan judul sumbu & hint ketuk', (
    tester,
  ) async {
    final child = fakeChild();
    SharedPreferences.setMockInitialValues({
      'onboarding_completed': true,
      'consent_version_accepted': '3',
      'auth_gate_dismissed': true,
    });
    final prefs = await LocalPrefs.load();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localPrefsProvider.overrideWithValue(prefs),
          childRepositoryProvider.overrideWithValue(
            FakeChildRepository([child]),
          ),
          growthRepositoryProvider.overrideWithValue(
            FakeGrowthRepository([
              fakeMeasurement(id: 'm1', childId: child.id),
            ]),
          ),
          permenkesTablesProvider.overrideWith(
            (ref) => Future.value(const FakeAnthropometryTables()),
          ),
          foodLogRepositoryProvider.overrideWithValue(FakeFoodLogRepository()),
          nutritionRulesProvider.overrideWith(
            (ref) => Future.value(fakeNutritionRules()),
          ),
        ],
        child: const CekGiziApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.navGrowth));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(find.text(AppStrings.growthChartTitle), findsOneWidget);
    expect(find.text(AppStrings.growthAxisXAge), findsOneWidget);
    expect(find.text(AppStrings.growthAxisYHeight), findsOneWidget);
    expect(find.text(AppStrings.growthChartHintCaption), findsOneWidget);
    // Pemilih rentang grafik sengaja dihapus: jendela mengikuti data anak.
    expect(find.text('3 bln'), findsNothing);
    expect(find.text('Semua'), findsNothing);

    // Ganti indeks ke berat: sumbu, pil nilai, dan bacaan ikut berganti.
    final weightTab = find.descendant(
      of: find.byType(ZScoreSummaryStrip),
      matching: find.text(AppStrings.growthTabWeightShort),
    );
    await tester.ensureVisible(weightTab);
    await tester.pumpAndSettle();
    await tester.tap(weightTab);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.growthAxisYWeight), findsOneWidget);
    expect(find.byKey(const Key('growth-chart-reading')), findsOneWidget);
  });

  testWidgets(
    'kartu kesimpulan & bacaan grafik tampil deterministik untuk dua ukuran',
    (tester) async {
      final child = fakeChild();
      SharedPreferences.setMockInitialValues({
        'onboarding_completed': true,
        'consent_version_accepted': '3',
        'auth_gate_dismissed': true,
      });
      final prefs = await LocalPrefs.load();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            localPrefsProvider.overrideWithValue(prefs),
            childRepositoryProvider.overrideWithValue(
              FakeChildRepository([child]),
            ),
            growthRepositoryProvider.overrideWithValue(
              FakeGrowthRepository([
                fakeMeasurement(
                  id: 'm1',
                  childId: child.id,
                  measuredOn: DateTime(2026, 9, 1),
                  weightKg: 7.6,
                ),
                fakeMeasurement(
                  id: 'm2',
                  childId: child.id,
                  measuredOn: DateTime(2026, 10, 1),
                  weightKg: 8.2,
                ),
              ]),
            ),
            permenkesTablesProvider.overrideWith(
              (ref) => Future.value(const FakeAnthropometryTables()),
            ),
            foodLogRepositoryProvider.overrideWithValue(
              FakeFoodLogRepository(),
            ),
            nutritionRulesProvider.overrideWith(
              (ref) => Future.value(fakeNutritionRules()),
            ),
          ],
          child: const CekGiziApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.navGrowth));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('growth-conclusion-card')), findsOneWidget);
      expect(find.text(AppStrings.growthConclusionGoodTitle), findsOneWidget);

      final growthScroll = find.descendant(
        of: find.byKey(const Key('growth-list')),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('growth-chart-reading')),
        -160,
        scrollable: growthScroll,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('growth-chart-reading')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('growth-chart-reading')),
          matching: find.text(AppStrings.statusNormalBody),
        ),
        findsOneWidget,
      );
      expect(find.text(AppStrings.growthAxisXAge), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('grafik menampilkan seluruh ukuran tanpa pemilih rentang', (
    tester,
  ) async {
    final child = fakeChild();
    SharedPreferences.setMockInitialValues({
      'onboarding_completed': true,
      'consent_version_accepted': '3',
      'auth_gate_dismissed': true,
    });
    final prefs = await LocalPrefs.load();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localPrefsProvider.overrideWithValue(prefs),
          childRepositoryProvider.overrideWithValue(
            FakeChildRepository([child]),
          ),
          growthRepositoryProvider.overrideWithValue(
            FakeGrowthRepository([
              fakeMeasurement(
                id: 'm1',
                childId: child.id,
                measuredOn: DateTime(2026, 1, 10),
                weightKg: 7.1,
              ),
              fakeMeasurement(
                id: 'm2',
                childId: child.id,
                measuredOn: DateTime(2026, 6, 10),
                weightKg: 7.8,
              ),
              fakeMeasurement(
                id: 'm3',
                childId: child.id,
                measuredOn: DateTime(2026, 10, 10),
                weightKg: 8.4,
              ),
            ]),
          ),
          permenkesTablesProvider.overrideWith(
            (ref) => Future.value(const FakeAnthropometryTables()),
          ),
          foodLogRepositoryProvider.overrideWithValue(FakeFoodLogRepository()),
          nutritionRulesProvider.overrideWith(
            (ref) => Future.value(fakeNutritionRules()),
          ),
        ],
        child: const CekGiziApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.navGrowth));
    await tester.pumpAndSettle();

    final growthScroll = find.descendant(
      of: find.byKey(const Key('growth-list')),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text(AppStrings.growthChartTitle),
      -160,
      scrollable: growthScroll,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('3 bln'), findsNothing);
    expect(find.text('6 bln'), findsNothing);
    expect(find.text('1 thn'), findsNothing);
    expect(find.text('Semua'), findsNothing);
    expect(find.text(AppStrings.growthTrendHint), findsNothing);
  });
}
