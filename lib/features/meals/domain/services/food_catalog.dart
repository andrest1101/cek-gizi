import 'package:cekgizi/features/meals/domain/entities/food_item.dart';

/// Pencarian katalog pangan lokal (murni Dart, tanpa Flutter).
///
/// Peringkat: nama persis, awalan nama, alias persis, nama mengandung,
/// awalan alias, lalu alias mengandung. Hasil stabil alfabetis.
abstract final class FoodCatalog {
  const FoodCatalog._();

  /// Cukup untuk dibaca cepat di sheet tanpa membuat daftar panjang.
  static const int defaultLimit = 8;

  static String normalize(String text) =>
      text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  /// Query kosong selalu mengembalikan daftar kosong: daftar 123 pangan
  /// tidak ditampilkan sekaligus.
  static List<FoodItem> search(
    List<FoodItem> foods,
    String query, {
    int limit = defaultLimit,
  }) {
    final needle = normalize(query);
    if (needle.isEmpty) return const [];

    final matches = <({int score, String name, FoodItem food})>[];
    for (final food in foods) {
      final score = _score(food, needle);
      if (score != null) {
        matches.add((score: score, name: normalize(food.name), food: food));
      }
    }
    matches.sort((a, b) {
      final byScore = a.score.compareTo(b.score);
      return byScore != 0 ? byScore : a.name.compareTo(b.name);
    });
    return [for (final match in matches.take(limit)) match.food];
  }

  static int? _score(FoodItem food, String needle) {
    final name = normalize(food.name);
    if (name == needle) return 0;
    if (name.startsWith(needle)) return 1;
    final aliases = [for (final alias in food.aliases) normalize(alias)];
    if (aliases.contains(needle)) return 2;
    if (name.contains(needle)) return 3;
    if (aliases.any((alias) => alias.startsWith(needle))) return 4;
    if (aliases.any((alias) => alias.contains(needle))) return 5;
    return null;
  }

  /// Cocokkan nama pangan PERSIS dengan nama atau alias resmi (setelah
  /// normalisasi). Mengembalikan null bila tidak ada atau ambigu (lebih dari
  /// satu pangan berbeda cocok) agar teks bebas - mis. hasil scan - tidak
  /// salah dikaitkan dengan aturan keamanan pangan.
  static FoodItem? exactMatch(List<FoodItem> foods, String text) {
    final needle = normalize(text);
    if (needle.isEmpty) return null;
    FoodItem? match;
    for (final food in foods) {
      final isMatch =
          normalize(food.name) == needle ||
          food.aliases.any((alias) => normalize(alias) == needle);
      if (!isMatch) continue;
      if (match != null && match.id != food.id) return null;
      match = food;
    }
    return match;
  }
}
