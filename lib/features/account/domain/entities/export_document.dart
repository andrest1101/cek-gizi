import 'dart:typed_data';

/// Format berkas ekspor yang ditawarkan ke pengguna.
enum ExportFormat { json, csv, xlsx }

/// Satu berkas hasil ekspor (belum ditulis ke disk).
///
/// Berkas teks (JSON/CSV) memakai [content]; berkas biner (Excel `.xlsx`)
/// memakai [bytes]. Salah satu terisi sesuai format.
final class ExportDocument {
  const ExportDocument({
    required this.fileName,
    required this.mimeType,
    this.content = '',
    this.bytes,
  });

  final String fileName;
  final String mimeType;
  final String content;
  final Uint8List? bytes;

  bool get isBinary => bytes != null;
}

/// Data mentah siap serialize: info akun + baris per tabel.
///
/// Nilai baris berasal langsung dari database milik pengguna (RLS), jadi
/// bentuknya peta JSON yang siap ditulis tanpa transformasi data gizi.
final class ExportSnapshot {
  const ExportSnapshot({
    required this.exportedAt,
    required this.account,
    required this.tables,
  });

  final DateTime exportedAt;
  final Map<String, Object?> account;
  final Map<String, List<Map<String, Object?>>> tables;
}

/// Kegagalan ekspor yang bisa ditampilkan ramah di UI.
final class ExportFailure implements Exception {
  const ExportFailure([this.code = 'export_failed']);

  final String code;

  @override
  String toString() => 'ExportFailure($code)';
}
