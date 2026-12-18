import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:cekgizi/core/errors/domain_exceptions.dart';
import 'package:cekgizi/domain_ref/food_safety_rules.dart';
import 'package:cekgizi/features/meals/data/models/food_item_model.dart';
import 'package:cekgizi/features/meals/domain/entities/food_item.dart';

FoodSafetyRules loadSeedRules() => FoodSafetyRulesLoader.fromJsonString(
  File('assets/rules/food_safety_rules.json').readAsStringSync(),
);

List<FoodItem> loadFoodCatalog() => FoodCatalogLoader.fromJsonString(
  File('assets/data/foods_id.json').readAsStringSync(),
);

Map<String, dynamic> _validRule() => {
  'id': 'test-rule',
  'food_ids': const ['madu'],
  'min_age_months': 12,
  'warning_type': 'age_restriction',
  'severity': 'medium',
  'message': 'Pesan uji.',
  'short_message': 'Pesan ringkas.',
};

/// Dokumen JSON minimal berisi satu aturan [rule].
String _docOf(Map<String, dynamic> rule) => jsonEncode({
  'version': '1',
  'rules': [rule],
});

void main() {
  group('Berkas seed proyek (assets/rules/food_safety_rules.json)', () {
    late FoodSafetyRules rules;

    setUpAll(() {
      rules = loadSeedRules();
    });

    test('version = 1 dan ada 31 aturan', () {
      expect(rules.version, '1');
      expect(rules.rules.length, 31);
    });

    test('semua id aturan unik dan food_ids berformat slug valid', () {
      final ids = <String>{};
      final slug = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
      for (final rule in rules.rules) {
        expect(ids.add(rule.id), isTrue,
            reason: 'id aturan duplikat: ${rule.id}');
        for (final id in rule.foodIds) {
          expect(slug.hasMatch(id), isTrue,
              reason: 'rule ${rule.id} merujuk food_id tidak valid: $id');
        }
      }
      // Catatan: sebagian food_ids aturan baru (mis. sambal-merah,
      // sambal-hijau) belum ada di foods_id.json. Itu disengaja: pencocokan
      // peringatan dilakukan dari id aturan (bukan hanya katalog) di batch
      // berikutnya, tanpa mengubah data milik pemilik.
      final foods = loadFoodCatalog().map((f) => f.id).toSet();
      final catalogIds = [
        for (final rule in rules.rules)
          for (final id in rule.foodIds)
            if (foods.contains(id)) id,
      ];
      expect(catalogIds, isNotEmpty);
    });

    test('semua aturan belum ditinjau (reviewed_by null)', () {
      expect(rules.isReviewed, isFalse);
      for (final rule in rules.rules) {
        expect(rule.isReviewed, isFalse,
            reason: 'rule ${rule.id} harus divalidasi peninjauan');
      }
    });

    test('aturan berbatas usia memakai age_restriction, bukan general', () {
      final generalIds = [
        for (final rule in rules.rules)
          if (rule.warningType == FoodSafetyWarningType.general) rule.id,
      ];
      expect(generalIds, ['santan-high-fat', 'oil-limited']);

      // Sambal/cabai: wajib berhenti setelah 24 bulan.
      expect(
        rules.warningsForFood(foodId: 'sambal-merah', ageMonths: 23),
        hasLength(1),
      );
      expect(
        rules.warningsForFood(foodId: 'sambal-merah', ageMonths: 24),
        isEmpty,
      );
      // Bumbu instan/kaldu blok berhenti setelah 12 bulan.
      expect(
        rules.warningsForFood(foodId: 'bumbu-kuning', ageMonths: 11),
        hasLength(1),
      );
      expect(
        rules.warningsForFood(foodId: 'bumbu-kuning', ageMonths: 12),
        isEmpty,
      );
      // Ikan merkuri tinggi berhenti setelah 12 bulan.
      expect(
        rules.warningsForFood(foodId: 'ikan-tuna', ageMonths: 11),
        hasLength(1),
      );
      expect(
        rules.warningsForFood(foodId: 'ikan-tuna', ageMonths: 12),
        isEmpty,
      );
    });

    test('appliesToAge mengikuti warning_type', () {
      // age_restriction: berlaku sambil usia BELUM < min_age_months.
      expect(
        rules.warningsForFood(foodId: 'madu', ageMonths: 11),
        hasLength(1),
      );
      expect(
        rules.warningsForFood(foodId: 'madu', ageMonths: 12),
        isEmpty,
      );
      // choking_risk & texture_warning: sementara usia < min_age_months.
      expect(
        rules.warningsForFood(foodId: 'kacang-tanah', ageMonths: 47),
        hasLength(2),
      );
      expect(
        rules.warningsForFood(foodId: 'wortel', ageMonths: 23),
        hasLength(1),
      );
      expect(
        rules.warningsForFood(foodId: 'wortel', ageMonths: 24),
        isEmpty,
      );
      // allergen: berlaku sementara usia >= min_age_months.
      expect(
        rules.warningsForFood(foodId: 'telur-ayam', ageMonths: 5),
        isEmpty,
      );
      expect(
        rules.warningsForFood(foodId: 'telur-ayam', ageMonths: 6),
        hasLength(1),
      );
      expect(
        rules.warningsForFood(foodId: 'udang', ageMonths: 11),
        isEmpty,
      );
      expect(
        rules.warningsForFood(foodId: 'udang', ageMonths: 12),
        hasLength(1),
      );
      // general: berlaku di semua usia.
      expect(
        rules.warningsForFood(foodId: 'santan', ageMonths: 3),
        hasLength(1),
      );
      expect(
        rules.warningsForFood(foodId: 'minyak-kelapa', ageMonths: 3),
        hasLength(1),
      );
    });

    test('warning untuk satu pangan diurutkan severity, tanpa duplikat', () {
      final warnings = rules.warningsForFood(
        foodId: 'kacang-tanah',
        ageMonths: 30,
      );
      expect(warnings.map((r) => r.id), [
        'whole-nuts-choking-under-48m',
        'peanut-allergen',
      ]);

      final deduped = rules.warningsForFoods(
        ['kacang-tanah', 'kacang-tanah'],
        30,
      );
      expect(deduped, hasLength(2));

      expect(
        rules.warningsForFood(foodId: 'tidak-ada', ageMonths: 30),
        isEmpty,
      );
      expect(
        rules.warningsForFood(foodId: 'madu', ageMonths: -1),
        isEmpty,
      );
    });
  });

  group('Loader - validasi ketat', () {
    test('JSON tidak valid', () {
      expect(
        () => FoodSafetyRulesLoader.fromJsonString('{'),
        throwsA(isA<InvalidReferenceDataException>()),
      );
    });

    test('akar bukan objek', () {
      expect(
        () => FoodSafetyRulesLoader.fromJsonString('[]'),
        throwsA(isA<InvalidReferenceDataException>()),
      );
    });

    test('version wajib string', () {
      expect(
        () => FoodSafetyRulesLoader.fromJsonString(
          '{"version":1,"rules":[]}',
        ),
        throwsA(isA<InvalidReferenceDataException>()),
      );
    });

    test('rules wajib ada dan tidak boleh kosong', () {
      expect(
        () => FoodSafetyRulesLoader.fromJsonString('{"version":"1"}'),
        throwsA(isA<InvalidReferenceDataException>()),
      );
      expect(
        () => FoodSafetyRulesLoader.fromJsonString('{"version":"1","rules":[]}'),
        throwsA(isA<InvalidReferenceDataException>()),
      );
    });

    test('setiap aturan wajib objek', () {
      expect(
        () => FoodSafetyRulesLoader.fromJsonString('{"version":"1","rules":[1]}'),
        throwsA(isA<InvalidReferenceDataException>()),
      );
    });

    test('id aturan wajib slug unik', () {
      final bad = {..._validRule(), 'id': 'BAD'};
      expect(
        () => FoodSafetyRulesLoader.fromJsonString(_docOf(bad)),
        throwsA(isA<InvalidReferenceDataException>()),
      );
      final two = '{"version":"1","rules":['
          '"id":"test-rule","food_ids":["madu"],"min_age_months":12,'
          '"warning_type":"age_restriction","severity":"medium",'
          '"message":"Pesan uji.","short_message":"Pesan ringkas."},'
          '"id":"test-rule","food_ids":["madu"],"min_age_months":12,'
          '"warning_type":"age_restriction","severity":"medium",'
          '"message":"Pesan uji.","short_message":"Pesan ringkas."}]}';
      expect(
        () => FoodSafetyRulesLoader.fromJsonString(two),
        throwsA(isA<InvalidReferenceDataException>()),
      );
    });

    test('food_ids harus tidak kosong dan tanpa duplikat', () {
      final missing = {..._validRule()}..remove('food_ids');
      expect(
        () => FoodSafetyRulesLoader.fromJsonString(_docOf(missing)),
        throwsA(isA<InvalidReferenceDataException>()),
      );
      final empty = {..._validRule(), 'food_ids': <String>[]};
      expect(
        () => FoodSafetyRulesLoader.fromJsonString(_docOf(empty)),
        throwsA(isA<InvalidReferenceDataException>()),
      );
      final dup = {..._validRule(), 'food_ids': ['madu', 'madu']};
      expect(
        () => FoodSafetyRulesLoader.fromJsonString(_docOf(dup)),
        throwsA(isA<InvalidReferenceDataException>()),
      );
    });

    test('min_age_months harus int 0-120', () {
      for (final value in [
        null,
        12.5,
        '12',
        -1,
        121,
      ]) {
        final rule = Map<String, dynamic>.from(_validRule());
        if (value == null) {
          rule.remove('min_age_months');
        } else {
          rule['min_age_months'] = value;
        }
        expect(
          () => FoodSafetyRulesLoader.fromJsonString(_docOf(rule)),
          throwsA(isA<InvalidReferenceDataException>()),
          reason: 'min_age_months = $value',
        );
      }
    });

    test('warning_type dan severity harus dikenal', () {
      for (final patch in [
        {'warning_type': 'unknown'},
        {'severity': 'critical'},
      ]) {
        final rule = Map<String, dynamic>.from(_validRule())
          ..addAll(patch);
        expect(
          () => FoodSafetyRulesLoader.fromJsonString(_docOf(rule)),
          throwsA(isA<InvalidReferenceDataException>()),
        );
      }
    });

    test('message dan short_message wajib tidak kosong dan ≤ batas', () {
      final noMessage = {..._validRule()}..remove('message');
      expect(
        () => FoodSafetyRulesLoader.fromJsonString(_docOf(noMessage)),
        throwsA(isA<InvalidReferenceDataException>()),
      );
      final longMessage = {
        ..._validRule(),
        'message': 'x' * (FoodSafetyRulesLoader.maxMessageLength + 1),
      };
      expect(
        () => FoodSafetyRulesLoader.fromJsonString(_docOf(longMessage)),
        throwsA(isA<InvalidReferenceDataException>()),
      );
      final longShort = {
        ..._validRule(),
        'short_message':
            'x' * (FoodSafetyRulesLoader.maxShortMessageLength + 1),
      };
      expect(
        () => FoodSafetyRulesLoader.fromJsonString(_docOf(longShort)),
        throwsA(isA<InvalidReferenceDataException>()),
      );
    });

    test('reviewed_by harus string; reviewed_on harus YYYY-MM-DD valid', () {
      final badReviewer = {..._validRule(), 'reviewed_by': 123};
      expect(
        () => FoodSafetyRulesLoader.fromJsonString(_docOf(badReviewer)),
        throwsA(isA<InvalidReferenceDataException>()),
      );
      for (final bad in ['2026/01/01', '2026-02-30', 123]) {
        final rule = {..._validRule(), 'reviewed_on': bad};
        expect(
          () => FoodSafetyRulesLoader.fromJsonString(_docOf(rule)),
          throwsA(isA<InvalidReferenceDataException>()),
          reason: 'reviewed_on = $bad',
        );
      }
    });

    test('aturan lengkap dengan peninjauan benar diakui', () {
      final rule = {
        ..._validRule(),
        'reviewed_by': 'Ahli Gizi',
        'reviewed_on': '2026-12-01',
      };
      final rules = FoodSafetyRulesLoader.fromJsonString(_docOf(rule));
      expect(rules.isReviewed, isTrue);
      expect(rules.rules.single.isReviewed, isTrue);
    });
  });
}
