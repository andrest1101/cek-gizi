/// Jenis kegagalan autentikasi yang dipetakan ke copy ramah di UI.
///
/// Tidak membawa pesan mentah dari server (bisa berisi detail internal);
/// UI memilih kalimat dari [AppStrings] berdasarkan jenis ini.
enum AuthFailureKind {
  /// Format email tidak valid.
  invalidEmail,

  /// Terlalu banyak permintaan email / OTP.
  rateLimited,

  /// Kode OTP salah atau kedaluwarsa.
  invalidCode,

  /// Email sudah dipakai akun lain.
  emailTaken,

  /// Penyedia login tidak tersedia / dinonaktifkan.
  providerUnavailable,

  /// Browser / tautan tidak bisa dibuka.
  launchFailed,

  /// Jaringan bermasalah.
  network,

  /// Kegagalan lain yang tidak dikenal.
  unknown,
}

/// Kegagalan autentikasi bertipe (tanpa data sensitif).
final class AuthFailure implements Exception {
  const AuthFailure(this.kind);

  final AuthFailureKind kind;

  @override
  String toString() => 'AuthFailure($kind)';
}
