import 'package:cekgizi/domain_ref/food_safety_rules.dart';
import 'package:cekgizi/features/meals/domain/entities/food_item.dart';
import 'package:cekgizi/features/meals/domain/services/food_catalog.dart';

/// Pencocokan nama makanan ke aturan keamanan pangan (murni Dart).
///
/// Nama item hasil scan atau ketikan manual tidak selalu ada di
/// `foods_id.json` (mis. "Sambal Hijau"). Karena itu pencocokan dilakukan
/// langsung ke `food_ids` aturan sebagai frasa kata utuh, lalu ditambah
/// kecocokan persis nama/alias katalog. Teks bebas yang tidak cocok dengan
/// keduanya tidak diberi peringatan. Tidak ada aturan atau data gizi yang
/// dikarang di sini.
abstract final class FoodSafetyMatcher {
  const FoodSafetyMatcher._();

  /// Aturan keamanan pangan yang berlaku untuk [itemName] pada usia
  /// [ageMonths], urut severity tinggi dulu lalu urutan berkas, tanpa
  /// duplikat aturan.
  static List<FoodSafetyRule> warningsForItem({
    required String itemName,
    required int ageMonths,
    required FoodSafetyRules rules,
    List<FoodItem> foods = const [],
  }) {
    if (ageMonths < 0) return const [];
    final tokens = _tokens(itemName);
    if (tokens.isEmpty) return const [];

    final matchedFoodIds = <String>{};
    for (final rule in rules.rules) {
      for (final foodId in rule.foodIds) {
        if (_containsPhrase(tokens, _tokens(foodId))) {
          matchedFoodIds.add(foodId);
        }
      }
    }

    final catalogMatch = FoodCatalog.exactMatch(foods, itemName);
    if (catalogMatch != null) matchedFoodIds.add(catalogMatch.id);

    return rules.warningsForFoods(matchedFoodIds, ageMonths);
  }

  /// Huruf kecil, hanya huruf/angka, dipisah satu spasi.
  static List<String> _tokens(String text) {
    final normalized = text.toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]+'),
      ' ',
    );
    final trimmed = normalized.trim();
    if (trimmed.isEmpty) return const [];
    return trimmed.split(' ').where((token) => token.isNotEmpty).toList();
  }

  /// True bila [needle] muncul berurutan di [haystack] pada batas kata.
  static bool _containsPhrase(List<String> haystack, List<String> needle) {
    if (needle.isEmpty || needle.length > haystack.length) return false;
    final lastStart = haystack.length - needle.length;
    for (var start = 0; start <= lastStart; start++) {
      var matches = true;
      for (var offset = 0; offset < needle.length; offset++) {
        if (haystack[start + offset] != needle[offset]) {
          matches = false;
          break;
        }
      }
      if (matches) return true;
    }
    return false;
  }
}
