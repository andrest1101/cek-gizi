import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cekgizi/core/config/app_config.dart';
import 'package:cekgizi/core/storage/local_prefs.dart';
import 'package:cekgizi/features/account/domain/entities/export_document.dart';
import 'package:cekgizi/features/account/domain/repositories/data_export_repository.dart';
import 'package:cekgizi/features/account/domain/services/export_serializer.dart';

/// Implementasi ekspor: baca baris milik pengguna via Supabase (RLS),
/// serialize di perangkat, tulis ke folder sementara, lalu share sheet.
final class DataExportRepositoryImpl implements DataExportRepository {
  DataExportRepositoryImpl(
    this._client,
    this._prefs, {
    Future<Directory> Function()? tempDirectory,
    Future<void> Function(List<ExportDocument> documents)? share,
  }) : _tempDirectory = tempDirectory ?? getTemporaryDirectory,
       _share = share;

  final SupabaseClient _client;
  final LocalPrefs _prefs;
  final Future<Directory> Function() _tempDirectory;
  final Future<void> Function(List<ExportDocument> documents)? _share;

  /// Tabel milik pengguna yang ikut diekspor (urutan = urutan di JSON).
  static const List<String> tables = [
    'children',
    'growth_measurements',
    'food_logs',
    'chat_messages',
    'user_consents',
    'ai_usage',
  ];

  @override
  Future<List<ExportDocument>> buildExport(ExportFormat format) async {
    try {
      final exportedAt = DateTime.now();
      final user = _client.auth.currentUser;
      final rowsByTable = <String, List<Map<String, Object?>>>{};
      for (final table in DataExportRepositoryImpl.tables) {
        final rows = await _client.from(table).select();
        rowsByTable[table] = [
          for (final row in rows) Map<String, Object?>.from(row),
        ];
      }
      final snapshot = ExportSnapshot(
        exportedAt: exportedAt,
        account: {
          'user_id': user?.id,
          'email': user?.email,
          'is_anonymous': user?.isAnonymous ?? true,
          'app_version': AppConfig.appVersion,
          'theme_mode': _prefs.themeMode,
          'reminder_monthly_enabled': _prefs.reminderMonthlyEnabled,
          'reminder_monthly_day': _prefs.reminderMonthlyDay,
          'reminder_daily_enabled': _prefs.reminderDailyEnabled,
          'reminder_daily_hour': _prefs.reminderDailyHour,
          'reminder_daily_minute': _prefs.reminderDailyMinute,
          'child_profile_photos_included': false,
        },
        tables: rowsByTable,
      );
      return ExportSerializer.build(snapshot, format);
    } on ExportFailure {
      rethrow;
    } catch (_) {
      throw const ExportFailure();
    }
  }

  @override
  Future<void> shareDocuments(List<ExportDocument> documents) =>
      (_share ?? _shareWithSystem)(documents);

  Future<void> _shareWithSystem(List<ExportDocument> documents) async {
    final base = await _tempDirectory();
    final folder = Directory(
      '${base.path}${Platform.pathSeparator}'
      'cekgizi_export_${DateTime.now().millisecondsSinceEpoch}',
    );
    await folder.create(recursive: true);
    try {
      final files = <XFile>[];
      for (final document in documents) {
        final file = File(
          '${folder.path}${Platform.pathSeparator}${document.fileName}',
        );
        final bytes = document.bytes;
        if (bytes != null) {
          await file.writeAsBytes(bytes, flush: false);
        } else {
          await file.writeAsString(document.content, flush: false);
        }
        files.add(XFile(file.path, mimeType: document.mimeType));
      }
      await SharePlus.instance.share(
        ShareParams(
          files: files,
          subject: 'Ekspor data ${AppConfig.appName}',
          text:
              'Data ini berasal dari ${AppConfig.appName}. Simpan di tempat '
              'aman karena berisi informasi anak.',
        ),
      );
    } finally {
      try {
        await folder.delete(recursive: true);
      } catch (_) {
        // File sementara di cache; pembersihan gagal tidak menggagalkan UX.
      }
    }
  }
}
