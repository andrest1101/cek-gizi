import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/domain_ref/food_safety_rules.dart';
import 'package:cekgizi/features/children/domain/entities/child_profile.dart';
import 'package:cekgizi/features/children/presentation/providers/children_providers.dart';
import 'package:cekgizi/features/meals/domain/entities/food_item.dart';
import 'package:cekgizi/features/meals/domain/repositories/food_catalog_repository.dart';
import 'package:cekgizi/features/meals/presentation/providers/food_catalog_providers.dart';
import 'package:cekgizi/features/meals/presentation/providers/meals_providers.dart';
import 'package:cekgizi/features/meals/presentation/widgets/manual_food_sheet.dart';

import '../../fakes.dart';

const _foods = [
  FoodItem(
    id: 'tempe',
    name: 'Tempe',
    aliases: ['kedelai'],
    groups: ['legumes_nuts'],
  ),
  FoodItem(
    id: 'nasi-putih',
    name: 'Nasi Putih',
    aliases: ['nasi'],
    groups: ['grains_tubers'],
  ),
  FoodItem(id: 'garam', name: 'Garam', aliases: ['garam dapur']),
  FoodItem(
    id: 'madu',
    name: 'Madu',
    aliases: ['madu murni'],
    groups: ['other_fruit_veg'],
  ),
];

/// Aturan keamanan uji untuk madu, sambal/cabai, dan gorengan
/// (age_restriction, belum ditinjau).
final FoodSafetyRules _safetyRules = FoodSafetyRules(
  version: '1',
  rules: [
    const FoodSafetyRule(
      id: 'honey-under-12m',
      foodIds: ['madu'],
      minAgeMonths: 12,
      warningType: FoodSafetyWarningType.ageRestriction,
      severity: FoodSafetySeverity.high,
      message:
          'Madu tidak dianjurkan untuk anak di bawah 12 bulan karena risiko botulisme.',
      shortMessage: 'Madu tidak untuk bayi <12 bulan',
      source: 'WHO, IDAI',
    ),
    const FoodSafetyRule(
      id: 'chili-spicy-under-24m',
      foodIds: ['sambal-hijau', 'sambal-merah', 'sambal', 'cabai', 'cabe'],
      minAgeMonths: 24,
      warningType: FoodSafetyWarningType.ageRestriction,
      severity: FoodSafetySeverity.medium,
      message:
          'Makanan pedas sebaiknya dihindari untuk anak di bawah 24 bulan karena dapat mengiritasi pencernaan.',
      shortMessage: 'Hindari makanan pedas <2 tahun',
      source: 'IDAI',
    ),
    const FoodSafetyRule(
      id: 'fried-high-fat-under-24m',
      foodIds: ['gorengan', 'ayam-goreng', 'ayam-geprek'],
      minAgeMonths: 24,
      warningType: FoodSafetyWarningType.ageRestriction,
      severity: FoodSafetySeverity.low,
      message:
          'Gorengan tinggi lemak sebaiknya dibatasi untuk anak di bawah 24 bulan.',
      shortMessage: 'Batasi gorengan <2 tahun',
      source: 'Kemenkes RI',
    ),
  ],
);

final class _FailingFoodCatalog implements FoodCatalogRepository {
  @override
  Future<List<FoodItem>> listFoods() async => throw Exception('katalog korup');
}

final class _StaticFoodCatalog implements FoodCatalogRepository {
  const _StaticFoodCatalog(this.items);

  final List<FoodItem> items;

  @override
  Future<List<FoodItem>> listFoods() async => items;
}

Future<FakeFoodLogRepository> _pumpSheet(
  WidgetTester tester, {
  bool failCatalog = false,
  double textScale = 1,
  ChildProfile? child,
  FoodSafetyRules? safetyRules,
}) async {
  final effectiveChild = child ?? fakeChild();
  final repo = FakeFoodLogRepository();
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        childRepositoryProvider.overrideWithValue(
          FakeChildRepository([effectiveChild]),
        ),
        foodLogRepositoryProvider.overrideWithValue(repo),
        foodCatalogRepositoryProvider.overrideWithValue(
          failCatalog ? _FailingFoodCatalog() : _StaticFoodCatalog(_foods),
        ),
        foodSafetyRulesProvider.overrideWith(
          (ref) => Future.value(safetyRules ?? _safetyRules),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: ManualFoodSheet(childId: effectiveChild.id)),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  testWidgets('cari lalu pilih pangan: nama dan kelompok terisi', (
    tester,
  ) async {
    await _pumpSheet(tester);

    await tester.enterText(find.byKey(const Key('manual-food-search')), 'tem');
    await tester.pumpAndSettle();

    final suggestion = find.byKey(
      const ValueKey('manual-food-suggestion-tempe'),
    );
    expect(suggestion, findsOneWidget);
    await tester.tap(suggestion);
    await tester.pumpAndSettle();

    final name = tester.widget<TextField>(
      find.byKey(const Key('manual-food-name')),
    );
    expect(name.controller?.text, 'Tempe');
    expect(
      tester
          .widget<FilterChip>(
            find.byKey(const ValueKey('manual-food-group-legumes_nuts')),
          )
          .selected,
      isTrue,
    );
    expect(
      find.text(AppStrings.manualFoodFromCatalog('Tempe')),
      findsOneWidget,
    );
    // Pencarian dibersihkan setelah dipilih.
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('manual-food-search')))
          .controller
          ?.text,
      isEmpty,
    );
  });

  testWidgets('alias ikut ditemukan', (tester) async {
    await _pumpSheet(tester);
    await tester.enterText(
      find.byKey(const Key('manual-food-search')),
      'kedelai',
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('manual-food-suggestion-tempe')),
      findsOneWidget,
    );
  });

  testWidgets('tidak ada hasil memberi arahan, bukan layar kosong', (
    tester,
  ) async {
    await _pumpSheet(tester);
    await tester.enterText(
      find.byKey(const Key('manual-food-search')),
      'sushi',
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.manualFoodSearchEmpty), findsOneWidget);
  });

  testWidgets('pangan tanpa kelompok: pengguna diminta pilih manual', (
    tester,
  ) async {
    await _pumpSheet(tester);
    await tester.enterText(
      find.byKey(const Key('manual-food-search')),
      'garam',
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('manual-food-suggestion-garam')),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.manualFoodNoGroupsHint), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('manual-food-save')))
          .onPressed,
      isNull,
    );

    await tester.tap(find.byKey(const ValueKey('manual-food-group-flesh')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('manual-food-save')))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('katalog gagal dimuat: pesan jujur + coba lagi', (tester) async {
    await _pumpSheet(tester, failCatalog: true);
    await tester.enterText(
      find.byKey(const Key('manual-food-search')),
      'tempe',
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.manualFoodSearchError), findsOneWidget);
    expect(find.text(AppStrings.retry), findsOneWidget);
  });

  testWidgets('simpan memakai kelompok dari daftar pangan', (tester) async {
    final repo = await _pumpSheet(tester);
    await tester.enterText(
      find.byKey(const Key('manual-food-search')),
      'tempe',
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('manual-food-suggestion-tempe')),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('manual-food-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('manual-food-save')));
    await tester.pumpAndSettle();

    expect(repo.logCount, 1);
    final log = repo.logs('fake-child-1').single;
    expect(log.items.single.name, 'Tempe');
    expect(log.groups, ['legumes_nuts']);
  });

  testWidgets('hasil pencarian muat di 360dp @1.3', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pumpSheet(tester, textScale: 1.3);

    await tester.enterText(find.byKey(const Key('manual-food-search')), 'nasi');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('pilih madu: peringatan ringkas tampil; detail lengkap; '
      'edit nama dievaluasi ulang; simpan tetap berhasil', (tester) async {
    final repo = await _pumpSheet(
      tester,
      child: fakeChild(
        birthDate: DateTime.now().subtract(const Duration(days: 320)),
      ),
    );
    await tester.enterText(find.byKey(const Key('manual-food-search')), 'mad');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('manual-food-suggestion-madu')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('manual-food-safety')), findsOneWidget);
    expect(find.text('Madu tidak untuk bayi <12 bulan'), findsOneWidget);
    expect(find.text(AppStrings.foodSafetyUnreviewedShort), findsOneWidget);
    expect(find.textContaining('Madu tidak dianjurkan'), findsNothing);

    // Ketuk kartu ringkas -> rincian pesan lengkap, sumber, catatan.
    await tester.tap(find.byKey(const Key('manual-food-safety')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('food-safety-detail-sheet')), findsOneWidget);
    expect(find.textContaining('Madu tidak dianjurkan'), findsOneWidget);
    expect(find.text(AppStrings.foodSafetySource('WHO, IDAI')), findsOneWidget);
    expect(find.text(AppStrings.foodSafetyUnreviewedNote), findsOneWidget);
    await tester.tap(find.byKey(const Key('food-safety-detail-close')));
    await tester.pumpAndSettle();

    // Nama yang masih memuat "madu" tetap mendapat peringatan.
    await tester.enterText(
      find.byKey(const Key('manual-food-name')),
      'Madu buatan',
    );
    await tester.pumpAndSettle();
    expect(find.text('Madu tidak untuk bayi <12 bulan'), findsOneWidget);

    // Nama yang tidak lagi cocok menghapus peringatan (bukan sekadar
    // menempel pada pilihan katalog sebelumnya).
    await tester.enterText(
      find.byKey(const Key('manual-food-name')),
      'Teh hangat',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('manual-food-safety')), findsNothing);
    expect(find.text('Madu tidak untuk bayi <12 bulan'), findsNothing);

    // Peringatan tidak memblokir penyimpanan.
    await tester.ensureVisible(find.byKey(const Key('manual-food-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('manual-food-save')));
    await tester.pumpAndSettle();
    expect(repo.logCount, 1);
  });

  testWidgets('ketik manual "Sambal Hijau": peringatan pedas muncul', (
    tester,
  ) async {
    await _pumpSheet(
      tester,
      child: fakeChild(
        birthDate: DateTime.now().subtract(const Duration(days: 320)),
      ),
      textScale: 1.3,
    );
    await tester.enterText(
      find.byKey(const Key('manual-food-name')),
      'Sambal Hijau',
    );
    await tester.pumpAndSettle();

    expect(find.text('Hindari makanan pedas <2 tahun'), findsOneWidget);
    expect(find.byKey(const Key('manual-food-safety')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ketik manual "Ayam geprek sambal" memicu pedas dan gorengan', (
    tester,
  ) async {
    await _pumpSheet(
      tester,
      child: fakeChild(
        birthDate: DateTime.now().subtract(const Duration(days: 320)),
      ),
      textScale: 1.3,
    );
    await tester.enterText(
      find.byKey(const Key('manual-food-name')),
      'Ayam geprek sambal',
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('manual-food-safety')), findsOneWidget);
    expect(find.text('Hindari makanan pedas <2 tahun'), findsOneWidget);
    expect(find.text('Batasi gorengan <2 tahun'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('usia >= 12 bulan: tanpa peringatan untuk madu', (tester) async {
    await _pumpSheet(
      tester,
      child: fakeChild(
        birthDate: DateTime.now().subtract(const Duration(days: 500)),
      ),
    );
    await tester.enterText(find.byKey(const Key('manual-food-search')), 'mad');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('manual-food-suggestion-madu')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('manual-food-safety')), findsNothing);
    expect(find.text('Madu tidak untuk bayi <12 bulan'), findsNothing);
  });
}
