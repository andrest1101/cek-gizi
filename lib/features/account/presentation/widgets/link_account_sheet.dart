import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/auth/domain/failures/auth_failure.dart';
import 'package:cekgizi/features/auth/presentation/providers/auth_providers.dart';

/// Buka sheet tautkan akun. [signIn] true untuk mode masuk akun lama.
Future<void> showLinkAccountSheet(BuildContext context, {bool signIn = false}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _LinkAccountSheet(signIn: signIn),
  );
}

class _LinkAccountSheet extends ConsumerStatefulWidget {
  const _LinkAccountSheet({required this.signIn});

  final bool signIn;

  @override
  ConsumerState<_LinkAccountSheet> createState() => _LinkAccountSheetState();
}

class _LinkAccountSheetState extends ConsumerState<_LinkAccountSheet> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _emailFocus = FocusNode();
  final _codeFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Set mode sekali sebelum pengguna berinteraksi (bukan saat build).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(accountLinkProvider.notifier).setSignInMode(widget.signIn);
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _emailFocus.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final state = ref.watch(accountLinkProvider);
    final notifier = ref.read(accountLinkProvider.notifier);

    ref.listen(accountLinkProvider, (previous, next) {
      if (next.success != null && previous?.success != next.success) {
        Navigator.of(context).pop();
      }
      if (next.codeSent && !(previous?.codeSent ?? false) && mounted) {
        _codeFocus.requestFocus();
      }
    });

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.md,
          AppSpacing.screenPadding,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.outline,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    state.signInMode
                        ? AppStrings.accountLinkSignInTitle
                        : AppStrings.accountLinkLinkTitle,
                    style: AppTextStyles.titleLarge.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: AppStrings.accountLinkCancel,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              state.signInMode
                  ? AppStrings.accountLinkSignInIntro
                  : AppStrings.accountLinkSheetIntro,
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              key: const Key('link-email-field'),
              controller: _emailController,
              focusNode: _emailFocus,
              enabled: !state.busy && !state.codeSent,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(
                labelText: AppStrings.accountLinkEmailLabel,
                hintText: AppStrings.accountLinkEmailHint,
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
              onSubmitted: (_) => _sendCode(notifier),
            ),
            const SizedBox(height: AppSpacing.md),
            if (!state.codeSent)
              FilledButton(
                key: const Key('link-send-code'),
                onPressed: state.busy ? null : () => _sendCode(notifier),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: state.busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(AppStrings.accountLinkSendCode),
              )
            else ...[
              Text(
                AppStrings.accountLinkCodeSent(state.pendingEmail!),
                style: AppTextStyles.label.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: const Key('link-code-field'),
                controller: _codeController,
                focusNode: _codeFocus,
                enabled: !state.busy,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: const InputDecoration(
                  labelText: AppStrings.accountLinkCodeLabel,
                  hintText: AppStrings.accountLinkCodeHint,
                  prefixIcon: Icon(Icons.password_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                key: const Key('link-verify-code'),
                onPressed: state.busy
                    ? null
                    : () => notifier.verifyCode(_codeController.text),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: state.busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(AppStrings.accountLinkVerify),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: state.busy ? null : () => notifier.resendCode(),
                  style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                  child: const Text(AppStrings.accountLinkResend),
                ),
              ),
            ],
            if (state.failure != null) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 18,
                    color: colors.statusAlert,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      _failureText(state.failure!),
                      style: AppTextStyles.label.copyWith(
                        color: colors.statusAlert,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton.icon(
              key: const Key('link-google-button'),
              onPressed: state.busy
                  ? null
                  : () async {
                      final opened = await notifier.continueWithGoogle();
                      if (!context.mounted) return;
                      if (opened) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(AppStrings.accountLinkGooglePending),
                          ),
                        );
                      }
                    },
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Icons.g_mobiledata_rounded, size: 24),
              label: const Text(AppStrings.accountLinkGoogleAction),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: state.busy
                  ? null
                  : () => notifier.setSignInMode(!state.signInMode),
              style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
              child: Text(
                state.signInMode
                    ? AppStrings.accountLinkLinkSwitch
                    : AppStrings.accountLinkSignInSwitch,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendCode(AccountLinkNotifier notifier) async {
    FocusScope.of(context).unfocus();
    await notifier.sendCode(_emailController.text);
  }

  String _failureText(AuthFailureKind kind) => switch (kind) {
    AuthFailureKind.invalidEmail => AppStrings.authErrorInvalidEmail,
    AuthFailureKind.rateLimited => AppStrings.authErrorRateLimited,
    AuthFailureKind.invalidCode => AppStrings.authErrorInvalidCode,
    AuthFailureKind.emailTaken => AppStrings.authErrorEmailTaken,
    AuthFailureKind.providerUnavailable =>
      AppStrings.authErrorProviderUnavailable,
    AuthFailureKind.launchFailed => AppStrings.authErrorGoogleLaunch,
    AuthFailureKind.network => AppStrings.authErrorNetwork,
    AuthFailureKind.unknown => AppStrings.authErrorUnknown,
  };
}
