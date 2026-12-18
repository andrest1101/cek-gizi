import 'package:flutter/services.dart';

import 'package:cekgizi/domain_ref/food_safety_rules.dart';

/// Memuat aturan keamanan pangan dari asset lokal (offline-safe).
///
/// Berkas milik pemilik proyek (`assets/rules/food_safety_rules.json`).
/// Saat ini `reviewed_by`/`reviewed_on` semua aturan masih null → UI wajib
/// menampilkan penanda "belum ditinjau" (PRD §9.1).
Future<FoodSafetyRules> loadFoodSafetyRules() async {
  final json = await rootBundle.loadString(
    'assets/rules/${FoodSafetyRulesLoader.assetName}',
  );
  return FoodSafetyRulesLoader.fromJsonString(json);
}
