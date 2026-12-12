import 'package:flutter/material.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/features/auth/domain/failures/auth_failure.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';

/// Petakan kegagalan auth ke copy ramah yang terpusat di [AppStrings].
String authFailureText(AuthFailureKind kind) => switch (kind) {
  AuthFailureKind.invalidEmail => AppStrings.authErrorInvalidEmail,
  AuthFailureKind.rateLimited => AppStrings.authErrorRateLimited,
  AuthFailureKind.invalidCode => AppStrings.authErrorInvalidCode,
  AuthFailureKind.emailNotFound => AppStrings.authErrorEmailNotFound,
  AuthFailureKind.emailNotConfirmed => AppStrings.authErrorEmailNotConfirmed,
  AuthFailureKind.emailTaken => AppStrings.authErrorEmailTaken,
  AuthFailureKind.providerUnavailable =>
    AppStrings.authErrorProviderUnavailable,
  AuthFailureKind.redirectMisconfigured =>
    AppStrings.authErrorRedirectMisconfigured,
  AuthFailureKind.launchFailed => AppStrings.authErrorGoogleLaunch,
  AuthFailureKind.sessionExpired => AppStrings.authErrorSessionExpired,
  AuthFailureKind.network => AppStrings.authErrorNetwork,
  AuthFailureKind.unknown => AppStrings.authErrorUnknown,
};

/// Banner umpan balik auth: selalu ikon + teks (tidak pernah warna saja)
/// dan diumumkan sebagai live region untuk pembaca layar.
class AuthFeedback extends StatelessWidget {
  const AuthFeedback.error(this.message, {super.key})
    : _isError = true,
      icon = null;

  const AuthFeedback.info(this.message, {super.key, this.icon})
    : _isError = false;

  final String message;
  final IconData? icon;
  final bool _isError;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final background = _isError
        ? colors.statusAlert.withValues(alpha: 0.08)
        : colors.accentContainer;
    final foreground = _isError ? colors.statusAlert : colors.onAccentContainer;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm + 2),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon ??
                  (_isError
                      ? Icons.error_outline_rounded
                      : Icons.info_outline_rounded),
              size: 18,
              color: foreground,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.label.copyWith(
                  color: foreground,
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
