import 'dart:convert';

import 'package:cekgizi/core/errors/domain_exceptions.dart';
import 'package:cekgizi/features/meals/domain/entities/food_item.dart';
import 'package:cekgizi/features/meals/domain/services/dietary_diversity.dart';
import 'package:cekgizi/features/meals/domain/services/food_catalog.dart';

/// Parser & validasi ketat `assets/data/foods_id.json` (PRD §9.1).
///
/// Berkas pangan adalah konten milik pemilik proyek. Loader TIDAK mengarang,
/// memperbaiki, atau mengisi data yang hilang: berkas korup ditolak dengan
/// [InvalidReferenceDataException] agar UI menampilkan galat yang jujur.
abstract final class FoodCatalogLoader {
  const FoodCatalogLoader._();

  static const int maxNameLength = 80;
  static const int maxIdLength = 60;
  static const int maxAliasLength = 60;
  static const int maxAliases = 10;

  /// id pangan berupa slug stabil (dipakai kunci tes dan referensi lokal).
  static final RegExp _idPattern = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
  static final RegExp _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static List<FoodItem> fromJsonString(String contents) {
    final Object? decoded;
    try {
      decoded = jsonDecode(contents);
    } on FormatException {
      throw const InvalidReferenceDataException(
        'foods_id.json: JSON tidak valid.',
      );
    }
    if (decoded is! List) {
      throw const InvalidReferenceDataException(
        'foods_id.json: akar dokumen harus berupa array JSON.',
      );
    }
    if (decoded.isEmpty) {
      throw const InvalidReferenceDataException(
        'foods_id.json: daftar pangan tidak boleh kosong.',
      );
    }

    final items = <FoodItem>[];
    final ids = <String>{};
    final names = <String>{};
    for (final entry in decoded) {
      if (entry is! Map<String, dynamic>) {
        throw const InvalidReferenceDataException(
          'foods_id.json: setiap pangan harus berupa objek JSON.',
        );
      }
      final item = _parseItem(entry);
      if (!ids.add(item.id)) {
        throw InvalidReferenceDataException(
          'foods_id.json: id pangan duplikat: ${item.id}',
        );
      }
      if (!names.add(FoodCatalog.normalize(item.name))) {
        throw InvalidReferenceDataException(
          'foods_id.json: nama pangan duplikat: ${item.name}',
        );
      }
      items.add(item);
    }
    return items;
  }

  static FoodItem _parseItem(Map<String, dynamic> entry) {
    final id = _requiredString(entry, 'id', maxLength: maxIdLength);
    if (!_idPattern.hasMatch(id)) {
      throw InvalidReferenceDataException(
        'foods_id.json: id "$id" harus slug huruf kecil, angka, dan tanda hubung.',
      );
    }

    final name = _requiredString(entry, 'name', maxLength: maxNameLength);

    final rawAliases = entry['aliases'];
    if (rawAliases is! List) {
      throw InvalidReferenceDataException(
        'foods_id.json: "$id" field aliases harus berupa array.',
      );
    }
    if (rawAliases.length > maxAliases) {
      throw InvalidReferenceDataException(
        'foods_id.json: "$id" memiliki lebih dari $maxAliases alias.',
      );
    }
    final aliases = <String>[];
    final seenAliases = <String>{};
    for (final alias in rawAliases) {
      if (alias is! String || alias.trim().isEmpty) {
        throw InvalidReferenceDataException(
          'foods_id.json: "$id" memiliki alias kosong atau bukan teks.',
        );
      }
      final value = alias.trim();
      if (value.length > maxAliasLength) {
        throw InvalidReferenceDataException(
          'foods_id.json: "$id" alias terlalu panjang (maks $maxAliasLength).',
        );
      }
      if (!seenAliases.add(FoodCatalog.normalize(value))) {
        throw InvalidReferenceDataException(
          'foods_id.json: "$id" memiliki alias duplikat: $value',
        );
      }
      aliases.add(value);
    }

    final rawGroups = entry['groups'];
    if (rawGroups is! List) {
      throw InvalidReferenceDataException(
        'foods_id.json: "$id" field groups harus berupa array.',
      );
    }
    final groups = <String>[];
    final seenGroups = <String>{};
    for (final group in rawGroups) {
      if (group is! String || FoodGroup.fromCode(group) == null) {
        throw InvalidReferenceDataException(
          'foods_id.json: "$id" memiliki kelompok tak dikenal: $group',
        );
      }
      if (!seenGroups.add(group)) {
        throw InvalidReferenceDataException(
          'foods_id.json: "$id" mengulang kelompok: $group',
        );
      }
      groups.add(group);
    }

    final reviewedBy = _optionalString(entry, 'reviewed_by', maxLength: 80);
    final reviewedOn = _optionalDate(entry, 'reviewed_on');

    return FoodItem(
      id: id,
      name: name,
      aliases: aliases,
      groups: groups,
      reviewedBy: reviewedBy,
      reviewedOn: reviewedOn,
    );
  }

  static String _requiredString(
    Map<String, dynamic> entry,
    String key, {
    required int maxLength,
  }) {
    final value = entry[key];
    if (value is! String || value.trim().isEmpty) {
      throw InvalidReferenceDataException(
        'foods_id.json: field $key wajib berupa teks tidak kosong.',
      );
    }
    final trimmed = value.trim();
    if (trimmed.length > maxLength) {
      throw InvalidReferenceDataException(
        'foods_id.json: field $key melebihi $maxLength karakter.',
      );
    }
    return trimmed;
  }

  static String? _optionalString(
    Map<String, dynamic> entry,
    String key, {
    required int maxLength,
  }) {
    final value = entry[key];
    if (value == null) return null;
    if (value is! String || value.trim().isEmpty) {
      throw InvalidReferenceDataException(
        'foods_id.json: field $key harus null atau teks tidak kosong.',
      );
    }
    final trimmed = value.trim();
    if (trimmed.length > maxLength) {
      throw InvalidReferenceDataException(
        'foods_id.json: field $key melebihi $maxLength karakter.',
      );
    }
    return trimmed;
  }

  static DateTime? _optionalDate(Map<String, dynamic> entry, String key) {
    final value = entry[key];
    if (value == null) return null;
    if (value is! String || !_datePattern.hasMatch(value)) {
      throw InvalidReferenceDataException(
        'foods_id.json: field $key harus null atau tanggal YYYY-MM-DD.',
      );
    }
    final parsed = DateTime.tryParse(value);
    // DateTime menormalkan tanggal meluap (31 Feb -> 2 Mar), jadi cocokkan
    // balik komponennya agar tanggal palsu tetap ditolak.
    final parts = value.split('-').map(int.parse).toList();
    final valid =
        parsed != null &&
        parsed.year == parts[0] &&
        parsed.month == parts[1] &&
        parsed.day == parts[2];
    if (!valid) {
      throw InvalidReferenceDataException(
        'foods_id.json: field $key bukan tanggal yang valid: $value',
      );
    }
    return parsed;
  }
}
