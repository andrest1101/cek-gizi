import 'dart:convert';

import 'package:cekgizi/core/config/app_config.dart';
import 'package:cekgizi/features/account/domain/entities/export_document.dart';

/// Mengubah [ExportSnapshot] menjadi berkas JSON atau CSV.
///
/// Fungsi murni (tanpa Flutter/plugin) agar isi ekspor bisa diuji penuh:
/// - JSON: satu berkas berisi info akun + semua tabel.
/// - CSV: satu berkas per tabel (RFC 4180), urutan kolom stabil.
abstract final class ExportSerializer {
  const ExportSerializer._();

  /// Urutan kolom yang enak dibaca untuk tabel yang dikenal; kolom lain
  /// ditambahkan di belakang secara alfabetis agar tidak ada data hilang.
  static const Map<String, List<String>> preferredColumns = {
    'children': [
      'id',
      'nickname',
      'birth_date',
      'sex',
      'avatar_key',
      'created_at',
    ],
    'growth_measurements': [
      'id',
      'child_id',
      'measured_on',
      'weight_kg',
      'length_height_cm',
      'measure_mode',
      'age_months',
      'haz',
      'waz',
      'whz',
      'status_haz',
      'status_waz',
      'status_whz',
      'ref_version',
      'note',
      'created_at',
    ],
    'food_logs': [
      'id',
      'child_id',
      'eaten_at',
      'meal_type',
      'source',
      'items',
      'groups',
      'created_at',
    ],
    'chat_messages': [
      'id',
      'child_id',
      'role',
      'content',
      'safety_flag',
      'created_at',
    ],
    'user_consents': ['id', 'user_id', 'consent_version', 'accepted_at'],
    'ai_usage': ['user_id', 'usage_date', 'scan_count', 'chat_count'],
  };

  static List<ExportDocument> build(
    ExportSnapshot snapshot,
    ExportFormat format,
  ) {
    switch (format) {
      case ExportFormat.json:
        return [_jsonDocument(snapshot)];
      case ExportFormat.csv:
        return [
          for (final entry in snapshot.tables.entries)
            _csvDocument(
              table: entry.key,
              rows: entry.value,
              exportedAt: snapshot.exportedAt,
            ),
        ];
    }
  }

  static String fileStamp(DateTime value) {
    final local = value.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    return '${local.year}${two(local.month)}${two(local.day)}-'
        '${two(local.hour)}${two(local.minute)}${two(local.second)}';
  }

  static ExportDocument _jsonDocument(ExportSnapshot snapshot) {
    final payload = <String, Object?>{
      'app': AppConfig.appName,
      'format_version': 1,
      'exported_at': snapshot.exportedAt.toUtc().toIso8601String(),
      'account': snapshot.account,
      ...snapshot.tables,
    };
    return ExportDocument(
      fileName:
          '${AppConfig.appName.toLowerCase().replaceAll(' ', '-')}-export-'
          '${fileStamp(snapshot.exportedAt)}.json',
      mimeType: 'application/json',
      content: const JsonEncoder.withIndent('  ').convert(payload),
    );
  }

  static ExportDocument _csvDocument({
    required String table,
    required List<Map<String, Object?>> rows,
    required DateTime exportedAt,
  }) {
    final columns = columnsFor(table, rows);
    final buffer = StringBuffer();
    buffer.writeln(columns.map(_escapeCsv).join(','));
    for (final row in rows) {
      buffer.writeln(
        columns.map((column) => _escapeCsv(_cell(row[column]))).join(','),
      );
    }
    return ExportDocument(
      fileName: 'cekgizi-$table-${fileStamp(exportedAt)}.csv',
      mimeType: 'text/csv',
      content: buffer.toString(),
    );
  }

  /// Kolom tabel: urutan pilihan dulu (yang ada di data), sisa alfabetis.
  static List<String> columnsFor(
    String table,
    List<Map<String, Object?>> rows,
  ) {
    final present = <String>{for (final row in rows) ...row.keys};
    final preferred = preferredColumns[table] ?? const <String>[];
    final ordered = <String>[
      for (final column in preferred)
        if (present.remove(column)) column,
    ];
    ordered.addAll(present.toList()..sort());
    // Tabel kosong tetap punya header yang bermakna.
    if (ordered.isEmpty && preferred.isNotEmpty) return List.of(preferred);
    return ordered;
  }

  static String _cell(Object? value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is num || value is bool) return value.toString();
    return jsonEncode(value);
  }

  static String _escapeCsv(String value) {
    final needsQuote =
        value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuote) return value;
    return '"${value.replaceAll('"', '""')}"';
  }
}
