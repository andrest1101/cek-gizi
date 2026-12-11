import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cekgizi/core/supabase/supabase_client_provider.dart';
import 'package:cekgizi/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:cekgizi/features/auth/domain/failures/auth_failure.dart';
import 'package:cekgizi/features/auth/domain/repositories/auth_repository.dart';
import 'package:cekgizi/features/chat/presentation/providers/chat_providers.dart';
import 'package:cekgizi/features/children/presentation/providers/children_providers.dart';
import 'package:cekgizi/features/meals/presentation/providers/meals_providers.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(ref.watch(supabaseClientProvider)),
);

/// Aliran perubahan status auth (tanpa payload data sesi).
final authChangesProvider = StreamProvider<void>(
  (ref) => ref.watch(authRepositoryProvider).authChanges,
);

/// Ringkasan status akun yang ditampilkan di tab Akun.
final class AccountLinkStatus {
  const AccountLinkStatus({
    required this.anonymous,
    this.email,
    this.hasGoogle = false,
  });

  final bool anonymous;
  final String? email;
  final bool hasGoogle;

  bool get isLinked => !anonymous;
}

/// Status akun aktif; dibangun ulang setiap kali auth berubah.
final accountLinkStatusProvider = Provider<AccountLinkStatus>((ref) {
  ref.watch(authChangesProvider);
  final repository = ref.watch(authRepositoryProvider);
  return AccountLinkStatus(
    anonymous: repository.isAnonymous,
    email: repository.currentEmail,
    hasGoogle: repository.hasGoogleIdentity,
  );
});

/// Hasil sukses terakhir (dipakai UI untuk snackbar sekali jalan).
enum AccountLinkSuccess { linked, signedIn, signedOut }

/// State alur tautkan / masuk akun.
final class AccountLinkState {
  const AccountLinkState({
    this.busy = false,
    this.signInMode = false,
    this.pendingEmail,
    this.failure,
    this.success,
  });

  final bool busy;
  final bool signInMode;

  /// Email yang sudah dikirimi kode (langkah OTP).
  final String? pendingEmail;
  final AuthFailureKind? failure;
  final AccountLinkSuccess? success;

  bool get codeSent => pendingEmail != null;

  AccountLinkState copyWith({
    bool? busy,
    bool? signInMode,
    String? pendingEmail,
    AuthFailureKind? failure,
    AccountLinkSuccess? success,
    bool clearFailure = false,
    bool clearSuccess = false,
    bool clearPendingEmail = false,
  }) {
    return AccountLinkState(
      busy: busy ?? this.busy,
      signInMode: signInMode ?? this.signInMode,
      pendingEmail: clearPendingEmail
          ? null
          : pendingEmail ?? this.pendingEmail,
      failure: clearFailure ? null : failure ?? this.failure,
      success: clearSuccess ? null : success ?? this.success,
    );
  }
}

final accountLinkProvider =
    NotifierProvider<AccountLinkNotifier, AccountLinkState>(
      AccountLinkNotifier.new,
    );

class AccountLinkNotifier extends Notifier<AccountLinkState> {
  @override
  AccountLinkState build() => const AccountLinkState();

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  void setSignInMode(bool value) {
    state = AccountLinkState(signInMode: value);
  }

  void clearFeedback() {
    state = state.copyWith(clearFailure: true, clearSuccess: true);
  }

  /// Kirim kode OTP: tautkan email (mode tautkan) atau masuk (mode masuk).
  /// Mengembalikan true bila permintaan diterima server.
  Future<bool> sendCode(String rawEmail) async {
    final email = rawEmail.trim();
    if (!_looksLikeEmail(email)) {
      state = state.copyWith(failure: AuthFailureKind.invalidEmail);
      return false;
    }
    state = state.copyWith(
      busy: true,
      clearFailure: true,
      clearSuccess: true,
      clearPendingEmail: true,
    );
    try {
      if (state.signInMode) {
        await _repository.sendEmailSignInOtp(email);
      } else {
        await _repository.linkEmail(email);
      }
      state = state.copyWith(busy: false, pendingEmail: email);
      return true;
    } on AuthFailure catch (failure) {
      state = state.copyWith(busy: false, failure: failure.kind);
      return false;
    } catch (_) {
      state = state.copyWith(busy: false, failure: AuthFailureKind.unknown);
      return false;
    }
  }

  Future<bool> resendCode() {
    final email = state.pendingEmail;
    if (email == null) return Future.value(false);
    return sendCode(email);
  }

  /// Verifikasi kode OTP dari email.
  Future<bool> verifyCode(String rawToken) async {
    final email = state.pendingEmail;
    final token = rawToken.trim();
    if (email == null || token.length < 6) {
      state = state.copyWith(failure: AuthFailureKind.invalidCode);
      return false;
    }
    state = state.copyWith(busy: true, clearFailure: true);
    try {
      if (state.signInMode) {
        await _repository.verifyEmailSignInOtp(email: email, token: token);
        _resetUserScopedData();
        state = const AccountLinkState(success: AccountLinkSuccess.signedIn);
      } else {
        await _repository.confirmEmailChangeOtp(email: email, token: token);
        state = const AccountLinkState(success: AccountLinkSuccess.linked);
      }
      return true;
    } on AuthFailure catch (failure) {
      state = state.copyWith(busy: false, failure: failure.kind);
      return false;
    } catch (_) {
      state = state.copyWith(busy: false, failure: AuthFailureKind.unknown);
      return false;
    }
  }

  /// Buka alur Google: tautkan (anonim) atau masuk (mode masuk).
  Future<bool> continueWithGoogle() async {
    state = state.copyWith(busy: true, clearFailure: true);
    try {
      final opened = state.signInMode
          ? await _repository.signInWithGoogle()
          : await _repository.linkGoogle();
      state = state.copyWith(busy: false);
      return opened;
    } on AuthFailure catch (failure) {
      state = state.copyWith(busy: false, failure: failure.kind);
      return false;
    } catch (_) {
      state = state.copyWith(
        busy: false,
        failure: AuthFailureKind.launchFailed,
      );
      return false;
    }
  }

  /// Keluar dari akun tertaut lalu lanjut sebagai anonim agar app tetap bisa
  /// dipakai. Data server tetap aman di akun lama.
  Future<void> signOut() async {
    state = state.copyWith(busy: true, clearFailure: true);
    try {
      await _repository.signOut();
    } on AuthFailure catch (failure) {
      state = state.copyWith(busy: false, failure: failure.kind);
      return;
    } catch (_) {
      state = state.copyWith(busy: false, failure: AuthFailureKind.unknown);
      return;
    }
    try {
      await _repository.signInAnonymously();
    } catch (_) {
      // Offline: app tetap terbuka tanpa sesi; layar lain punya coba lagi.
    }
    _resetUserScopedData();
    state = const AccountLinkState(success: AccountLinkSuccess.signedOut);
  }

  bool _looksLikeEmail(String value) {
    final at = value.indexOf('@');
    final dot = value.lastIndexOf('.');
    return at > 0 && dot > at + 1 && dot < value.length - 1;
  }

  /// Data milik pengguna sebelumnya harus dimuat ulang setelah ganti akun.
  void _resetUserScopedData() {
    ref.invalidate(childrenListProvider);
    ref.invalidate(selectedChildIdProvider);
    ref.invalidate(foodLogsProvider);
    ref.invalidate(historyLogsProvider);
    ref.invalidate(historySummaryProvider);
    ref.invalidate(piringTodayProvider);
    ref.invalidate(chatMessagesProvider);
    ref.invalidate(remainingChatQuotaProvider);
  }
}
