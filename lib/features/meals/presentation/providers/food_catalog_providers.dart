import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cekgizi/features/meals/data/repositories/food_catalog_repository_impl.dart';
import 'package:cekgizi/features/meals/domain/entities/food_item.dart';
import 'package:cekgizi/features/meals/domain/repositories/food_catalog_repository.dart';

/// Katalog pangan lokal untuk pencarian saat mencatat makan.
final foodCatalogRepositoryProvider = Provider<FoodCatalogRepository>(
  (ref) => FoodCatalogRepositoryImpl(),
);

/// Dimuat sekali per sesi dari asset; UI menangani memuat/gagal/kosong.
///
/// Tanpa retry otomatis: asset lokal yang korup tidak pulih sendiri dan UI
/// sudah menyediakan tombol "Coba lagi" manual.
final foodCatalogProvider = FutureProvider<List<FoodItem>>(
  (ref) => ref.watch(foodCatalogRepositoryProvider).listFoods(),
  retry: (retryCount, error) => null,
);
