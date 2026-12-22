import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/account/domain/entities/export_document.dart';
import 'package:cekgizi/features/account/presentation/providers/export_providers.dart';
import 'package:cekgizi/features/account/presentation/widgets/account_export_sheet.dart';
import 'package:cekgizi/features/account/presentation/widgets/account_privacy_card.dart';

import '../../fakes.dart';

void main() {
  Future<void> pumpPrivacy(
    WidgetTester tester,
    FakeDataExportRepository repository,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [dataExportRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => SingleChildScrollView(
                child: AccountPrivacyCard(
                  onExport: () => showExportSheet(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('ekspor JSON default: berkas dibuat lalu dibagikan', (
    tester,
  ) async {
    final repository = FakeDataExportRepository();
    await pumpPrivacy(tester, repository);

    await tester.tap(find.text(AppStrings.accountExportTitle));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('export-share-button')), findsOneWidget);
    expect(find.text(AppStrings.deviceDataExportHint), findsOneWidget);

    await tester.tap(find.byKey(const Key('export-share-button')));
    await tester.pumpAndSettle();

    expect(repository.buildCalls, 1);
    expect(repository.lastFormat, ExportFormat.json);
    expect(repository.shareCalls, 1);
    expect(repository.shared, isNotNull);
    expect(find.text(AppStrings.accountExportSuccess), findsOneWidget);
  });

  testWidgets('memilih CSV diteruskan ke repository', (tester) async {
    final repository = FakeDataExportRepository();
    await pumpPrivacy(tester, repository);

    await tester.tap(find.text(AppStrings.accountExportTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('export-format-csv')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('export-share-button')));
    await tester.pumpAndSettle();

    expect(repository.lastFormat, ExportFormat.csv);
    expect(repository.shareCalls, 1);
  });

  testWidgets('gagal membuat berkas: pesan tampil, tidak ada share', (
    tester,
  ) async {
    final repository = FakeDataExportRepository(
      buildError: const ExportFailure(),
    );
    await pumpPrivacy(tester, repository);

    await tester.tap(find.text(AppStrings.accountExportTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('export-share-button')));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.accountExportError), findsOneWidget);
    expect(repository.shareCalls, 0);
    // Sheet tetap terbuka agar pengguna bisa mencoba lagi.
    expect(find.byKey(const Key('export-share-button')), findsOneWidget);
  });
}
