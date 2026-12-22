import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cekgizi/app.dart';
import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/storage/local_prefs.dart';
import 'package:cekgizi/features/chat/presentation/providers/chat_providers.dart';
import 'package:cekgizi/features/children/domain/entities/child_profile.dart';
import 'package:cekgizi/features/children/presentation/providers/children_providers.dart';
import 'package:cekgizi/features/growth/domain/entities/growth_measurement.dart';
import 'package:cekgizi/features/growth/presentation/providers/growth_providers.dart';
import 'package:cekgizi/features/meals/presentation/providers/meals_providers.dart';
import 'package:cekgizi/features/meals/presentation/widgets/piring_tips_card.dart';
import 'package:cekgizi/features/meals/presentation/widgets/week_strip.dart';
import 'package:cekgizi/shared/widgets/child_switcher.dart';
import 'package:cekgizi/shared/widgets/motion/pulse_once.dart';
import 'package:cekgizi/shared/widgets/motion/staggered_reveal.dart';

import '../fakes.dart';

/// UX-4: Beranda 3 blok & riwayat Tumbuh berbentuk accordion.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<LocalPrefs> prefs() async {
    SharedPreferences.setMockInitialValues({
      'onboarding_completed': true,
      'consent_version_accepted': '3',
      'auth_gate_dismissed': true,
    });
    return LocalPrefs.load();
  }

  Future<void> pumpApp(
    WidgetTester tester, {
    required ChildProfile child,
    List<GrowthMeasurement> measurements = const [],
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localPrefsProvider.overrideWithValue(await prefs()),
          childRepositoryProvider.overrideWithValue(
            FakeChildRepository([child]),
          ),
          growthRepositoryProvider.overrideWithValue(
            FakeGrowthRepository(measurements),
          ),
          permenkesTablesProvider.overrideWith(
            (ref) => Future.value(const FakeAnthropometryTables()),
          ),
          foodLogRepositoryProvider.overrideWithValue(FakeFoodLogRepository()),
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

  testWidgets(
    'Beranda: editorial portrait, Piring hero, tips, no backup strip',
    (tester) async {
      await pumpApp(tester, child: fakeChild());

      expect(find.text(AppStrings.piringTitle.toUpperCase()), findsOneWidget);
      expect(find.byType(HomeWeekChips), findsOneWidget);
      expect(find.byType(StaggeredReveal), findsNWidgets(3));
      expect(find.byKey(const Key('home-hero-portrait')), findsOneWidget);
      expect(find.byKey(const Key('home-backup-strip')), findsNothing);
      expect(find.byKey(const Key('home-backup-tip')), findsNothing);
      // Identitas pindah ke header, bukan kartu berdiri sendiri.
      expect(find.byType(ChildSwitcherCard), findsNothing);
      // Tips tetap tampil, tetapi sebagai baris di dalam blok tumbuh.
      expect(find.byType(PiringTipsCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Tumbuh: detail pengukuran terbuka saat baris diketuk', (
    tester,
  ) async {
    final child = fakeChild();
    await pumpApp(
      tester,
      child: child,
      measurements: [fakeMeasurement(id: 'm1', childId: child.id)],
    );

    await tester.tap(find.text(AppStrings.navGrowth));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('growth-chart-reveal')), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byKey(const Key('growth-latest-card')),
        matching: find.byType(PulseOnce),
      ),
      findsOneWidget,
    );

    final growthList = find.byKey(const Key('growth-list'));
    final growthScroll = find.descendant(
      of: growthList,
      matching: find.byType(Scrollable),
    );
    final row = find.text('8,2 kg · 72,0 cm');
    await tester.scrollUntilVisible(row, 200, scrollable: growthScroll);
    await tester.pumpAndSettle();

    final tile = find.byKey(const ValueKey('measurement-m1'));
    expect(
      find.ancestor(of: tile, matching: find.byType(StaggeredReveal)),
      findsOneWidget,
    );
    final chevron = find.descendant(
      of: tile,
      matching: find.byType(AnimatedRotation),
    );
    expect(tester.widget<AnimatedRotation>(chevron).turns, 0);

    expect(find.text(AppStrings.actionEdit), findsNothing);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.actionEdit), findsOneWidget);
    expect(find.text(AppStrings.actionDelete), findsOneWidget);
    expect(tester.widget<AnimatedRotation>(chevron).turns, 0.5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tumbuh: pil riwayat memakai status terburuk, bukan hanya HAZ', (
    tester,
  ) async {
    final child = fakeChild();
    await pumpApp(
      tester,
      child: child,
      measurements: [
        fakeMeasurement(
          id: 'm1',
          childId: child.id,
          haz: 'normal',
          waz: 'normal',
          whz: 'wasting',
        ),
      ],
    );

    await tester.tap(find.text(AppStrings.navGrowth));
    await tester.pumpAndSettle();

    final row = find.text('8,2 kg · 72,0 cm');
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.descendant(
        of: find.byKey(const Key('growth-list')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();

    final tile = find.byKey(const ValueKey('measurement-m1'));
    expect(
      find.descendant(
        of: tile,
        matching: find.text(AppStrings.officialCategoryWhz['wasting']!),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
