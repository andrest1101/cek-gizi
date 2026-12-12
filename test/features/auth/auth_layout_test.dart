import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cekgizi/core/storage/local_prefs.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/auth/presentation/providers/auth_providers.dart';
import 'package:cekgizi/features/auth/presentation/screens/auth_entry_screen.dart';
import 'package:cekgizi/features/auth/presentation/screens/auth_gate_screen.dart';
import 'package:cekgizi/features/auth/presentation/screens/auth_otp_screen.dart';
import 'package:cekgizi/features/auth/presentation/screens/auth_recovery_screen.dart';

import '../../fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  void useSmallScreen(WidgetTester tester, Brightness brightness) {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  }

  Future<LocalPrefs> prefs() async {
    SharedPreferences.setMockInitialValues({
      'onboarding_completed': true,
      'consent_version_accepted': '2',
    });
    return LocalPrefs.load();
  }

  Future<void> pumpScreen(
    WidgetTester tester,
    Brightness brightness,
    Widget screen,
  ) async {
    final repository = FakeAuthRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localPrefsProvider.overrideWithValue(await prefs()),
          authRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: brightness == Brightness.light
              ? AppTheme.light()
              : AppTheme.dark(),
          home: screen,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
  }

  for (final brightness in [Brightness.light, Brightness.dark]) {
    testWidgets('Auth Gate muat di 360dp @1.3 (${brightness.name})', (
      tester,
    ) async {
      useSmallScreen(tester, brightness);
      await pumpScreen(tester, brightness, const AuthGateScreen());
    });

    testWidgets('Masuk muat di 360dp @1.3 (${brightness.name})', (
      tester,
    ) async {
      useSmallScreen(tester, brightness);
      await pumpScreen(tester, brightness, const AuthLoginScreen());
    });

    testWidgets('Daftar muat di 360dp @1.3 (${brightness.name})', (
      tester,
    ) async {
      useSmallScreen(tester, brightness);
      await pumpScreen(tester, brightness, const AuthRegisterScreen());
    });

    testWidgets('Bantuan masuk muat di 360dp @1.3 (${brightness.name})', (
      tester,
    ) async {
      useSmallScreen(tester, brightness);
      await pumpScreen(tester, brightness, const AuthRecoveryScreen());
    });

    testWidgets('OTP muat di 360dp @1.3 (${brightness.name})', (tester) async {
      useSmallScreen(tester, brightness);
      final repository = FakeAuthRepository();
      addTearDown(repository.dispose);
      final container = ProviderContainer(
        overrides: [
          localPrefsProvider.overrideWithValue(await prefs()),
          authRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      await container
          .read(accountLinkProvider.notifier)
          .sendCodeForPurpose('ibu@contoh.id', signIn: true);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: brightness == Brightness.light
                ? AppTheme.light()
                : AppTheme.dark(),
            home: const AuthOtpScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.scrollUntilVisible(
        find.byKey(const Key('otp-code-field')),
        120,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('auth-otp-list')),
              matching: find.byType(Scrollable),
            )
            .first,
        maxScrolls: 20,
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('otp-code-field')), findsOneWidget);
    });
  }
}
