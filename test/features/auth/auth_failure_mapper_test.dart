import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cekgizi/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:cekgizi/features/auth/domain/failures/auth_failure.dart';

void main() {
  group('mapAuthExceptionToFailure', () {
    test('rate limit dan kuota email tidak disebut network', () {
      final failure = mapAuthExceptionToFailure(
        const AuthException(
          'too many requests',
          statusCode: '429',
          code: 'over_email_send_rate_limit',
        ),
      );
      expect(failure.kind, AuthFailureKind.rateLimited);
    });

    test('user belum ada saat shouldCreateUser=false jelas pesannya', () {
      for (final error in [
        const AuthException(
          'no user',
          statusCode: '400',
          code: 'user_not_found',
        ),
        const AuthException(
          'invalid login credentials',
          statusCode: '400',
          code: 'invalid_credentials',
        ),
      ]) {
        expect(
          mapAuthExceptionToFailure(error).kind,
          AuthFailureKind.emailNotFound,
        );
      }
    });

    test('provider/email/OTP disabled dibedakan dari jaringan', () {
      for (final code in [
        'signup_disabled',
        'email_provider_disabled',
        'email_address_not_authorized',
        'otp_disabled',
      ]) {
        expect(
          mapAuthExceptionToFailure(
            AuthException('disabled', statusCode: '400', code: code),
          ).kind,
          AuthFailureKind.providerUnavailable,
          reason: code,
        );
      }
    });

    test('redirect/OAuth salah konfigurasi tidak disebut network', () {
      final failure = mapAuthExceptionToFailure(
        const AuthException(
          'redirect mismatch',
          statusCode: '400',
          code: 'redirect_uri_mismatch',
        ),
      );
      expect(failure.kind, AuthFailureKind.redirectMisconfigured);
    });

    test('email belum diverifikasi dan email dipakai akun lain', () {
      expect(
        mapAuthExceptionToFailure(
          const AuthException(
            'unconfirmed',
            statusCode: '400',
            code: 'email_not_confirmed',
          ),
        ).kind,
        AuthFailureKind.emailNotConfirmed,
      );
      expect(
        mapAuthExceptionToFailure(
          const AuthException('taken', statusCode: '422', code: 'email_exists'),
        ).kind,
        AuthFailureKind.emailTaken,
      );
    });

    test('OTP salah/kedaluwarsa tetap invalidCode', () {
      expect(
        mapAuthExceptionToFailure(
          const AuthException(
            'otp expired',
            statusCode: '400',
            code: 'otp_expired',
          ),
        ).kind,
        AuthFailureKind.invalidCode,
      );
    });

    test('sesi hilang dan retryable fetch punya jenis masing-masing', () {
      expect(
        mapAuthExceptionToFailure(AuthSessionMissingException()).kind,
        AuthFailureKind.sessionExpired,
      );
      expect(
        mapAuthExceptionToFailure(AuthRetryableFetchException()).kind,
        AuthFailureKind.network,
      );
    });

    test('galat asing dengan status tetap unknown', () {
      expect(
        mapAuthExceptionToFailure(
          const AuthException('body parse', statusCode: '500', code: 'weird'),
        ).kind,
        AuthFailureKind.unknown,
      );
    });
  });
}
