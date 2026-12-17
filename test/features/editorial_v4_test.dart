import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cekgizi/app.dart';
import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/storage/local_prefs.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/core/utils/date_format.dart';
import 'package:cekgizi/features/chat/presentation/providers/chat_providers.dart';
import 'package:cekgizi/features/chat/presentation/widgets/chat_composer.dart';
import 'package:cekgizi/features/children/presentation/providers/children_providers.dart';
import 'package:cekgizi/features/growth/domain/services/growth_trend_evaluator.dart';
import 'package:cekgizi/features/growth/presentation/providers/growth_providers.dart';
import 'package:cekgizi/features/growth/presentation/widgets/growth_banner.dart';
import 'package:cekgizi/features/growth/presentation/widgets/growth_latest_card.dart';
import 'package:cekgizi/features/meals/presentation/providers/meals_providers.dart';
import 'package:cekgizi/features/recipes/presentation/providers/recipe_providers.dart';
import 'package:cekgizi/features/recipes/presentation/widgets/recipe_featured_card.dart';
import 'package:cekgizi/shared/widgets/botanical_backdrop.dart';

import '../fakes.dart';

/// Editorial Hangat v4 (C4–C5): kunci visual Tumbuh, Resep, Akun, Tanya.
/// Tes ini hanya memeriksa kehadiran & urutan widget kunci - perilaku
/// fitur tetap diuji berkas alur masing-masing.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Tumbuh: banner menampilkan tanggal ukur & tren', (tester) async {
    final child = fakeChild();
    final latest = fakeMeasurement(id: 'm1', childId: child.id);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: GrowthBanner(
            child: child,
            latest: latest,
            trend: GrowthTrend.tracked,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('growth-banner')), findsOneWidget);
    expect(find.text(AppStrings.growthBannerTrendOk), findsOneWidget);
    expect(
      find.textContaining(
        '${AppStrings.growthBannerDateLabel} · '
        '${IdDateFormat.full(latest.measuredOn)}',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Tumbuh: kartu ukuran terakhir memanggil CTA tambah', (
    tester,
  ) async {
    final child = fakeChild();
    final latest = fakeMeasurement(id: 'm1', childId: child.id);
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: GrowthLatestCard(latest: latest, onAdd: () => tapped = true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('growth-latest-card')), findsOneWidget);
    expect(find.text(AppStrings.growthLatestCardTitle), findsOneWidget);
    await tester.tap(find.text(AppStrings.growthAddMeasurement));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });

  testWidgets('Tanya: kuota tampil sebagai pil berikon', (tester) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: ChatComposer(
            controller: controller,
            focusNode: focusNode,
            canSend: false,
            onSend: () {},
            quotaText: AppStrings.tanyaQuotaRemaining(27),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.tanyaQuotaRemaining(27)), findsOneWidget);
    expect(find.byIcon(Icons.hourglass_empty_rounded), findsOneWidget);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(const {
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
          foodLogRepositoryProvider.overrideWithValue(FakeFoodLogRepository()),
          nutritionRulesProvider.overrideWith(
            (ref) => Future.value(fakeNutritionRules()),
          ),
          chatRepositoryProvider.overrideWithValue(FakeChatRepository()),
          recipeRepositoryProvider.overrideWithValue(
            FakeRecipeRepository([
              fakeRecipe(id: 'r1', title: 'Resep Satu'),
              fakeRecipe(id: 'r2', title: 'Resep Dua'),
              fakeRecipe(id: 'r3', title: 'Resep Tiga'),
            ]),
          ),
        ],
        child: const CekGiziApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder accountScrollable() => find
      .descendant(
        of: find.byKey(const Key('account-list')),
        matching: find.byType(Scrollable),
      )
      .first;

  testWidgets('Akun: profil anak di puncak, data perangkat di bawah', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text(AppStrings.navAccount));
    await tester.pumpAndSettle();

    // Bagian profil anak berada di atas data perangkat (v4.1).
    expect(find.text(AppStrings.accountChildSection), findsOneWidget);
    expect(find.text(AppStrings.accountChildManage), findsOneWidget);

    final childTop = tester
        .getTopLeft(find.text(AppStrings.accountChildSection))
        .dy;
    final deviceTop = tester
        .getTopLeft(find.byKey(const Key('device-data-section')))
        .dy;
    expect(childTop, lessThan(deviceTop));

    await tester.scrollUntilVisible(
      find.text(AppStrings.deviceDataSection),
      240,
      scrollable: accountScrollable(),
      maxScrolls: 40,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('device-data-section')), findsOneWidget);
    expect(find.text(AppStrings.deviceDataSection), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(AppStrings.accountSettingsTitle),
      240,
      scrollable: accountScrollable(),
      maxScrolls: 40,
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.accountSettingsTitle), findsOneWidget);
    expect(find.byKey(const Key('theme-option-system')), findsOneWidget);
    expect(find.byType(SegmentedButton<ThemeMode>), findsNothing);
  });

  testWidgets('Resep: header editorial + kartu unggulan, tanpa pil anak', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text(AppStrings.navRecipe));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.recipesSubtitle), findsOneWidget);
    // Ganti anak hanya di Beranda (v4.1).
    expect(find.byKey(const Key('child-identity-pill')), findsNothing);
    expect(find.byType(PageBackdrop), findsOneWidget);
    expect(find.byType(RecipeFeaturedCard), findsOneWidget);
  });

  testWidgets('Pil identitas anak hanya di Beranda, tab lain berlatar lembut', (
    tester,
  ) async {
    await pumpApp(tester);

    const pill = Key('child-identity-pill');
    expect(find.byKey(pill), findsOneWidget);

    for (final (label, screen) in [
      (AppStrings.navMakan, 'makan'),
      (AppStrings.navRecipe, 'resep'),
      (AppStrings.navGrowth, 'tumbuh'),
      (AppStrings.navAccount, 'akun'),
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(
        find.byKey(pill),
        findsNothing,
        reason: 'pil anak tidak boleh muncul di $screen',
      );
      expect(
        find.byType(PageBackdrop),
        findsWidgets,
        reason: 'latar dekoratif hilang di $screen',
      );
    }

    await tester.tap(find.text(AppStrings.navHome));
    await tester.pumpAndSettle();
    expect(find.byKey(pill), findsOneWidget);
  });
}
