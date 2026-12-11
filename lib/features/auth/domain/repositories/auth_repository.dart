/// Kontrak autentikasi (PRD §4/§6.1): anonim dulu, penautan akun menyusul
/// (Batch 9). Implementasi ada di data layer (AuthRepositoryImpl).
///
/// Semua kegagalan yang bisa dipulihkan dilempar sebagai
/// `AuthFailure` (domain), bukan exception mentah SDK.
abstract interface class AuthRepository {
  /// Masuk anonim bila belum ada sesi. Sesi dipersisten oleh SDK.
  /// Tidak melempar galat jaringan mentah - kegagalan ditangani pemanggil.
  Future<void> signInAnonymously();

  /// Id pengguna aktif, atau null bila belum masuk.
  String? get currentUserId;

  /// true bila ada sesi (anonim atau tertaut).
  bool get isSignedIn;

  /// true bila pengguna aktif masih anonim (belum punya email/Google).
  bool get isAnonymous;

  /// Email tertaut pada akun aktif, atau null.
  String? get currentEmail;

  /// true bila identitas Google sudah tertaut ke akun aktif.
  bool get hasGoogleIdentity;

  /// Perubahan status auth (tautan selesai, masuk, keluar) untuk memuat
  /// ulang UI. Sengaja tanpa payload agar tidak ada data sesi bocor.
  Stream<void> get authChanges;

  /// Kirim email konfirmasi untuk menautkan [email] ke akun anonim.
  Future<void> linkEmail(String email);

  /// Konfirmasi penautan email dengan kode OTP dari email.
  Future<void> confirmEmailChangeOtp({
    required String email,
    required String token,
  });

  /// Mulai tautan Google (membuka browser). true bila browser terbuka.
  Future<bool> linkGoogle();

  /// Mulai masuk dengan Google (membuka browser). true bila browser terbuka.
  Future<bool> signInWithGoogle();

  /// Kirim kode masuk (OTP) untuk pengguna lama di perangkat baru.
  Future<void> sendEmailSignInOtp(String email);

  /// Verifikasi kode masuk OTP.
  Future<void> verifyEmailSignInOtp({
    required String email,
    required String token,
  });

  /// Keluar dari akun aktif.
  Future<void> signOut();
}
