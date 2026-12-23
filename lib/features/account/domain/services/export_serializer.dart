import 'dart:convert';

import 'package:cekgizi/core/config/app_config.dart';
import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/utils/date_format.dart';
import 'package:cekgizi/features/account/domain/entities/export_document.dart';
import 'package:cekgizi/features/account/domain/services/xlsx_workbook_writer.dart';

/// Mengubah [ExportSnapshot] menjadi berkas JSON, CSV, atau Excel (`.xlsx`).
///
/// Fungsi murni (tanpa Flutter/plugin) agar isi ekspor bisa diuji penuh:
/// - JSON: satu berkas berisi info akun + semua tabel.
/// - CSV: satu berkas laporan berbahasa Indonesia dengan bagian-bagian
///   yang mudah dibaca (RFC 4180, UTF-8 BOM, akhir baris CRLF, urutan
///   baris stabil).
/// - Excel: satu berkas `.xlsx` berisi beberapa sheet (satu tabel per
///   sheet, plus ringkasan), lebar kolom menyesuaikan isi, header
///   dibekukan, dan angka disimpan sebagai angka Excel.
abstract final class ExportSerializer {
  const ExportSerializer._();

  static List<ExportDocument> build(
    ExportSnapshot snapshot,
    ExportFormat format,
  ) {
    switch (format) {
      case ExportFormat.json:
        return [_jsonDocument(snapshot)];
      case ExportFormat.csv:
        return [_csvReport(snapshot)];
      case ExportFormat.xlsx:
        return [_xlsxReport(snapshot)];
    }
  }

  static String fileStamp(DateTime value) {
    final local = value.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    return '${local.year}${two(local.month)}${two(local.day)}-'
        '${two(local.hour)}${two(local.minute)}${two(local.second)}';
  }

  static String _fileBase(DateTime value) =>
      '${AppConfig.appName.toLowerCase().replaceAll(' ', '-')}-export-'
      '${fileStamp(value)}';

  static ExportDocument _jsonDocument(ExportSnapshot snapshot) {
    final payload = <String, Object?>{
      'app': AppConfig.appName,
      'format_version': 1,
      'exported_at': snapshot.exportedAt.toUtc().toIso8601String(),
      'account': snapshot.account,
      ...snapshot.tables,
    };
    return ExportDocument(
      fileName: '${_fileBase(snapshot.exportedAt)}.json',
      mimeType: 'application/json',
      content: const JsonEncoder.withIndent('  ').convert(payload),
    );
  }

  static ExportDocument _csvReport(ExportSnapshot snapshot) {
    final exportedAt = snapshot.exportedAt.toLocal();
    final report = _ReportTables.from(snapshot);
    final lines = <String>[];

    void addRow(List<Object?> cells) {
      lines.add(cells.map((cell) => _escapeCsv(_cellText(cell))).join(','));
    }

    void addSection(
      String title,
      List<String> headers,
      List<List<Object?>> rows,
    ) {
      if (lines.isNotEmpty) lines.add('');
      lines.add(_escapeCsv(title));
      if (rows.isEmpty) {
        lines.add(_escapeCsv(AppStrings.exportCsvNoData));
        return;
      }
      addRow(headers);
      for (final row in rows) {
        addRow(row);
      }
    }

    addRow([AppStrings.exportCsvReportTitle]);
    addRow([
      AppStrings.exportCsvExportedAtLabel,
      IdDateFormat.dateTime(exportedAt),
    ]);
    addRow([AppStrings.exportCsvAppVersionLabel, AppConfig.appVersion]);

    addSection(
      AppStrings.exportCsvSectionChildren,
      AppStrings.exportCsvChildrenHeaders,
      report.children,
    );
    addSection(
      AppStrings.exportCsvSectionMeasurements,
      AppStrings.exportCsvMeasurementHeaders,
      report.measurements,
    );
    addSection(
      AppStrings.exportCsvSectionFoodLogs,
      AppStrings.exportCsvFoodLogHeaders,
      report.foodLogs,
    );
    addSection(
      AppStrings.exportCsvSectionChat,
      AppStrings.exportCsvChatHeaders,
      report.chat,
    );
    addSection(
      AppStrings.exportCsvSectionConsents,
      AppStrings.exportCsvConsentHeaders,
      report.consents,
    );
    addSection(
      AppStrings.exportCsvSectionAiUsage,
      AppStrings.exportCsvAiUsageHeaders,
      report.aiUsage,
    );

    final buffer = StringBuffer('\uFEFF');
    buffer.write(lines.join('\r\n'));
    buffer.write('\r\n');
    return ExportDocument(
      fileName: '${_fileBase(snapshot.exportedAt)}.csv',
      mimeType: 'text/csv',
      content: buffer.toString(),
    );
  }

  static ExportDocument _xlsxReport(ExportSnapshot snapshot) {
    final exportedAt = snapshot.exportedAt.toLocal();
    final report = _ReportTables.from(snapshot);
    final summaryRows = <List<Object?>>[
      [AppStrings.exportCsvReportTitle],
      const [],
      [AppStrings.exportCsvExportedAtLabel, IdDateFormat.dateTime(exportedAt)],
      [AppStrings.exportCsvAppVersionLabel, AppConfig.appVersion],
      const [],
      [AppStrings.exportXlsxSummarySection],
      [
        AppStrings.exportXlsxSummaryPartHeader,
        AppStrings.exportXlsxSummaryRowCountHeader,
      ],
      [AppStrings.exportXlsxSheetChildren, report.children.length],
      [AppStrings.exportXlsxSheetMeasurements, report.measurements.length],
      [AppStrings.exportXlsxSheetFoodLogs, report.foodLogs.length],
      [AppStrings.exportXlsxSheetChat, report.chat.length],
      [AppStrings.exportXlsxSheetConsents, report.consents.length],
      [AppStrings.exportXlsxSheetAiUsage, report.aiUsage.length],
    ];
    final sheets = <XlsxSheet>[
      XlsxSheet(
        name: AppStrings.exportXlsxSheetSummary,
        rows: summaryRows,
        titleRowIndexes: const {0},
        headerRowIndexes: const {6},
        boldRowIndexes: const {5},
        maxColumnWidth: 46,
      ),
      _xlsxDataSheet(
        name: AppStrings.exportXlsxSheetChildren,
        headers: AppStrings.exportCsvChildrenHeaders,
        rows: report.children,
      ),
      _xlsxDataSheet(
        name: AppStrings.exportXlsxSheetMeasurements,
        headers: AppStrings.exportCsvMeasurementHeaders,
        rows: report.measurements,
      ),
      _xlsxDataSheet(
        name: AppStrings.exportXlsxSheetFoodLogs,
        headers: AppStrings.exportCsvFoodLogHeaders,
        rows: report.foodLogs,
      ),
      _xlsxDataSheet(
        name: AppStrings.exportXlsxSheetChat,
        headers: AppStrings.exportCsvChatHeaders,
        rows: report.chat,
        maxColumnWidth: 58,
      ),
      _xlsxDataSheet(
        name: AppStrings.exportXlsxSheetConsents,
        headers: AppStrings.exportCsvConsentHeaders,
        rows: report.consents,
      ),
      _xlsxDataSheet(
        name: AppStrings.exportXlsxSheetAiUsage,
        headers: AppStrings.exportCsvAiUsageHeaders,
        rows: report.aiUsage,
      ),
    ];
    final bytes = XlsxWorkbookWriter.build(
      sheets: sheets,
      createdAt: exportedAt,
      creator: AppConfig.appName,
    );
    return ExportDocument(
      fileName: '${_fileBase(snapshot.exportedAt)}.xlsx',
      mimeType:
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      bytes: bytes,
    );
  }

  static XlsxSheet _xlsxDataSheet({
    required String name,
    required List<String> headers,
    required List<List<Object?>> rows,
    double maxColumnWidth = 46,
  }) {
    final hasRows = rows.isNotEmpty;
    final emptyRow = <Object?>[
      AppStrings.exportCsvNoData,
      for (var i = 1; i < headers.length; i++) '',
    ];
    return XlsxSheet(
      name: name,
      rows: [
        [...headers],
        if (hasRows) ...rows else emptyRow,
      ],
      headerRowIndexes: const {0},
      freezeRows: 1,
      autoFilter: hasRows,
      maxColumnWidth: maxColumnWidth,
    );
  }

  static List<Map<String, Object?>> _tableRows(
    ExportSnapshot snapshot,
    String table,
  ) => snapshot.tables[table] ?? const <Map<String, Object?>>[];

  static List<List<Object?>> _childrenRows(
    List<Map<String, Object?>> rows,
    DateTime exportedAt,
  ) {
    final entries = rows.asMap().entries.toList()
      ..sort((a, b) {
        final byName = _compareText(
          _text(a.value['nickname']),
          _text(b.value['nickname']),
        );
        if (byName != 0) return byName;
        return a.key.compareTo(b.key);
      });
    return [for (final entry in entries) _childRow(entry.value, exportedAt)];
  }

  static List<Object?> _childRow(
    Map<String, Object?> row,
    DateTime exportedAt,
  ) {
    final birthRaw = _text(row['birth_date']);
    final birth = _dateOnly(birthRaw);
    final age = birth == null ? null : _completedMonths(birth, exportedAt);
    return [
      _text(row['nickname']) ?? '',
      birth != null ? IdDateFormat.full(birth) : (birthRaw ?? ''),
      _sexLabel(_text(row['sex'])),
      age,
    ];
  }

  static List<List<Object?>> _measurementRows(
    List<Map<String, Object?>> rows,
    Map<String, String> childrenById,
  ) {
    final entries = rows.asMap().entries.toList()
      ..sort((a, b) {
        var cmp = _compareTime(a.value['measured_on'], b.value['measured_on']);
        if (cmp != 0) return cmp;
        cmp = _compareTime(a.value['created_at'], b.value['created_at']);
        if (cmp != 0) return cmp;
        cmp = _compareText(
          _childName(childrenById, a.value['child_id']),
          _childName(childrenById, b.value['child_id']),
        );
        if (cmp != 0) return cmp;
        return a.key.compareTo(b.key);
      });
    return [
      for (final entry in entries) _measurementRow(entry.value, childrenById),
    ];
  }

  static List<Object?> _measurementRow(
    Map<String, Object?> row,
    Map<String, String> childrenById,
  ) {
    final measuredRaw = _text(row['measured_on']);
    final measured = _dateOnly(measuredRaw);
    return [
      _childName(childrenById, row['child_id']),
      measured != null ? IdDateFormat.full(measured) : (measuredRaw ?? ''),
      _numeric(row['age_months']),
      _numeric(row['weight_kg']),
      _numeric(row['length_height_cm']),
      _measureModeLabel(_text(row['measure_mode'])),
      _numeric(row['haz']),
      _statusLabel(row['status_haz'], AppStrings.officialCategoryHaz),
      _numeric(row['waz']),
      _statusLabel(row['status_waz'], AppStrings.officialCategoryWaz),
      _numeric(row['whz']),
      _statusLabel(row['status_whz'], AppStrings.officialCategoryWhz),
      _text(row['note']) ?? '',
    ];
  }

  static List<List<Object?>> _foodLogRows(
    List<Map<String, Object?>> rows,
    Map<String, String> childrenById,
  ) {
    final entries = rows.asMap().entries.toList()
      ..sort((a, b) {
        var cmp = _compareTime(a.value['eaten_at'], b.value['eaten_at']);
        if (cmp != 0) return cmp;
        cmp = _compareTime(a.value['created_at'], b.value['created_at']);
        if (cmp != 0) return cmp;
        return a.key.compareTo(b.key);
      });
    final result = <List<Object?>>[];
    for (final entry in entries) {
      final row = entry.value;
      final eaten = _timestamp(row['eaten_at']);
      final eatenRaw = _text(row['eaten_at']);
      final date = eaten != null ? IdDateFormat.full(eaten) : (eatenRaw ?? '');
      final time = eaten != null ? _clockTime(eaten) : '';
      final childName = _childName(childrenById, row['child_id']);
      final mealType = _mealTypeLabel(_text(row['meal_type']));
      final source = _sourceLabel(_text(row['source']));
      final logGroups = _strings(row['groups']);
      final items = _maps(row['items']);
      if (items.isEmpty) {
        result.add([
          childName,
          date,
          time,
          mealType,
          source,
          '',
          '',
          _groupsLabel(logGroups),
        ]);
        continue;
      }
      for (final item in items) {
        final itemGroups = _strings(item['groups']);
        result.add([
          childName,
          date,
          time,
          mealType,
          source,
          _text(item['name']) ?? '',
          _portionLabel(_text(item['portion'])),
          _groupsLabel(itemGroups.isEmpty ? logGroups : itemGroups),
        ]);
      }
    }
    return result;
  }

  static List<List<Object?>> _chatRows(
    List<Map<String, Object?>> rows,
    Map<String, String> childrenById,
  ) {
    final entries = rows.asMap().entries.toList()
      ..sort((a, b) {
        final cmp = _compareTime(a.value['created_at'], b.value['created_at']);
        if (cmp != 0) return cmp;
        return a.key.compareTo(b.key);
      });
    return [for (final entry in entries) _chatRow(entry.value, childrenById)];
  }

  static List<Object?> _chatRow(
    Map<String, Object?> row,
    Map<String, String> childrenById,
  ) {
    final created = _timestamp(row['created_at']);
    final createdRaw = _text(row['created_at']);
    final childId = _text(row['child_id']);
    final childName = childId == null || childId.isEmpty
        ? AppStrings.exportCsvChildGeneral
        : _childName(childrenById, childId);
    return [
      childName,
      created != null ? IdDateFormat.full(created) : (createdRaw ?? ''),
      created != null ? _clockTime(created) : '',
      _roleLabel(_text(row['role'])),
      _text(row['content']) ?? '',
      _safetyLabel(_text(row['safety_flag'])),
    ];
  }

  static List<List<Object?>> _consentRows(List<Map<String, Object?>> rows) {
    final entries = rows.asMap().entries.toList()
      ..sort((a, b) {
        final cmp = _compareTime(
          a.value['accepted_at'],
          b.value['accepted_at'],
        );
        if (cmp != 0) return cmp;
        return a.key.compareTo(b.key);
      });
    return [for (final entry in entries) _consentRow(entry.value)];
  }

  static List<Object?> _consentRow(Map<String, Object?> row) {
    final accepted = _timestamp(row['accepted_at']);
    final acceptedRaw = _text(row['accepted_at']);
    return [
      _text(row['version']) ?? '',
      accepted != null ? IdDateFormat.dateTime(accepted) : (acceptedRaw ?? ''),
    ];
  }

  static List<List<Object?>> _aiUsageRows(List<Map<String, Object?>> rows) {
    final entries = rows.asMap().entries.toList()
      ..sort((a, b) {
        final cmp = _compareTime(
          a.value['day'] ?? a.value['usage_date'],
          b.value['day'] ?? b.value['usage_date'],
        );
        if (cmp != 0) return cmp;
        return a.key.compareTo(b.key);
      });
    return [for (final entry in entries) _aiUsageRow(entry.value)];
  }

  static List<Object?> _aiUsageRow(Map<String, Object?> row) {
    final dateRaw = _text(row['day']) ?? _text(row['usage_date']);
    final date = _dateOnly(dateRaw);
    return [
      date != null ? IdDateFormat.full(date) : (dateRaw ?? ''),
      _numeric(row['scan_count']),
      _numeric(row['chat_count']),
    ];
  }

  static String _childName(Map<String, String> childrenById, Object? childId) {
    final id = _text(childId);
    if (id == null || id.isEmpty) return '-';
    final name = childrenById[id];
    return name == null || name.isEmpty ? '-' : name;
  }

  static String _sexLabel(String? raw) => switch (raw) {
    'male' => AppStrings.childSexMale,
    'female' => AppStrings.childSexFemale,
    _ => raw ?? '',
  };

  static String _measureModeLabel(String? raw) => switch (raw) {
    'lying' => AppStrings.growthMeasureModeLying,
    'standing' => AppStrings.growthMeasureModeStanding,
    _ => raw ?? '',
  };

  static String _mealTypeLabel(String? raw) => switch (raw) {
    'breakfast' => AppStrings.mealBreakfast,
    'lunch' => AppStrings.mealLunch,
    'dinner' => AppStrings.mealDinner,
    'snack' => AppStrings.mealSnack,
    _ => raw ?? '',
  };

  static String _sourceLabel(String? raw) => switch (raw) {
    'scan' => AppStrings.exportCsvSourceScan,
    'manual' => AppStrings.exportCsvSourceManual,
    'recipe' => AppStrings.exportCsvSourceRecipe,
    _ => raw ?? '',
  };

  static String _portionLabel(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    return switch (raw) {
      'sedikit' => AppStrings.portionLittle,
      'sedang' => AppStrings.portionMedium,
      'habis' => AppStrings.portionFinished,
      _ => raw,
    };
  }

  static String _roleLabel(String? raw) => switch (raw) {
    'user' => AppStrings.exportCsvRoleUser,
    'assistant' => AppStrings.exportCsvRoleAssistant,
    _ => raw ?? '',
  };

  static String _safetyLabel(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    return switch (raw) {
      'none' => AppStrings.exportCsvSafetyNone,
      'refer_doctor' => AppStrings.exportCsvSafetyRefer,
      'emergency' => AppStrings.exportCsvSafetyEmergency,
      _ => raw,
    };
  }

  static String _statusLabel(Object? raw, Map<String, String> labels) {
    final code = _text(raw);
    if (code == null || code.isEmpty) return '';
    return labels[code] ?? code;
  }

  static String _groupsLabel(List<String> codes) =>
      codes.map(AppStrings.groupLabel).join('; ');

  static String? _text(Object? value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is DateTime) return value.toIso8601String();
    return value.toString();
  }

  /// Angka disimpan sebagai `num` agar di Excel bisa dihitung/diurutkan;
  /// teks yang bukan angka dipertahankan apa adanya.
  static Object? _numeric(Object? value) {
    if (value == null) return null;
    if (value is num) return value;
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;
      return num.tryParse(trimmed) ?? trimmed;
    }
    return value;
  }

  static String _cellText(Object? value) {
    if (value == null) return '';
    if (value is DateTime) return value.toIso8601String();
    return value.toString();
  }

  static DateTime? _dateOnly(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final normalized = raw.length >= 10 ? raw.substring(0, 10) : raw;
    return DateTime.tryParse(normalized);
  }

  static DateTime? _timestamp(Object? value) {
    if (value is DateTime) return value.toLocal();
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value)?.toLocal();
    }
    return null;
  }

  static String _clockTime(DateTime value) {
    String two(int number) => number.toString().padLeft(2, '0');
    return '${two(value.hour)}:${two(value.minute)}';
  }

  static int? _completedMonths(DateTime birth, DateTime at) {
    final b = DateTime(birth.year, birth.month, birth.day);
    final a = DateTime(at.year, at.month, at.day);
    if (a.isBefore(b)) return null;
    var months = (a.year - b.year) * 12 + a.month - b.month;
    if (a.day < b.day) months -= 1;
    return months;
  }

  static int? _timeKey(Object? value) {
    final parsed = value is DateTime
        ? value
        : value is String
        ? DateTime.tryParse(value)
        : null;
    return parsed?.microsecondsSinceEpoch;
  }

  static int _compareTime(Object? a, Object? b) {
    final left = _timeKey(a);
    final right = _timeKey(b);
    if (left == null && right == null) return 0;
    if (left == null) return 1;
    if (right == null) return -1;
    return left.compareTo(right);
  }

  static int _compareText(String? a, String? b) =>
      (a ?? '').toLowerCase().compareTo((b ?? '').toLowerCase());

  static List<Map<Object?, Object?>> _maps(Object? value) {
    if (value is! List) return const <Map<Object?, Object?>>[];
    final result = <Map<Object?, Object?>>[];
    for (final item in value) {
      if (item is Map) {
        result.add(item.cast<Object?, Object?>());
      }
    }
    return result;
  }

  static List<String> _strings(Object? value) {
    if (value is! List) return const <String>[];
    return [
      for (final item in value)
        if (item != null) item.toString(),
    ];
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

/// Baris laporan yang sudah diterjemahkan dan diurutkan, dipakai bersama
/// oleh keluaran CSV dan Excel agar isinya identik.
final class _ReportTables {
  const _ReportTables({
    required this.children,
    required this.measurements,
    required this.foodLogs,
    required this.chat,
    required this.consents,
    required this.aiUsage,
  });

  final List<List<Object?>> children;
  final List<List<Object?>> measurements;
  final List<List<Object?>> foodLogs;
  final List<List<Object?>> chat;
  final List<List<Object?>> consents;
  final List<List<Object?>> aiUsage;

  factory _ReportTables.from(ExportSnapshot snapshot) {
    final children = ExportSerializer._tableRows(snapshot, 'children');
    final childrenById = <String, String>{};
    for (final row in children) {
      final id = ExportSerializer._text(row['id']);
      if (id != null && id.isNotEmpty) {
        childrenById[id] = ExportSerializer._text(row['nickname']) ?? '';
      }
    }
    final exportedAt = snapshot.exportedAt.toLocal();
    return _ReportTables(
      children: ExportSerializer._childrenRows(children, exportedAt),
      measurements: ExportSerializer._measurementRows(
        ExportSerializer._tableRows(snapshot, 'growth_measurements'),
        childrenById,
      ),
      foodLogs: ExportSerializer._foodLogRows(
        ExportSerializer._tableRows(snapshot, 'food_logs'),
        childrenById,
      ),
      chat: ExportSerializer._chatRows(
        ExportSerializer._tableRows(snapshot, 'chat_messages'),
        childrenById,
      ),
      consents: ExportSerializer._consentRows(
        ExportSerializer._tableRows(snapshot, 'user_consents'),
      ),
      aiUsage: ExportSerializer._aiUsageRows(
        ExportSerializer._tableRows(snapshot, 'ai_usage'),
      ),
    );
  }
}
