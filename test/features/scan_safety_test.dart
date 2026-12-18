import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/domain_ref/food_safety_rules.dart';
import 'package:cekgizi/features/children/domain/entities/child_profile.dart';
import 'package:cekgizi/features/children/presentation/providers/children_providers.dart';
import 'package:cekgizi/features/growth/domain/entities/sex.dart';
import 'package:cekgizi/features/meals/domain/entities/food_item.dart';
import 'package:cekgizi/features/meals/domain/entities/meal_scan.dart';
import 'package:cekgizi/features/meals/domain/repositories/food_catalog_repository.dart';
import 'package:cekgizi/features/meals/presentation/providers/food_catalog_providers.dart';
import 'package:cekgizi/features/meals/presentation/providers/meals_providers.dart';
import 'package:cekgizi/features/meals/presentation/widgets/food_safety_notice.dart';
import 'package:cekgizi/features/meals/presentation/widgets/meal_scan_result_sheet.dart';

import '../fakes.dart';

/// Item hasil scan: "Sambal Hijau" cocok ke food_ids aturan (belum ada di
/// katalog), "Ayam geprek sambal" memicu aturan pedas + gorengan, "Madu"
/// cocok ke katalog, dan "Makanan manis" adalah teks bebas tanpa aturan.
const _result = MealScanResult(
  requestId: 'req-safety',
  isFood: true,
  imageQuality: MealScanImageQuality.ok,
  items: [
    MealScanItem(
      name: 'Sambal Hijau',
      groups: ['other_fruit_veg'],
      confidence: 0.9,
    ),
    MealScanItem(
      name: 'Ayam geprek sambal',
      groups: ['flesh'],
      confidence: 0.9,
    ),
    MealScanItem(name: 'Madu', groups: ['other_fruit_veg'], confidence: 0.9),
    MealScanItem(
      name: 'Makanan manis',
      groups: ['other_fruit_veg'],
      confidence: 0.9,
    ),
  ],
);

final List<FoodItem> _catalog = [
  const FoodItem(
    id: 'madu',
    name: 'Madu',
    aliases: [],
    groups: ['other_fruit_veg'],
  ),
];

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

class _StaticFoodCatalog implements FoodCatalogRepository {
  const _StaticFoodCatalog(this.items);

  final List<FoodItem> items;

  @override
  Future<List<FoodItem>> listFoods() async => items;
}

class _Harness extends StatelessWidget {
  const _Harness({required this.child});

  final ChildProfile child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Center(
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<bool>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                backgroundColor: Colors.transparent,
                builder: (_) =>
                    MealScanResultSheet(result: _result, childId: child.id),
              ),
              child: const Text('buka-sheet'),
            ),
          ),
        ),
      ),
    );
  }
}

ChildProfile _youngChild() => ChildProfile(
  id: 'child-1',
  nickname: 'Arka',
  birthDate: DateTime.now().subtract(const Duration(days: 320)),
  sex: Sex.male,
  avatarKey: 'sprout',
);

Future<void> _pumpSheet(
  WidgetTester tester, {
  required ChildProfile child,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        childRepositoryProvider.overrideWithValue(FakeChildRepository([child])),
        foodLogRepositoryProvider.overrideWithValue(FakeFoodLogRepository()),
        nutritionRulesProvider.overrideWith(
          (ref) => Future.value(fakeNutritionRules()),
        ),
        foodCatalogRepositoryProvider.overrideWithValue(
          _StaticFoodCatalog(_catalog),
        ),
        foodSafetyRulesProvider.overrideWith(
          (ref) => Future.value(_safetyRules),
        ),
      ],
      child: _Harness(child: child),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('buka-sheet'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('peringatan ringkas muncul untuk sambal & madu, teks bebas tanpa '
      'peringatan, detail berisi pesan lengkap dan catatan belum ditinjau', (
    tester,
  ) async {
    await _pumpSheet(tester, child: _youngChild());

    expect(find.byType(MealScanResultSheet), findsOneWidget);
    // "Sambal Hijau" & "Ayam geprek sambal" cocok langsung ke food_ids aturan
    // (walau tidak ada di katalog) dan "Madu" cocok lewat katalog.
    expect(find.byType(FoodSafetyNotice), findsNWidgets(3));
    expect(find.text('Hindari makanan pedas <2 tahun'), findsNWidgets(2));
    expect(find.text('Batasi gorengan <2 tahun'), findsOneWidget);
    expect(find.text('Madu tidak untuk bayi <12 bulan'), findsOneWidget);
    expect(find.text(AppStrings.foodSafetyUnreviewedShort), findsNWidgets(3));
    // Pesan lengkap belum ditampilkan di kartu ringkas.
    expect(find.textContaining('Madu tidak dianjurkan'), findsNothing);
    expect(
      find.textContaining('Makanan pedas sebaiknya dihindari'),
      findsNothing,
    );
    expect(find.textContaining('Gorengan tinggi lemak'), findsNothing);
    // Item "Makanan manis" tetap tampil sebagai teks bebas tanpa peringatan.
    expect(find.text('Makanan manis'), findsOneWidget);

    // Ketuk peringatan madu -> rincian lengkap.
    final maduNotice = find.text('Madu tidak untuk bayi <12 bulan');
    await tester.ensureVisible(maduNotice);
    await tester.pumpAndSettle();
    await tester.tap(maduNotice);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('food-safety-detail-sheet')), findsOneWidget);
    expect(find.text(AppStrings.foodSafetyTitle), findsOneWidget);
    expect(find.textContaining('Madu tidak dianjurkan'), findsOneWidget);
    expect(find.text(AppStrings.foodSafetySource('WHO, IDAI')), findsOneWidget);
    expect(find.text(AppStrings.foodSafetyUnreviewedNote), findsOneWidget);

    await tester.tap(find.byKey(const Key('food-safety-detail-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('food-safety-detail-sheet')), findsNothing);
  });

  testWidgets('sheet hasil scan dengan peringatan muat di 360dp @1.3', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _pumpSheet(tester, child: _youngChild());
    expect(tester.takeException(), isNull);

    final friedNotice = find.text('Batasi gorengan <2 tahun');
    await tester.ensureVisible(friedNotice);
    await tester.pumpAndSettle();
    await tester.tap(friedNotice);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('food-safety-detail-sheet')), findsOneWidget);
    // Detail item "Ayam geprek sambal" memuat kedua aturan.
    expect(
      find.textContaining('Makanan pedas sebaiknya dihindari'),
      findsOneWidget,
    );
    expect(find.textContaining('Gorengan tinggi lemak'), findsOneWidget);

    final closeDetail = find.byKey(const Key('food-safety-detail-close'));
    await tester.ensureVisible(closeDetail);
    await tester.pumpAndSettle();
    await tester.tap(closeDetail);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('food-safety-detail-sheet')), findsNothing);

    final chiliNotice = find.text('Hindari makanan pedas <2 tahun').first;
    await tester.ensureVisible(chiliNotice);
    await tester.pumpAndSettle();
    await tester.tap(chiliNotice);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('food-safety-detail-sheet')), findsOneWidget);
  });
}
