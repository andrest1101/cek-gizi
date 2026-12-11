import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/auth/presentation/providers/auth_providers.dart';
import 'package:cekgizi/features/auth/presentation/widgets/auth_feedback.dart';
import 'package:cekgizi/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:cekgizi/features/auth/presentation/widgets/google_logo.dart';

/// Bantuan pemulihan akses untuk alur tanpa kata sandi.
class AuthRecoveryScreen extends ConsumerStatefulWidget {
  const AuthRecoveryScreen({super.key});

  @override
  ConsumerState<AuthRecoveryScreen> createState() => _AuthRecoveryScreenState();
}

class _AuthRecoveryScreenState extends ConsumerState<AuthRecoveryScreen> {
  bool _googlePending = false;
  bool _showCheckHint = false;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/auth/welcome');
    }
  }

  Future<void> _google(AccountLinkNotifier notifier) async {
    final opened = await notifier.continueWithGoogleFor(signIn: true);
    if (!mounted) return;
    setState(() => _googlePending = opened);
  }

  Future<void> _guest(AccountLinkNotifier notifier) async {
    await notifier.continueAsGuest();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(AppStrings.authGuestSuccess)));
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(accountLinkProvider);
    final notifier = ref.read(accountLinkProvider.notifier);

    ref.listen(accountLinkStatusProvider, (previous, next) {
      if (next.isLinked && !(previous?.isLinked ?? false)) {
        context.go('/');
      }
    });

    return AuthScaffold(
      scrollKey: const Key('auth-recovery-list'),
      onBack: _back,
      eyebrow: 'BANTUAN MASUK',
      title: AppStrings.authHelpTitle,
      body: AppStrings.authHelpBody,
      icon: Icons.lock_reset_rounded,
      stepLabel: AppStrings.authWelcomeStep,
      children: [
        _HelpOption(
          icon: Icons.mark_email_unread_rounded,
          title: AppStrings.authHelpResendTitle,
          body: AppStrings.authHelpResendBody,
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: state.busy ? null : () => context.push('/auth/login'),
        ),
        const SizedBox(height: AppSpacing.sm),
        _HelpOption(
          leading: const GoogleLogo(size: 24),
          title: AppStrings.authHelpGoogleTitle,
          body: AppStrings.authHelpGoogleBody,
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: state.busy ? null : () => _google(notifier),
        ),
        if (_googlePending) ...[
          const SizedBox(height: AppSpacing.md),
          const AuthFeedback.info(AppStrings.authGooglePendingSignIn),
        ],
        const SizedBox(height: AppSpacing.sm),
        _HelpOption(
          icon: Icons.search_rounded,
          title: AppStrings.authHelpCheckTitle,
          body: AppStrings.authHelpCheckBody,
          trailing: Icon(
            _showCheckHint
                ? Icons.keyboard_arrow_up_rounded
                : Icons.keyboard_arrow_down_rounded,
          ),
          onTap: state.busy
              ? null
              : () => setState(() => _showCheckHint = !_showCheckHint),
        ),
        if (_showCheckHint) ...[
          const SizedBox(height: AppSpacing.sm),
          const AuthFeedback.info(AppStrings.authHelpCheckBody),
        ],
        const SizedBox(height: AppSpacing.sm),
        _HelpOption(
          icon: Icons.person_outline_rounded,
          title: AppStrings.authHelpGuestTitle,
          body: AppStrings.authHelpGuestBody,
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: state.busy ? null : () => _guest(notifier),
        ),
        if (state.failure != null) ...[
          const SizedBox(height: AppSpacing.md),
          AuthFeedback.error(authFailureText(state.failure!)),
        ],
      ],
    );
  }
}

class _HelpOption extends StatelessWidget {
  const _HelpOption({
    required this.title,
    required this.body,
    required this.trailing,
    required this.onTap,
    this.icon,
    this.leading,
  });

  final IconData? icon;
  final Widget? leading;
  final String title;
  final String body;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final leadingWidget =
        leading ??
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          child: Icon(icon, size: 22, color: colors.primary),
        );

    return Semantics(
      button: true,
      label: '$title. $body',
      child: Material(
        color: AppSurfaces.cardColor(context),
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Container(
            decoration: AppSurfaces.card(context),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(child: leadingWidget),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.body.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        body,
                        style: AppTextStyles.label.copyWith(
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w400,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                IconTheme(
                  data: IconThemeData(color: colors.textSecondary),
                  child: trailing,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
