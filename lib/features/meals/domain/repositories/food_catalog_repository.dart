import 'package:cekgizi/features/meals/domain/entities/food_item.dart';

/// Akses katalog pangan lokal (`foods_id.json`, offline-first).
abstract interface class FoodCatalogRepository {
  Future<List<FoodItem>> listFoods();
}
