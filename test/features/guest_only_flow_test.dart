import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cekgizi/app.dart';
import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/storage/local_prefs.dart';
import 'package:cekgizi/features/children/domain/entities/child_profile.dart';
import 'package:cekgizi/features/children/presentation/providers/children_providers.dart';
import 'package:cekgizi/features/chat/presentation/providers/chat_providers.dart';
import 'package:cekgizi/features/growth/presentation/providers/growth_providers.dart';
import 'package:cekgizi/features/meals/presentation/providers/meals_providers.dart';

import '../fakes.dart';

/// Guest-only: setelah consent langsung ke Beranda, tanpa gerbang/login.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpApp(
    WidgetTester tester, {
    List<ChildProfile> children = const [],
  }) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_completed': true,
      'consent_version_accepted': '3',
    });
    final prefs = await LocalPrefs.load();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localPrefsProvider.overrideWithValue(prefs),
          childRepositoryProvider.overrideWithValue(
            FakeChildRepository(children),
          ),
          growthRepositoryProvider.overrideWithValue(
            FakeGrowthRepository(const []),
          ),
          permenkesTablesProvider.overrideWith(
            (ref) => Future.value(const FakeAnthropometryTables()),
          ),
          foodLogRepositoryProvider.overrideWithValue(
            FakeFoodLogRepository(const []),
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

  testWidgets('setelah consent langsung ke Beranda tanpa gerbang login', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text(AppStrings.authWelcomeTitle), findsNothing);
    expect(find.byKey(const Key('home-backup-strip')), findsNothing);
    expect(find.text(AppStrings.childEmptyTitle), findsOneWidget);
  });

  testWidgets('tab Akun tidak menawarkan masuk/daftar/Google', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text(AppStrings.navAccount));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('device-data-section')), findsOneWidget);
    expect(find.text(AppStrings.deviceDataTitle), findsOneWidget);
    expect(find.text(AppStrings.authAccountSecureAction), findsNothing);
    expect(find.text(AppStrings.authAccountSignInOther), findsNothing);
    expect(find.text(AppStrings.authRegisterGoogleAction), findsNothing);
  });

  testWidgets('cadangan data hanya ditampilkan pada tab Akun, bukan Beranda', (
    tester,
  ) async {
    await pumpApp(tester, children: [fakeChild()]);

    expect(find.byKey(const Key('home-backup-strip')), findsNothing);
    expect(find.byKey(const Key('home-backup-tip')), findsNothing);
    await tester.tap(find.text(AppStrings.navAccount));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('device-data-section')), findsOneWidget);
    expect(find.text(AppStrings.deviceDataExportAction), findsOneWidget);
    // Kartu cadangan ringkas: tanpa badge/paragraf/hint format.
    expect(find.text('Tanpa akun'), findsNothing);
    expect(find.text(AppStrings.deviceDataExportHint), findsNothing);
    expect(
      tester.getSize(find.byKey(const Key('device-data-section'))).height,
      lessThanOrEqualTo(230),
    );

    // Detail format JSON/CSV pindah ke sheet ekspor.
    await tester.scrollUntilVisible(
      find.byKey(const Key('device-data-export')),
      200,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('account-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('device-data-export')));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.deviceDataExportHint), findsOneWidget);
  });
}
