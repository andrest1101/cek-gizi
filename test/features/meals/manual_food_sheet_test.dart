import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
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
];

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
}) async {
  final child = fakeChild();
  final repo = FakeFoodLogRepository();
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        childRepositoryProvider.overrideWithValue(
          FakeChildRepository([child]),
        ),
        foodLogRepositoryProvider.overrideWithValue(repo),
        foodCatalogRepositoryProvider.overrideWithValue(
          failCatalog
              ? _FailingFoodCatalog()
              : _StaticFoodCatalog(_foods),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: ManualFoodSheet(childId: child.id)),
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

    await tester.enterText(
      find.byKey(const Key('manual-food-search')),
      'tem',
    );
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
    expect(find.text(AppStrings.manualFoodFromCatalog('Tempe')), findsOneWidget);
    // Pencarian dibersihkan setelah dipilih.
    expect(
      tester.widget<TextField>(
        find.byKey(const Key('manual-food-search')),
      ).controller?.text,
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

  testWidgets('katalog gagal dimuat: pesan jujur + coba lagi', (
    tester,
  ) async {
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

    await tester.enterText(
      find.byKey(const Key('manual-food-search')),
      'nasi',
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
