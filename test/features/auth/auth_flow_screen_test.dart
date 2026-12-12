import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cekgizi/app.dart';
import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/storage/local_prefs.dart';
import 'package:cekgizi/features/auth/domain/failures/auth_failure.dart';
import 'package:cekgizi/features/auth/presentation/providers/auth_providers.dart';
import 'package:cekgizi/features/chat/presentation/providers/chat_providers.dart';
import 'package:cekgizi/features/children/presentation/providers/children_providers.dart';
import 'package:cekgizi/features/growth/presentation/providers/growth_providers.dart';
import 'package:cekgizi/features/meals/presentation/providers/meals_providers.dart';

import '../../fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<LocalPrefs> prefsFor(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    return LocalPrefs.load();
  }

  Future<FakeAuthRepository> pumpApp(
    WidgetTester tester, {
    required Map<String, Object> prefsValues,
    FakeAuthRepository? auth,
  }) async {
    final repository = auth ?? FakeAuthRepository();
    addTearDown(repository.dispose);
    final prefs = await prefsFor(prefsValues);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localPrefsProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(repository),
          childRepositoryProvider.overrideWithValue(FakeChildRepository()),
          growthRepositoryProvider.overrideWithValue(FakeGrowthRepository()),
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
    return repository;
  }

  Map<String, Object> consentPrefs({bool guest = false}) => {
    'onboarding_completed': true,
    'consent_version_accepted': '2',
    if (guest) 'auth_gate_dismissed': true,
  };

  Future<void> tapInGate(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('auth-gate-list')),
            matching: find.byType(Scrollable),
          )
          .first,
      maxScrolls: 20,
    );
    await tester.pumpAndSettle();
    await tester.tap(finder);
  }

  Future<void> enterOtp(WidgetTester tester) async {
    await tester.enterText(find.byKey(const ValueKey('otp-digit-0')), '123456');
    await tester.pump();
  }

  testWidgets('setelah consent, gate tampil untuk sesi anonim', (tester) async {
    await pumpApp(tester, prefsValues: consentPrefs());

    expect(find.text(AppStrings.authWelcomeTitle), findsOneWidget);
    expect(find.byKey(const Key('auth-gate-guest')), findsOneWidget);
    expect(find.text(AppStrings.navAccount), findsNothing);
  });

  testWidgets('lanjut sebagai tamu masuk Beranda dan gate tidak tampil lagi', (
    tester,
  ) async {
    final repository = await pumpApp(tester, prefsValues: consentPrefs());

    await tester.tap(find.byKey(const Key('auth-gate-guest')));
    await tester.pumpAndSettle();

    expect(repository.anonymousCalls, greaterThan(0));
    expect(find.text(AppStrings.childEmptyTitle), findsOneWidget);
    expect(find.text(AppStrings.navAccount), findsOneWidget);
  });

  testWidgets('pengguna tamu sebelumnya langsung ke Beranda', (tester) async {
    await pumpApp(tester, prefsValues: consentPrefs(guest: true));

    expect(find.text(AppStrings.authWelcomeTitle), findsNothing);
    expect(find.text(AppStrings.childEmptyTitle), findsOneWidget);
  });

  testWidgets('pengguna tertaut melewati gate', (tester) async {
    await pumpApp(
      tester,
      prefsValues: consentPrefs(),
      auth: FakeAuthRepository(anonymous: false, email: 'ibu@contoh.id'),
    );

    expect(find.text(AppStrings.authWelcomeTitle), findsNothing);
    expect(find.text(AppStrings.childEmptyTitle), findsOneWidget);
  });

  testWidgets('daftar email menautkan sesi lalu masuk Beranda', (tester) async {
    final repository = await pumpApp(tester, prefsValues: consentPrefs());

    await tapInGate(tester, find.text(AppStrings.authWelcomeRegisterAction));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.authRegisterTitle), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('auth-email-field')),
      'ibu@contoh.id',
    );
    await tester.tap(find.byKey(const Key('auth-send-code')));
    await tester.pumpAndSettle();

    expect(repository.lastLinkEmail, 'ibu@contoh.id');
    expect(find.text(AppStrings.authOtpLinkTitle), findsOneWidget);

    await enterOtp(tester);
    await tester.tap(find.byKey(const Key('otp-verify-button')));
    await tester.pumpAndSettle();

    expect(repository.isAnonymous, isFalse);
    expect(find.text(AppStrings.childEmptyTitle), findsOneWidget);
  });

  testWidgets('masuk email memakai OTP untuk akun lama', (tester) async {
    final repository = await pumpApp(tester, prefsValues: consentPrefs());

    await tapInGate(tester, find.byKey(const Key('auth-gate-email')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('auth-email-field')),
      'lama@contoh.id',
    );
    await tester.tap(find.byKey(const Key('auth-send-code')));
    await tester.pumpAndSettle();

    expect(repository.lastSignInEmail, 'lama@contoh.id');
    expect(repository.signOutCalls, greaterThan(0));
    expect(find.text(AppStrings.authOtpSignInTitle), findsOneWidget);

    await enterOtp(tester);
    await tester.tap(find.byKey(const Key('otp-verify-button')));
    await tester.pumpAndSettle();

    expect(repository.isAnonymous, isFalse);
    expect(find.text(AppStrings.childEmptyTitle), findsOneWidget);
  });

  testWidgets('email tidak valid tetap di layar masuk', (tester) async {
    final repository = await pumpApp(tester, prefsValues: consentPrefs());

    await tapInGate(tester, find.byKey(const Key('auth-gate-email')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('auth-email-field')), 'salah');
    await tester.tap(find.byKey(const Key('auth-send-code')));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(AppStrings.authErrorInvalidEmail), findsWidgets);
    expect(repository.lastSignInEmail, isNull);
    expect(find.byKey(const Key('otp-verify-button')), findsNothing);
  });

  testWidgets('kode salah tetap di OTP dan menampilkan pesan ramah', (
    tester,
  ) async {
    final repository = await pumpApp(tester, prefsValues: consentPrefs());
    repository.verifyError = AuthFailureKind.invalidCode;

    await tapInGate(tester, find.byKey(const Key('auth-gate-email')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('auth-email-field')),
      'lama@contoh.id',
    );
    await tester.tap(find.byKey(const Key('auth-send-code')));
    await tester.pumpAndSettle();
    await enterOtp(tester);
    await tester.tap(find.byKey(const Key('otp-verify-button')));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(AppStrings.authErrorInvalidCode), findsOneWidget);
    expect(find.byKey(const Key('otp-verify-button')), findsOneWidget);
    expect(repository.isAnonymous, isTrue);
  });

  testWidgets('Google pada Daftar menautkan akun, bukan masuk baru', (
    tester,
  ) async {
    final repository = await pumpApp(tester, prefsValues: consentPrefs());

    await tapInGate(tester, find.text(AppStrings.authWelcomeRegisterAction));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('auth-entry-google')));
    await tester.pumpAndSettle();

    expect(repository.linkGoogleCalls, 1);
    expect(repository.signInGoogleCalls, 0);
    expect(repository.hasGoogleIdentity, isTrue);
    expect(find.text(AppStrings.childEmptyTitle), findsOneWidget);
  });

  testWidgets('Masuk Google keluar dari sesi tamu lebih dulu', (tester) async {
    final repository = await pumpApp(tester, prefsValues: consentPrefs());

    await tapInGate(tester, find.byKey(const Key('auth-gate-google')));
    await tester.pumpAndSettle();

    expect(repository.signOutCalls, greaterThan(0));
    expect(repository.signInGoogleCalls, 1);
    expect(find.text(AppStrings.childEmptyCta), findsWidgets);
  });

  testWidgets('bantuan masuk membuka opsi kode baru', (tester) async {
    await pumpApp(tester, prefsValues: consentPrefs());

    await tapInGate(tester, find.text(AppStrings.authHelpAction));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.authHelpTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.authHelpResendTitle));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.authLoginTitle), findsOneWidget);
  });

  testWidgets('tab Akun membuka Daftar full-screen', (tester) async {
    await pumpApp(tester, prefsValues: consentPrefs(guest: true));

    await tester.tap(find.text(AppStrings.navAccount));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(AppStrings.authAccountSecureAction),
      240,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('account-list')),
            matching: find.byType(Scrollable),
          )
          .first,
      maxScrolls: 40,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.authAccountSecureAction));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.authRegisterTitle), findsOneWidget);
  });
}
