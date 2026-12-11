import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/account/presentation/widgets/account_link_section.dart';
import 'package:cekgizi/features/auth/domain/failures/auth_failure.dart';
import 'package:cekgizi/features/auth/presentation/providers/auth_providers.dart';

import '../../fakes.dart';

void main() {
  Future<FakeAuthRepository> pumpSection(WidgetTester tester) async {
    final repository = FakeAuthRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: SingleChildScrollView(child: AccountLinkSection()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repository;
  }

  testWidgets('akun anonim menampilkan aksi tautkan email & Google', (
    tester,
  ) async {
    await pumpSection(tester);

    expect(find.text(AppStrings.accountLinkAnonymousTitle), findsOneWidget);
    expect(find.text(AppStrings.accountLinkEmailAction), findsOneWidget);
    expect(find.text(AppStrings.accountLinkGoogleAction), findsOneWidget);
    expect(find.text(AppStrings.accountLinkSignInSwitch), findsOneWidget);
  });

  testWidgets('tautkan email: kirim kode lalu verifikasi OTP', (tester) async {
    final repository = await pumpSection(tester);

    await tester.tap(find.text(AppStrings.accountLinkEmailAction));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.accountLinkLinkTitle), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('link-email-field')),
      'ibu@contoh.id',
    );
    await tester.tap(find.byKey(const Key('link-send-code')));
    await tester.pumpAndSettle();

    expect(repository.email, 'ibu@contoh.id');
    expect(find.byKey(const Key('link-code-field')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('link-code-field')), '123456');
    await tester.tap(find.byKey(const Key('link-verify-code')));
    await tester.pumpAndSettle();

    expect(repository.isAnonymous, isFalse);
    expect(find.text(AppStrings.accountLinkLinkedTitle), findsOneWidget);
    expect(find.text(AppStrings.accountLinkLinkSuccess), findsOneWidget);
  });

  testWidgets('kode salah menampilkan pesan ramah tanpa menutup sheet', (
    tester,
  ) async {
    final repository = await pumpSection(tester);
    repository.verifyError = AuthFailureKind.invalidCode;

    await tester.tap(find.text(AppStrings.accountLinkEmailAction));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('link-email-field')),
      'ibu@contoh.id',
    );
    await tester.tap(find.byKey(const Key('link-send-code')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('link-code-field')), '000000');
    await tester.tap(find.byKey(const Key('link-verify-code')));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.authErrorInvalidCode), findsOneWidget);
    expect(find.text(AppStrings.accountLinkLinkTitle), findsOneWidget);
    expect(repository.isAnonymous, isTrue);
  });

  testWidgets('mode masuk memakai OTP masuk, bukan penautan', (tester) async {
    final repository = await pumpSection(tester);

    await tester.tap(find.text(AppStrings.accountLinkSignInSwitch));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.accountLinkSignInTitle), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('link-email-field')),
      'ibu@contoh.id',
    );
    await tester.tap(find.byKey(const Key('link-send-code')));
    await tester.pumpAndSettle();
    expect(repository.lastSignInEmail, 'ibu@contoh.id');

    await tester.enterText(find.byKey(const Key('link-code-field')), '123456');
    await tester.tap(find.byKey(const Key('link-verify-code')));
    await tester.pumpAndSettle();

    expect(repository.isAnonymous, isFalse);
    expect(find.text(AppStrings.accountLinkSignInSuccess), findsOneWidget);
  });

  testWidgets('gagal mengirim kode: pesan tampil dan tidak pindah ke OTP', (
    tester,
  ) async {
    final repository = await pumpSection(tester);
    repository.sendCodeError = AuthFailureKind.rateLimited;

    await tester.tap(find.text(AppStrings.accountLinkEmailAction));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('link-email-field')),
      'ibu@contoh.id',
    );
    await tester.tap(find.byKey(const Key('link-send-code')));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.authErrorRateLimited), findsOneWidget);
    expect(find.byKey(const Key('link-code-field')), findsNothing);
  });

  testWidgets('tautkan Google memperbarui status lewat aliran auth', (
    tester,
  ) async {
    final repository = await pumpSection(tester);

    await tester.tap(find.text(AppStrings.accountLinkGoogleAction));
    await tester.pumpAndSettle();

    expect(repository.hasGoogleIdentity, isTrue);
    expect(find.text(AppStrings.accountLinkLinkedTitle), findsOneWidget);
    expect(find.text(AppStrings.accountLinkGooglePending), findsOneWidget);
  });
}
