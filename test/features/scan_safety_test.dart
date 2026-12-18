import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
import 'package:cekgizi/features/meals/presentation/widgets/meal_scan_result_sheet.dart';

import '../fakes.dart';

/// Item hasil scan: satu cocok persis dengan katalog ("Madu"), satu teks
/// bebas ("Makanan manis" yang bukan nama pangan resmi).
const _result = MealScanResult(
  requestId: 'req-safety',
  isFood: true,
  imageQuality: MealScanImageQuality.ok,
  items: [
    MealScanItem(
      name: 'Madu',
      groups: ['other_fruit_veg'],
      confidence: 0.9,
    ),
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
                builder: (_) => MealScanResultSheet(
                  result: _result,
                  childId: child.id,
                ),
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

Future<void> _pumpSheet(WidgetTester tester, {required ChildProfile child}) async {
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
  testWidgets(
    'peringatan keamanan hanya untuk pangan cocok persis dengan katalog',
    (tester) async {
      await _pumpSheet(tester, child: _youngChild());

      expect(find.byType(MealScanResultSheet), findsOneWidget);
      // Item "Madu" cocok persis dengan katalog -> peringatan muncul.
      expect(
        find.textContaining('Madu tidak dianjurkan'),
        findsOneWidget,
      );
      // Item "Makanan manis" tidak cocok -> tidak ada peringatan khusus.
      expect(
        find.textContaining('Makanan manis'),
        findsOneWidget,
      );
      expect(
        find.text('Madu tidak untuk bayi <12 bulan'),
        findsNothing,
      );
    },
  );
}
