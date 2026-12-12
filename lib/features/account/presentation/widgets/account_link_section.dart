import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

import 'package:cekgizi/features/auth/presentation/providers/auth_providers.dart';
import 'package:cekgizi/features/auth/presentation/widgets/google_logo.dart';

/// Kartu "Keamanan akun": status akun anonim/tertaut + aksi tautkan email,
/// Google, masuk, dan keluar. Data tetap di `auth.uid` yang sama saat
/// menautkan, jadi anak dan catatan tidak berpindah.
class AccountLinkSection extends ConsumerWidget {
  const AccountLinkSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppTheme.colorsOf(context);
    final status = ref.watch(accountLinkStatusProvider);
    final linkState = ref.watch(accountLinkProvider);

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
        ref.read(accountLinkProvider.notifier).clearFeedback();
      }
    });

    return Container(
      key: const Key('account-link-section'),
      decoration: AppSurfaces.card(context),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                  status.anonymous
                      ? Icons.phonelink_lock_rounded
                      : Icons.verified_user_rounded,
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
                      status.anonymous
                          ? AppStrings.accountLinkAnonymousTitle
                          : AppStrings.accountLinkLinkedTitle,
                      style: AppTextStyles.body.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      status.anonymous
                          ? AppStrings.accountLinkAnonymousBody
                          : AppStrings.accountLinkLinkedBody,
                      style: AppTextStyles.label.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w400,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!status.anonymous) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (status.email != null)
                  _IdentityPill(
                    icon: const Icon(Icons.mail_outline_rounded),
                    label: AppStrings.accountLinkSignedInAs(status.email!),
                  ),
                if (status.hasGoogle)
                  const _IdentityPill(
                    icon: GoogleLogo(size: 16),
                    label: AppStrings.accountLinkGoogleLabel,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton.icon(
              onPressed: linkState.busy
                  ? null
                  : () => _confirmSignOut(context, ref),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              ),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text(AppStrings.accountLinkSignOut),
            ),
          ] else ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                FilledButton.tonalIcon(
                  onPressed: linkState.busy
                      ? null
                      : () => context.push('/auth/register'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                  icon: const Icon(Icons.shield_rounded, size: 18),
                  label: const Text(AppStrings.authAccountSecureAction),
                ),
                OutlinedButton.icon(
                  onPressed: linkState.busy
                      ? null
                      : () => _linkGoogle(context, ref),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  icon: const GoogleLogo(size: 18),
                  label: const Text(AppStrings.authRegisterGoogleAction),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: linkState.busy
                    ? null
                    : () => context.push('/auth/login'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                ),
                child: const Text(AppStrings.authAccountSignInOther),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _linkGoogle(BuildContext context, WidgetRef ref) async {
    final opened = await ref
        .read(accountLinkProvider.notifier)
        .continueWithGoogleFor(signIn: false);
    if (!context.mounted) return;
    if (opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.accountLinkGooglePending)),
      );
    }
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.accountLinkSignOutTitle),
        content: const Text(AppStrings.accountLinkSignOutBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.accountDeleteCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.accountLinkSignOut),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(accountLinkProvider.notifier).signOut();
    }
  }
}

class _IdentityPill extends StatelessWidget {
  const _IdentityPill({required this.icon, required this.label});

  final Widget icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconTheme(
            data: IconThemeData(size: 16, color: colors.textSecondary),
            child: icon,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.label.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
