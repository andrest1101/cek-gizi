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
    await _guard(() => _client.auth.updateUser(UserAttributes(email: email)));
  }

  @override
  Future<void> confirmEmailChangeOtp({
    required String email,
    required String token,
  }) async {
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
      return await _client.auth.linkIdentity(
        OAuthProvider.google,
        redirectTo: AppConfig.authRedirectUrl,
      );
    } on AuthException catch (error) {
      throw _mapAuthException(error);
    } catch (error) {
      throw _mapUnknown(error);
    }
  }

  @override
  Future<bool> signInWithGoogle() async {
    try {
      return await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: AppConfig.authRedirectUrl,
      );
    } on AuthException catch (error) {
      throw _mapAuthException(error);
    } catch (error) {
      throw _mapUnknown(error);
    }
  }

  @override
  Future<void> sendEmailSignInOtp(String email) async {
    await _guard(() => _client.auth.signInWithOtp(email: email));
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
    await _guard(() => _client.auth.signOut());
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on AuthException catch (error) {
      throw _mapAuthException(error);
    } catch (error) {
      throw _mapUnknown(error);
    }
  }

  AuthFailure _mapAuthException(AuthException error) {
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
    if (code.contains('otp') ||
        code.contains('token') ||
        message.contains('expired')) {
      return const AuthFailure(AuthFailureKind.invalidCode);
    }
    if (code.contains('email_exists') ||
        code.contains('identity_already_exists') ||
        code.contains('user_already_exists')) {
      return const AuthFailure(AuthFailureKind.emailTaken);
    }
    if (code.contains('provider_disabled') ||
        code.contains('email_provider_disabled') ||
        code.contains('signup_disabled')) {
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
