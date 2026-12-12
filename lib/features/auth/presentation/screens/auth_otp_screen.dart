import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/auth/domain/failures/auth_failure.dart';
import 'package:cekgizi/features/auth/presentation/providers/auth_providers.dart';
import 'package:cekgizi/features/auth/presentation/widgets/auth_feedback.dart';
import 'package:cekgizi/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:cekgizi/features/auth/presentation/widgets/otp_code_field.dart';

/// Verifikasi OTP enam digit untuk Masuk atau Daftar.
class AuthOtpScreen extends ConsumerStatefulWidget {
  const AuthOtpScreen({super.key});

  @override
  ConsumerState<AuthOtpScreen> createState() => _AuthOtpScreenState();
}

class _AuthOtpScreenState extends ConsumerState<AuthOtpScreen> {
  String _code = '';
  int _seconds = 30;
  int _fieldEpoch = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = ref.read(accountLinkProvider);
      if (state.pendingEmail != null) _startCooldown();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _seconds = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _seconds = (_seconds - 1).clamp(0, 30);
        if (_seconds == 0) timer.cancel();
      });
    });
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/auth/welcome');
    }
  }

  Future<void> _resend(AccountLinkNotifier notifier) async {
    final sent = await notifier.resendCode();
    if (!mounted || !sent) return;
    setState(() {
      _code = '';
      _fieldEpoch++;
    });
    _startCooldown();
  }

  void _changeEmail(AccountLinkNotifier notifier, bool signIn) {
    notifier.setSignInMode(signIn);
    _back();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final state = ref.watch(accountLinkProvider);
    final notifier = ref.read(accountLinkProvider.notifier);
    final signIn = state.signInMode;

    ref.listen(accountLinkProvider, (previous, next) {
      if (next.success != null && previous?.success != next.success) {
        final message = switch (next.success!) {
          AccountLinkSuccess.linked => AppStrings.accountLinkLinkSuccess,
          AccountLinkSuccess.signedIn => AppStrings.accountLinkSignInSuccess,
          AccountLinkSuccess.signedOut => AppStrings.accountLinkSignOutSuccess,
          AccountLinkSuccess.guest => AppStrings.authGuestSuccess,
        };
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
        context.go('/');
      }
    });

    ref.listen(accountLinkStatusProvider, (previous, next) {
      if (next.isLinked && !(previous?.isLinked ?? false)) {
        context.go('/');
      }
    });

    if (state.pendingEmail == null) {
      return AuthScaffold(
        eyebrow: 'VERIFIKASI EMAIL',
        title: signIn
            ? AppStrings.authOtpSignInTitle
            : AppStrings.authOtpLinkTitle,
        body: AppStrings.authErrorInvalidCode,
        icon: Icons.mark_email_read_rounded,
        onBack: _back,
        children: [
          AuthFeedback.error(AppStrings.authErrorInvalidCode),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: () =>
                context.go(signIn ? '/auth/login' : '/auth/register'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: Text(AppStrings.authOtpChangeEmail),
          ),
        ],
      );
    }

    return AuthScaffold(
      scrollKey: const Key('auth-otp-list'),
      onBack: _back,
      eyebrow: 'VERIFIKASI EMAIL',
      title: signIn
          ? AppStrings.authOtpSignInTitle
          : AppStrings.authOtpLinkTitle,
      body: signIn ? AppStrings.authOtpSignInBody : AppStrings.authOtpLinkBody,
      icon: Icons.mark_email_read_rounded,
      stepLabel: AppStrings.authWelcomeStep,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.failure != null) ...[
            AuthFeedback.error(authFailureText(state.failure!)),
            const SizedBox(height: AppSpacing.md),
          ],
          FilledButton(
            key: const Key('otp-verify-button'),
            onPressed: state.busy || _code.length < 6
                ? null
                : () => notifier.verifyCode(_code),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: state.busy
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.onPrimary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Text(AppStrings.authOtpVerifyAction),
                    ],
                  )
                : const Text(AppStrings.authOtpVerifyAction),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: state.busy ? null : () => _changeEmail(notifier, signIn),
            style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
            child: const Text(AppStrings.authOtpChangeEmail),
          ),
        ],
      ),
      children: [
        Container(
          decoration: AppSurfaces.card(context),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
                child: Icon(
                  Icons.mail_outline_rounded,
                  size: 22,
                  color: colors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.pendingEmail!,
                      style: AppTextStyles.body.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppStrings.authHelpCheckBody,
                      style: AppTextStyles.label.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w400,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          AppStrings.authOtpLabel,
          style: AppTextStyles.label.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        OtpCodeField(
          key: ValueKey('otp-field-$_fieldEpoch'),
          enabled: !state.busy,
          hasError: state.failure == AuthFailureKind.invalidCode,
          onChanged: (value) {
            if (_code != value) setState(() => _code = value);
          },
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          alignment: WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(AppStrings.authOtpNoCode),
            TextButton(
              onPressed: state.busy || _seconds > 0
                  ? null
                  : () => _resend(notifier),
              style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
              child: Text(
                _seconds > 0
                    ? AppStrings.authOtpResendIn(_seconds)
                    : AppStrings.authOtpResendAction,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
