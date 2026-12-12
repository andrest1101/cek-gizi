import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cekgizi/core/config/app_config.dart';
import 'package:cekgizi/features/auth/domain/failures/auth_failure.dart';
import 'package:cekgizi/features/auth/domain/repositories/auth_repository.dart';

/// Implementasi [AuthRepository] di atas `supabase_flutter`.
/// Session dikelola SDK (secure storage); tidak ada data anak yang dikirim.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<void> signInAnonymously() async {
    if (_client.auth.currentSession != null) return;
    await _guard(() => _client.auth.signInAnonymously());
  }

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  bool get isSignedIn => _client.auth.currentSession != null;

  @override
  bool get isAnonymous => _client.auth.currentUser?.isAnonymous ?? true;

  @override
  String? get currentEmail => _client.auth.currentUser?.email;

  @override
  bool get hasGoogleIdentity {
    final identities = _client.auth.currentUser?.identities;
    if (identities == null) return false;
    return identities.any((identity) => identity.provider == 'google');
  }

  @override
  Stream<void> get authChanges => _client.auth.onAuthStateChange.map((_) {});

  @override
  Future<void> linkEmail(String email) async {
    await _ensureUsableSession();
    await _guard(
      () => _client.auth.updateUser(
        UserAttributes(email: email),
        emailRedirectTo: AppConfig.authRedirectUrl,
      ),
    );
  }

  @override
  Future<void> confirmEmailChangeOtp({
    required String email,
    required String token,
  }) async {
    await _ensureUsableSession();
    await _guard(
      () => _client.auth.verifyOTP(
        type: OtpType.emailChange,
        email: email,
        token: token,
      ),
    );
  }

  @override
  Future<bool> linkGoogle() async {
    try {
      await _ensureUsableSession();
      return await _client.auth.linkIdentity(
        OAuthProvider.google,
        redirectTo: AppConfig.authRedirectUrl,
      );
    } on AuthFailure {
      rethrow;
    } on AuthException catch (error) {
      throw mapAuthExceptionToFailure(error);
    } catch (error) {
      throw _mapUnknown(error);
    }
  }

  @override
  Future<bool> signInWithGoogle() async {
    try {
      // Sama seperti OTP masuk: jangan bawa sesi tamu/akun lama ke OAuth.
      await _signOutForFreshLogin();
      return await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: AppConfig.authRedirectUrl,
      );
    } on AuthException catch (error) {
      throw mapAuthExceptionToFailure(error);
    } catch (error) {
      throw _mapUnknown(error);
    }
  }

  @override
  Future<void> sendEmailSignInOtp(String email) async {
    // Jangan kirim OTP masuk selagi sesi tamu/anonym masih aktif. Endpoint
    // /otp akan menolak atau mengarah ke UID yang salah. Keluar dulu secara
    // lokal (data server milik tamu TIDAK dihapus), lalu minta kode untuk
    // akun yang sudah ada saja.
    await _signOutForFreshLogin();
    await _guard(
      () => _client.auth.signInWithOtp(
        email: email,
        emailRedirectTo: AppConfig.authRedirectUrl,
        shouldCreateUser: false,
      ),
    );
  }

  @override
  Future<void> verifyEmailSignInOtp({
    required String email,
    required String token,
  }) async {
    await _guard(
      () => _client.auth.verifyOTP(
        type: OtpType.email,
        email: email,
        token: token,
      ),
    );
  }

  @override
  Future<void> signOut() async {
    await _guard(() => _client.auth.signOut(scope: SignOutScope.local));
  }

  Future<void> _signOutForFreshLogin() async {
    if (_client.auth.currentSession == null) return;
    try {
      await _client.auth.signOut(scope: SignOutScope.local);
    } on AuthException catch (error) {
      throw mapAuthExceptionToFailure(error);
    } catch (error) {
      throw _mapUnknown(error);
    }
  }

  /// Pastikan sesi yang akan dipakai operasi tautan benar-benar bisa dipakai:
  /// buat sesi anonim bila belum ada, segarkan token yang hampir habis.
  /// Refresh yang gagal dibiarkan menjadi kegagalan bertipe — UID pengguna
  /// tidak pernah diganti diam-diam (data lama tidak boleh hilang).
  Future<void> _ensureUsableSession() async {
    final session = _client.auth.currentSession;
    if (session == null) {
      await signInAnonymously();
      return;
    }
    final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final expiresAt = session.expiresAt;
    final expiringSoon =
        session.isExpired ||
        (expiresAt != null && expiresAt <= nowSeconds + 60);
    if (expiringSoon) {
      await _guard(() async {
        await _client.auth.refreshSession();
      });
    }
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on AuthException catch (error) {
      throw mapAuthExceptionToFailure(error);
    } catch (error) {
      throw _mapUnknown(error);
    }
  }

  AuthFailure _mapUnknown(Object error) {
    final text = error.toString().toLowerCase();
    if (text.contains('socket') ||
        text.contains('host lookup') ||
        text.contains('network') ||
        text.contains('timeout') ||
        text.contains('clientexception')) {
      return const AuthFailure(AuthFailureKind.network);
    }
    return const AuthFailure(AuthFailureKind.unknown);
  }
}

/// Pemetaan murni agar bisa diuji tanpa jaringan (Batch 10A lanjutan).
/// Hanya kode/status/tipe yang dicatat di debug, tanpa email/token/OTP.
AuthFailure mapAuthExceptionToFailure(AuthException error) {
  if (kDebugMode) {
    debugPrint(
      'auth: ${error.runtimeType} code=${error.code} '
      'status=${error.statusCode}',
    );
  }

  if (error is AuthSessionMissingException) {
    return const AuthFailure(AuthFailureKind.sessionExpired);
  }
  if (error is AuthRetryableFetchException) {
    return const AuthFailure(AuthFailureKind.network);
  }

  final code = (error.code ?? '').toLowerCase();
  final message = error.message.toLowerCase();

  if (error.statusCode == '429' ||
      code.contains('rate_limit') ||
      code.contains('over_email_send')) {
    return const AuthFailure(AuthFailureKind.rateLimited);
  }
  if (code.contains('session_not_found') ||
      code.contains('session_expired') ||
      code.contains('invalid_jwt') ||
      message.contains('session missing') ||
      message.contains('invalid jwt')) {
    return const AuthFailure(AuthFailureKind.sessionExpired);
  }
  if (code.contains('otp_disabled') || code.contains('otp_not_enabled')) {
    return const AuthFailure(AuthFailureKind.providerUnavailable);
  }
  if (code.contains('otp') ||
      code.contains('token') ||
      message.contains('expired') ||
      message.contains('challenge')) {
    return const AuthFailure(AuthFailureKind.invalidCode);
  }
  if (code.contains('not_found') ||
      code.contains('invalid_credentials') ||
      message.contains('user not found') ||
      message.contains('no user') ||
      message.contains('invalid login credentials')) {
    return const AuthFailure(AuthFailureKind.emailNotFound);
  }
  if (code.contains('email_not_confirmed') ||
      message.contains('email not confirmed')) {
    return const AuthFailure(AuthFailureKind.emailNotConfirmed);
  }
  if (code.contains('email_exists') ||
      code.contains('identity_already_exists') ||
      code.contains('user_already_exists')) {
    return const AuthFailure(AuthFailureKind.emailTaken);
  }
  if (code.contains('redirect_uri') ||
      code.contains('invalid_client') ||
      message.contains('redirect uri') ||
      message.contains('invalid client')) {
    return const AuthFailure(AuthFailureKind.redirectMisconfigured);
  }
  if (code.contains('provider_disabled') ||
      code.contains('email_provider_disabled') ||
      code.contains('signup_disabled') ||
      code.contains('email_address_not_authorized') ||
      code.contains('disabled')) {
    return const AuthFailure(AuthFailureKind.providerUnavailable);
  }
  if (code.contains('email') &&
      (code.contains('invalid') || code.contains('validation'))) {
    return const AuthFailure(AuthFailureKind.invalidEmail);
  }
  if (error.statusCode == null) {
    return const AuthFailure(AuthFailureKind.network);
  }
  return const AuthFailure(AuthFailureKind.unknown);
}
