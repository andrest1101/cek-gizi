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

/// Gerbang akun sebelum Beranda: pengenalan singkat, pilihan email/Google,
/// dan jalan keluar sebagai tamu. Tidak ada kata sandi di alur ini.
class AuthGateScreen extends ConsumerStatefulWidget {
  const AuthGateScreen({super.key});

  @override
  ConsumerState<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends ConsumerState<AuthGateScreen> {
  bool _googlePending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(accountLinkProvider.notifier).clearFeedback();
    });
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(accountLinkStatusProvider);
    final state = ref.watch(accountLinkProvider);
    final notifier = ref.read(accountLinkProvider.notifier);

    ref.listen(accountLinkStatusProvider, (previous, next) {
      if (next.isLinked && !(previous?.isLinked ?? false)) {
        context.go('/');
      }
    });

    if (status.isLinked) {
      return _LinkedCard(onHome: () => context.go('/'));
    }

    return AuthScaffold(
      scrollKey: const Key('auth-gate-list'),
      eyebrow: AppStrings.authWelcomeEyebrow,
      title: AppStrings.authWelcomeTitle,
      body: AppStrings.authWelcomeBody,
      icon: Icons.shield_rounded,
      stepLabel: AppStrings.authWelcomeStep,
      showIllustration: true,
      footer: _GuestFooter(
        busy: state.busy,
        onGuest: () async {
          await notifier.continueAsGuest();
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(AppStrings.authGuestSuccess)),
          );
          context.go('/');
        },
      ),
      children: [
        FilledButton.icon(
          key: const Key('auth-gate-email'),
          onPressed: state.busy ? null : () => context.push('/auth/login'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          icon: const Icon(Icons.mail_outline_rounded, size: 20),
          label: const Text(AppStrings.authWelcomeEmailAction),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          key: const Key('auth-gate-google'),
          onPressed: state.busy ? null : () => _google(notifier),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
          icon: const GoogleLogo(size: 22),
          label: const Text(AppStrings.authWelcomeGoogleAction),
        ),
        if (_googlePending) ...[
          const SizedBox(height: AppSpacing.md),
          const AuthFeedback.info(AppStrings.authGooglePendingSignIn),
        ],
        if (state.failure != null) ...[
          const SizedBox(height: AppSpacing.md),
          AuthFeedback.error(authFailureText(state.failure!)),
        ],
        const SizedBox(height: AppSpacing.md),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(AppStrings.authWelcomeRegisterQuestion),
            TextButton(
              onPressed: state.busy
                  ? null
                  : () => context.push('/auth/register'),
              style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
              child: const Text(AppStrings.authWelcomeRegisterAction),
            ),
          ],
        ),
        Align(
          alignment: Alignment.center,
          child: TextButton(
            onPressed: state.busy ? null : () => context.push('/auth/recovery'),
            style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
            child: const Text(AppStrings.authHelpAction),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const _TrustCard(),
      ],
    );
  }

  Future<void> _google(AccountLinkNotifier notifier) async {
    final opened = await notifier.continueWithGoogleFor(signIn: true);
    if (!mounted) return;
    setState(() => _googlePending = opened);
  }
}

class _TrustCard extends StatelessWidget {
  const _TrustCard();

  static const _icons = <IconData>[
    Icons.cloud_done_rounded,
    Icons.mark_email_read_rounded,
    Icons.lock_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Container(
      decoration: AppSurfaces.card(context),
      child: Column(
        children: [
          for (var i = 0; i < AppStrings.authTrustItems.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md + 2,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                    ),
                    child: Icon(_icons[i], size: 20, color: colors.primary),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.authTrustItems[i].title,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppStrings.authTrustItems[i].body,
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
            ),
            if (i != AppStrings.authTrustItems.length - 1)
              Padding(
                padding: const EdgeInsets.only(left: 68),
                child: Divider(height: 1, color: colors.outline),
              ),
          ],
        ],
      ),
    );
  }
}

class _GuestFooter extends StatelessWidget {
  const _GuestFooter({required this.busy, required this.onGuest});

  final bool busy;
  final VoidCallback onGuest;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton.icon(
          key: const Key('auth-gate-guest'),
          onPressed: busy ? null : onGuest,
          style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          icon: const Icon(Icons.person_outline_rounded, size: 20),
          label: const Text(AppStrings.authGuestAction),
        ),
        Text(
          AppStrings.authGuestBody,
          textAlign: TextAlign.center,
          style: AppTextStyles.label.copyWith(
            color: colors.textSecondary,
            fontWeight: FontWeight.w400,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _LinkedCard extends StatelessWidget {
  const _LinkedCard({required this.onHome});

  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      eyebrow: AppStrings.accountLinkLinkedTitle,
      title: AppStrings.authLinkedAlreadyTitle,
      body: AppStrings.authLinkedAlreadyBody,
      icon: Icons.verified_user_rounded,
      stepLabel: AppStrings.authWelcomeStep,
      children: [
        FilledButton(
          onPressed: onHome,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: const Text(AppStrings.authBackHome),
        ),
      ],
    );
  }
}
