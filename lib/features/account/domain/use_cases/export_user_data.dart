import 'package:cekgizi/features/account/domain/entities/export_document.dart';
import 'package:cekgizi/features/account/domain/repositories/data_export_repository.dart';

/// Ekspor data pengguna: susun berkas, lalu buka share sheet.
///
/// Mengembalikan jumlah berkas yang dibagikan (0 bila tidak ada data).
final class ExportUserData {
  const ExportUserData(this._repository);

  final DataExportRepository _repository;

  Future<int> call(ExportFormat format) async {
    final documents = await _repository.buildExport(format);
    if (documents.isEmpty) return 0;
    await _repository.shareDocuments(documents);
    return documents.length;
  }
}
