import 'package:flutter/services.dart';

import 'package:cekgizi/core/errors/domain_exceptions.dart';
import 'package:cekgizi/features/meals/data/models/food_item_model.dart';
import 'package:cekgizi/features/meals/domain/entities/food_item.dart';
import 'package:cekgizi/features/meals/domain/repositories/food_catalog_repository.dart';

/// Katalog pangan dari asset lokal (offline-first, PRD §6.4).
///
/// Tidak ada jaringan: berkas dibaca sekali dari `assets/data/foods_id.json`
/// lalu di-cache selama sesi. Berkas korup ditolak oleh [FoodCatalogLoader].
final class FoodCatalogRepositoryImpl implements FoodCatalogRepository {
  FoodCatalogRepositoryImpl({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  static const String assetPath = 'assets/data/foods_id.json';

  final AssetBundle _bundle;
  List<FoodItem>? _cache;

  @override
  Future<List<FoodItem>> listFoods() async {
    final cached = _cache;
    if (cached != null) return cached;

    final String contents;
    try {
      contents = await _bundle.loadString(assetPath);
    } catch (_) {
      throw const InvalidReferenceDataException(
        'foods_id.json: berkas daftar pangan tidak dapat dibaca.',
      );
    }
    final foods = FoodCatalogLoader.fromJsonString(contents);
    _cache = foods;
    return foods;
  }
}
