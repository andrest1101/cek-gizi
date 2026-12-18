import 'dart:convert';

import 'package:cekgizi/core/errors/domain_exceptions.dart';

/// Jenis peringatan keamanan pangan pada
/// `assets/rules/food_safety_rules.json`.
enum FoodSafetyWarningType {
  ageRestriction('age_restriction'),
  chokingRisk('choking_risk'),
  textureWarning('texture_warning'),
  allergen('allergen'),
  general('general');

  const FoodSafetyWarningType(this.code);

  final String code;

  static FoodSafetyWarningType? fromCode(String code) {
    for (final type in values) {
      if (type.code == code) return type;
    }
    return null;
  }
}

/// Tingkat kepentingan peringatan (dipakai untuk urutan tampil, bukan
/// satu-satunya penanda - UI selalu memakai ikon + teks).
enum FoodSafetySeverity {
  low('low', 0),
  medium('medium', 1),
  high('high', 2);

  const FoodSafetySeverity(this.code, this.rank);

  final String code;
  final int rank;

  static FoodSafetySeverity? fromCode(String code) {
    for (final severity in values) {
      if (severity.code == code) return severity;
    }
    return null;
  }
}

/// Satu aturan keamanan pangan dari berkas milik pemilik proyek.
///
/// Isi pesan TIDAK dikarang atau diubah di kode - apa adanya dari JSON.
final class FoodSafetyRule {
  const FoodSafetyRule({
    required this.id,
    required this.foodIds,
    required this.minAgeMonths,
    required this.warningType,
    required this.severity,
    required this.message,
    required this.shortMessage,
    this.reviewedBy,
    this.reviewedOn,
    this.source,
  });

  final String id;

  /// Id pangan pada `foods_id.json` yang dirujuk aturan ini.
  final List<String> foodIds;

  /// Ambang usia (bulan) sesuai arti [warningType].
  final int minAgeMonths;

  final FoodSafetyWarningType warningType;
  final FoodSafetySeverity severity;

  /// Pesan lengkap untuk ditampilkan ke pengguna.
  final String message;

  /// Ringkasan pendek dari berkas (belum dipakai di UI, tetap divalidasi).
  final String shortMessage;

  /// Peninjau ahli gizi/bidan; null bila BELUM ditinjau (PRD §9.1).
  final String? reviewedBy;
  final String? reviewedOn;
  final String? source;

  bool get isReviewed => reviewedBy != null && reviewedOn != null;

  /// Apakah aturan perlu ditampilkan untuk anak berusia [ageMonths].
  ///
  /// Semantik mengikuti `warning_type`:
  /// - `age_restriction`, `choking_risk`, `texture_warning`: peringatan
  ///   berlaku selama anak BELUM mencapai [minAgeMonths].
  /// - `allergen`: informasi alergen relevan MULAI usia [minAgeMonths]
  ///   (mis. telur mulai 6 bulan, makanan laut bercangkang mulai 12 bulan).
  /// - `general`: catatan umum tentang pangan tersebut, berlaku di semua
  ///   usia. Ambang usia tidak membatasi karena isi catatan umum bisa
  ///   menyebut batas usia sendiri (lihat catatan anomali di
  ///   `docs/progress.md` untuk `cube-bouillon-avoid`).
  bool appliesToAge(int ageMonths) {
    if (ageMonths < 0) return false;
    return switch (warningType) {
      FoodSafetyWarningType.ageRestriction ||
      FoodSafetyWarningType.chokingRisk ||
      FoodSafetyWarningType.textureWarning =>
        ageMonths < minAgeMonths,
      FoodSafetyWarningType.allergen => ageMonths >= minAgeMonths,
      FoodSafetyWarningType.general => true,
    };
  }
}

/// Kumpulan aturan keamanan pangan yang sudah divalidasi.
final class FoodSafetyRules {
  const FoodSafetyRules({required this.version, required this.rules});

  final String version;
  final List<FoodSafetyRule> rules;

  /// True bila semua aturan sudah ditinjau ahli gizi/bidan.
  bool get isReviewed =>
      rules.isNotEmpty && rules.every((rule) => rule.isReviewed);

  /// Aturan yang berlaku untuk [foodId] pada usia [ageMonths], urut:
  /// severity tinggi dulu, lalu urutan berkas. Aturan ganda untuk id yang
  /// sama tidak diduplikasi.
  List<FoodSafetyRule> warningsForFood({
    required String foodId,
    required int ageMonths,
  }) => warningsForFoods([foodId], ageMonths);

  /// Seperti [warningsForFood] tetapi untuk beberapa id pangan (mis. item
  /// scan); satu aturan dikembalikan sekali walau beberapa id cocok.
  List<FoodSafetyRule> warningsForFoods(
    Iterable<String> foodIds,
    int ageMonths,
  ) {
    if (ageMonths < 0) return const [];
    final wanted = foodIds.where((id) => id.trim().isNotEmpty).toSet();
    if (wanted.isEmpty) return const [];

    final indexed = <({int index, FoodSafetyRule rule})>[];
    for (var i = 0; i < rules.length; i++) {
      final rule = rules[i];
      if (!rule.appliesToAge(ageMonths)) continue;
      if (rule.foodIds.any(wanted.contains)) {
        indexed.add((index: i, rule: rule));
      }
    }
    indexed.sort((a, b) {
      final bySeverity = b.rule.severity.rank.compareTo(a.rule.severity.rank);
      return bySeverity != 0 ? bySeverity : a.index.compareTo(b.index);
    });
    return [for (final entry in indexed) entry.rule];
  }
}

/// Parser & validasi ketat `assets/rules/food_safety_rules.json`.
///
/// Berkas milik pemilik proyek; loader tidak mengarang atau memperbaiki isi.
/// Data korup ditolak dengan [InvalidReferenceDataException].
abstract final class FoodSafetyRulesLoader {
  const FoodSafetyRulesLoader._();

  static const String assetName = 'food_safety_rules.json';
  static const int maxMessageLength = 240;
  static const int maxShortMessageLength = 120;
  static const int maxAgeMonths = 120;
  static const int maxSourceLength = 120;
  static const int maxReviewerLength = 80;

  static final RegExp _slugPattern = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
  static final RegExp _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static FoodSafetyRules fromJsonString(String contents) {
    final Object? decoded;
    try {
      decoded = jsonDecode(contents);
    } on FormatException {
      throw const InvalidReferenceDataException(
        '$assetName: JSON tidak valid.',
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw const InvalidReferenceDataException(
        '$assetName: akar dokumen harus berupa objek JSON.',
      );
    }
    return fromJson(decoded);
  }

  static FoodSafetyRules fromJson(Map<String, dynamic> json) {
    final version = json['version'];
    if (version is! String || version.trim().isEmpty) {
      throw const InvalidReferenceDataException(
        '$assetName: "version" wajib ada (string tidak kosong).',
      );
    }

    final rulesRaw = json['rules'];
    if (rulesRaw is! List || rulesRaw.isEmpty) {
      throw const InvalidReferenceDataException(
        '$assetName: "rules" wajib ada dan tidak boleh kosong.',
      );
    }

    final rules = <FoodSafetyRule>[];
    final ids = <String>{};
    for (final entry in rulesRaw) {
      if (entry is! Map<String, dynamic>) {
        throw const InvalidReferenceDataException(
          '$assetName: setiap aturan harus berupa objek JSON.',
        );
      }
      final rule = _parseRule(entry);
      if (!ids.add(rule.id)) {
        throw InvalidReferenceDataException(
          '$assetName: id aturan duplikat: ${rule.id}',
        );
      }
      rules.add(rule);
    }

    return FoodSafetyRules(version: version.trim(), rules: rules);
  }

  static FoodSafetyRule _parseRule(Map<String, dynamic> entry) {
    final id = _requiredText(
      entry,
      'id',
      maxLength: 60,
      allowNewlines: false,
    );
    if (!_slugPattern.hasMatch(id)) {
      throw InvalidReferenceDataException(
        '$assetName: id aturan "$id" harus slug huruf kecil, angka, dan '
        'tanda hubung.',
      );
    }

    final foodIdsRaw = entry['food_ids'];
    if (foodIdsRaw is! List || foodIdsRaw.isEmpty) {
      throw InvalidReferenceDataException(
        '$assetName: "$id" field food_ids harus array tidak kosong.',
      );
    }
    final foodIds = <String>[];
    final seenFoodIds = <String>{};
    for (final raw in foodIdsRaw) {
      if (raw is! String || raw.trim().isEmpty) {
        throw InvalidReferenceDataException(
          '$assetName: "$id" memiliki food_ids kosong atau bukan teks.',
        );
      }
      final foodId = raw.trim();
      if (!_slugPattern.hasMatch(foodId)) {
        throw InvalidReferenceDataException(
          '$assetName: "$id" memiliki food_ids tidak valid: $foodId',
        );
      }
      if (!seenFoodIds.add(foodId)) {
        throw InvalidReferenceDataException(
          '$assetName: "$id" mengulang food_ids: $foodId',
        );
      }
      foodIds.add(foodId);
    }

    final minAge = entry['min_age_months'];
    if (minAge is! int || minAge < 0 || minAge > maxAgeMonths) {
      throw InvalidReferenceDataException(
        '$assetName: "$id" min_age_months harus bilangan bulat 0–$maxAgeMonths.',
      );
    }

    final typeRaw = entry['warning_type'];
    final warningType = typeRaw is String
        ? FoodSafetyWarningType.fromCode(typeRaw.trim())
        : null;
    if (warningType == null) {
      throw InvalidReferenceDataException(
        '$assetName: "$id" warning_type tidak dikenal: $typeRaw',
      );
    }

    final severityRaw = entry['severity'];
    final severity = severityRaw is String
        ? FoodSafetySeverity.fromCode(severityRaw.trim())
        : null;
    if (severity == null) {
      throw InvalidReferenceDataException(
        '$assetName: "$id" severity tidak dikenal: $severityRaw',
      );
    }

    final message = _requiredText(
      entry,
      'message',
      prefix: '"$id" ',
      maxLength: maxMessageLength,
      allowNewlines: false,
    );

    final shortRaw = entry['short_message'];
    final shortMessage = shortRaw == null
        ? message
        : _requiredText(
            entry,
            'short_message',
            prefix: '"$id" ',
            maxLength: maxShortMessageLength,
            allowNewlines: false,
          );

    final reviewedBy = _optionalText(
      entry,
      'reviewed_by',
      prefix: '"$id" ',
      maxLength: maxReviewerLength,
    );
    final reviewedOn = _optionalDate(entry, 'reviewed_on', prefix: '"$id" ');
    final source = _optionalText(
      entry,
      'source',
      prefix: '"$id" ',
      maxLength: maxSourceLength,
      allowNewlines: false,
    );

    return FoodSafetyRule(
      id: id,
      foodIds: foodIds,
      minAgeMonths: minAge,
      warningType: warningType,
      severity: severity,
      message: message,
      shortMessage: shortMessage,
      reviewedBy: reviewedBy,
      reviewedOn: reviewedOn,
      source: source,
    );
  }

  static String _requiredText(
    Map<String, dynamic> entry,
    String key, {
    String prefix = '',
    required int maxLength,
    bool allowNewlines = true,
  }) {
    final value = entry[key];
    if (value is! String || value.trim().isEmpty) {
      throw InvalidReferenceDataException(
        '$assetName: $prefix$key wajib berupa teks tidak kosong.',
      );
    }
    final trimmed = value.trim();
    if (trimmed.length > maxLength) {
      throw InvalidReferenceDataException(
        '$assetName: $prefix$key melebihi $maxLength karakter.',
      );
    }
    if (!allowNewlines && (trimmed.contains('\n') || trimmed.contains('\r'))) {
      throw InvalidReferenceDataException(
        '$assetName: $prefix$key tidak boleh berisi baris baru.',
      );
    }
    return trimmed;
  }

  static String? _optionalText(
    Map<String, dynamic> entry,
    String key, {
    String prefix = '',
    required int maxLength,
    bool allowNewlines = true,
  }) {
    final value = entry[key];
    if (value == null) return null;
    if (value is! String || value.trim().isEmpty) {
      throw InvalidReferenceDataException(
        '$assetName: $prefix$key harus null atau teks tidak kosong.',
      );
    }
    final trimmed = value.trim();
    if (trimmed.length > maxLength) {
      throw InvalidReferenceDataException(
        '$assetName: $prefix$key melebihi $maxLength karakter.',
      );
    }
    if (!allowNewlines && (trimmed.contains('\n') || trimmed.contains('\r'))) {
      throw InvalidReferenceDataException(
        '$assetName: $prefix$key tidak boleh berisi baris baru.',
      );
    }
    return trimmed;
  }

  static String? _optionalDate(
    Map<String, dynamic> entry,
    String key, {
    String prefix = '',
  }) {
    final value = entry[key];
    if (value == null) return null;
    if (value is! String || !_datePattern.hasMatch(value)) {
      throw InvalidReferenceDataException(
        '$assetName: $prefix$key harus null atau tanggal YYYY-MM-DD.',
      );
    }
    final parsed = DateTime.tryParse(value);
    final parts = value.split('-').map(int.parse).toList();
    final valid =
        parsed != null &&
        parsed.year == parts[0] &&
        parsed.month == parts[1] &&
        parsed.day == parts[2];
    if (!valid) {
      throw InvalidReferenceDataException(
        '$assetName: $prefix$key bukan tanggal yang valid: $value',
      );
    }
    return value;
  }
}
