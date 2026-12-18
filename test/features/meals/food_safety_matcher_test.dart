import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/domain_ref/food_safety_rules.dart';
import 'package:cekgizi/features/meals/data/models/food_item_model.dart';
import 'package:cekgizi/features/meals/domain/entities/food_item.dart';
import 'package:cekgizi/features/meals/domain/services/food_safety_matcher.dart';

FoodSafetyRules _loadSeedRules() => FoodSafetyRulesLoader.fromJsonString(
  File('assets/rules/food_safety_rules.json').readAsStringSync(),
);

List<FoodItem> _loadFoodCatalog() => FoodCatalogLoader.fromJsonString(
  File('assets/data/foods_id.json').readAsStringSync(),
);

void main() {
  late FoodSafetyRules rules;
  late List<FoodItem> foods;

  setUpAll(() {
    rules = _loadSeedRules();
    foods = _loadFoodCatalog();
  });

  List<FoodSafetyRule> warnings(String name, int ageMonths) =>
      FoodSafetyMatcher.warningsForItem(
        itemName: name,
        ageMonths: ageMonths,
        rules: rules,
        foods: foods,
      );

  group('FoodSafetyMatcher', () {
    test('sambal hijau/merah cocok langsung ke food_ids aturan', () {
      for (final name in ['Sambal Hijau', 'sambal merah', 'SAMBAL-HIJAU!!']) {
        final result = warnings(name, 12);
        expect(result.map((rule) => rule.id), [
          'chili-spicy-under-24m',
        ], reason: name);
      }
    });

    test('frasa sambal di teks bebas tetap cocok; 24 bulan tidak', () {
      expect(warnings('Nasi + Sambal Hijau', 23).map((rule) => rule.id), [
        'chili-spicy-under-24m',
      ]);
      expect(warnings('Nasi + Sambal Hijau', 24), isEmpty);
    });

    test('sambal/cabai generik dan ayam geprek/goreng memicu peringatan', () {
      for (final name in ['Sambal', 'Sambal matah', 'cabai', 'cabe rawit']) {
        expect(warnings(name, 23).map((rule) => rule.id), [
          'chili-spicy-under-24m',
        ], reason: name);
      }
      expect(warnings('Ayam goreng', 23).map((rule) => rule.id), [
        'fried-high-fat-under-24m',
      ]);
      // "Ayam geprek sambal": pedas (medium) tampil sebelum gorengan (low).
      expect(warnings('Ayam geprek sambal', 23).map((rule) => rule.id), [
        'chili-spicy-under-24m',
        'fried-high-fat-under-24m',
      ]);
      expect(warnings('Ayam geprek sambal', 24), isEmpty);
      expect(warnings('Ayam goreng', 24), isEmpty);
    });

    test('skenario scan: nasi, ayam geprek sambal, dan timun', () {
      expect(warnings('Ayam geprek sambal', 18).map((rule) => rule.id), [
        'chili-spicy-under-24m',
        'fried-high-fat-under-24m',
      ]);
      expect(warnings('Nasi', 18), isEmpty);
      expect(warnings('Timun', 18).map((rule) => rule.id), [
        'raw-vegetable-choking',
      ]);
    });

    test('teks bebas tanpa id aturan/katalog tidak diberi peringatan', () {
      expect(warnings('Makanan manis', 12), isEmpty);
      expect(warnings('  ', 12), isEmpty);
      expect(warnings('Madu', -1), isEmpty);
    });

    test('nama atau alias katalog tetap dipakai', () {
      // "Kembung" adalah alias katalog ikan-kembung -> peringatan duri ikan.
      expect(
        warnings('Kembung', 12).map((rule) => rule.id),
        contains('fish-bone-warning'),
      );
      // Alias "madu" juga cocok lewat katalog.
      expect(warnings('Madu', 11).map((rule) => rule.id), ['honey-under-12m']);
      expect(warnings('Madu', 12), isEmpty);
    });

    test('aturan ganda diurut severity tanpa duplikat', () {
      final result = warnings('Kacang Tanah', 30);
      expect(result.map((rule) => rule.id), [
        'whole-nuts-choking-under-48m',
        'peanut-allergen',
      ]);
    });

    test('aturan general tetap berlaku di semua usia', () {
      expect(
        warnings('Santan', 3).map((rule) => rule.id),
        contains('santan-high-fat'),
      );
    });
  });
}
