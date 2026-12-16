/// Satu pangan lokal dari `foods_id.json` (PRD §9.1).
///
/// [groups] memakai kode kelompok resmi PRD §3.7 dan boleh kosong untuk
/// bahan tanpa kelompok pangan (mis. garam): UI wajib meminta pengguna
/// memilih kelompok secara manual sebelum menyimpan.
final class FoodItem {
  const FoodItem({
    required this.id,
    required this.name,
    this.aliases = const [],
    this.groups = const [],
    this.reviewedBy,
    this.reviewedOn,
  });

  final String id;
  final String name;

  /// Nama lain yang bisa dipakai untuk mencari (mis. "kedelai" untuk tempe).
  final List<String> aliases;

  /// Kode kelompok pangan resmi (8 kode PRD §3.7).
  final List<String> groups;

  final String? reviewedBy;
  final DateTime? reviewedOn;

  /// true hanya bila ahli gizi/bidan sudah meninjau pangan ini.
  bool get isReviewed => reviewedBy != null && reviewedOn != null;
}
