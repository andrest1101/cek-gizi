import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cekgizi/app.dart';
import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/storage/local_prefs.dart';
import 'package:cekgizi/features/chat/presentation/providers/chat_providers.dart';
import 'package:cekgizi/features/children/presentation/providers/children_providers.dart';
import 'package:cekgizi/features/growth/presentation/providers/growth_providers.dart';
import 'package:cekgizi/features/home/presentation/widgets/app_nav_bar.dart';
import 'package:cekgizi/features/meals/presentation/providers/meals_providers.dart';

import '../fakes.dart';

/// Tablet & landscape: konten dibatasi 720dp, tidak overflow, dan nav bar
/// tetap settinggi isinya (bukan setinggi layar).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final cases = <(String, Size, double, Brightness)>[
    ('tablet portrait', const Size(800, 1280), 1.0, Brightness.light),
    ('tablet landscape', const Size(1024, 768), 1.0, Brightness.light),
    ('landscape @1.3 dark', const Size(1024, 768), 1.3, Brightness.dark),
  ];

  Future<void> pumpApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_completed': true,
      'consent_version_accepted': '3',
      'auth_gate_dismissed': true,
    });
    final prefs = await LocalPrefs.load();
    final child = fakeChild();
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
          foodLogRepositoryProvider.overrideWithValue(
            FakeFoodLogRepository(),
          ),
          nutritionRulesProvider.overrideWith(
            (ref) => Future.value(fakeNutritionRules()),
          ),
          chatRepositoryProvider.overrideWithValue(FakeChatRepository()),
        ],
        child: const CekGiziApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (label, size, scale, brightness) in cases) {
    testWidgets('tab utama di $label', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await pumpApp(tester);
      expect(tester.takeException(), isNull);
      // Regresi: ContentFrame pernah membuat bilah navigasi setinggi layar.
      expect(tester.getSize(find.byType(AppNavBar)).height, lessThan(120));

      Future<void> checkTab(String navLabel, Key listKey) async {
        await tester.tap(find.text(navLabel));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byKey(listKey)).width,
          lessThanOrEqualTo(720.0),
          reason: '$navLabel melebar melebihi frame konten',
        );
      }

      await checkTab(AppStrings.navMakan, const Key('makan-list'));
      await checkTab(AppStrings.navRecipe, const Key('recipes-list'));
      await checkTab(AppStrings.navGrowth, const Key('growth-list'));
      await checkTab(AppStrings.navAccount, const Key('account-list'));
      await checkTab(AppStrings.navHome, const Key('home-list'));
    });
  }
}
