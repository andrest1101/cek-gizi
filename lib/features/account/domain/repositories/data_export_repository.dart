import 'package:cekgizi/features/account/domain/entities/export_document.dart';

/// Kontrak ekspor data pengguna: menyusun berkas lalu membagikannya lewat
/// share sheet perangkat. Tidak ada data yang diunggah.
abstract interface class DataExportRepository {
  /// Susun berkas ekspor (JSON/CSV/Excel) dari data milik pengguna aktif.
  Future<List<ExportDocument>> buildExport(ExportFormat format);

  /// Bagikan berkas lewat share sheet sistem.
  Future<void> shareDocuments(List<ExportDocument> documents);
}
