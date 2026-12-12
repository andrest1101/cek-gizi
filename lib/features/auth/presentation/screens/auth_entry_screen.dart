import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/auth/domain/failures/auth_failure.dart';
import 'package:cekgizi/features/auth/presentation/providers/auth_providers.dart';
import 'package:cekgizi/features/auth/presentation/widgets/auth_email_field.dart';
import 'package:cekgizi/features/auth/presentation/widgets/auth_feedback.dart';
import 'package:cekgizi/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:cekgizi/features/auth/presentation/widgets/google_logo.dart';

/// Layar Masuk (OTP untuk akun lama).
class AuthLoginScreen extends StatelessWidget {
  const AuthLoginScreen({super.key});

  @override
  Widget build(BuildContext context) => const _AuthEntryScreen(signIn: true);
}

/// Layar Daftar (menautkan email/Google ke sesi perangkat agar UID tetap).
class AuthRegisterScreen extends StatelessWidget {
  const AuthRegisterScreen({super.key});

  @override
  Widget build(BuildContext context) => const _AuthEntryScreen(signIn: false);
}

class _AuthEntryScreen extends ConsumerStatefulWidget {
  const _AuthEntryScreen({required this.signIn});

  final bool signIn;

  @override
  ConsumerState<_AuthEntryScreen> createState() => _AuthEntryScreenState();
}

class _AuthEntryScreenState extends ConsumerState<_AuthEntryScreen> {
  final _emailController = TextEditingController();
  final _emailFocus = FocusNode();
  bool _googlePending = false;

  bool get _signIn => widget.signIn;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(accountLinkProvider.notifier).beginPurpose(signIn: _signIn);
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/auth/welcome');
    }
  }

  Future<void> _submit(AccountLinkNotifier notifier) async {
    FocusScope.of(context).unfocus();
    final sent = await notifier.sendCodeForPurpose(
      _emailController.text,
      signIn: _signIn,
    );
    if (!mounted || !sent) return;
    context.push('/auth/otp');
  }

  Future<void> _google(AccountLinkNotifier notifier) async {
    final opened = await notifier.continueWithGoogleFor(signIn: _signIn);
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
    final colors = AppTheme.colorsOf(context);
    final state = ref.watch(accountLinkProvider);
    final notifier = ref.read(accountLinkProvider.notifier);
    final failure = state.failure;
    final showBannerFailure =
        failure != null && failure != AuthFailureKind.invalidEmail;

    ref.listen(accountLinkStatusProvider, (previous, next) {
      if (next.isLinked && !(previous?.isLinked ?? false)) {
        context.go('/');
      }
    });

    return AuthScaffold(
      scrollKey: Key(_signIn ? 'auth-login-list' : 'auth-register-list'),
      onBack: _back,
      eyebrow: _signIn ? 'MASUK' : 'DAFTAR',
      title: _signIn ? AppStrings.authLoginTitle : AppStrings.authRegisterTitle,
      body: _signIn ? AppStrings.authLoginBody : AppStrings.authRegisterBody,
      icon: _signIn ? Icons.login_rounded : Icons.person_add_alt_1_rounded,
      stepLabel: AppStrings.authWelcomeStep,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showBannerFailure) ...[
            AuthFeedback.error(authFailureText(failure)),
            const SizedBox(height: AppSpacing.md),
          ],
          FilledButton(
            key: const Key('auth-send-code'),
            onPressed: state.busy ? null : () => _submit(notifier),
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
                      Text(
                        _signIn
                            ? AppStrings.authLoginSendAction
                            : AppStrings.authRegisterSendAction,
                      ),
                    ],
                  )
                : Text(
                    _signIn
                        ? AppStrings.authLoginSendAction
                        : AppStrings.authRegisterSendAction,
                  ),
          ),
        ],
      ),
      children: [
        AuthEmailField(
          controller: _emailController,
          focusNode: _emailFocus,
          enabled: !state.busy,
          autofocus: true,
          errorText: failure == AuthFailureKind.invalidEmail
              ? AppStrings.authErrorInvalidEmail
              : null,
          onChanged: (_) {
            if (state.failure != null) notifier.clearFeedback();
          },
          onSubmitted: (_) => _submit(notifier),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(child: Divider(color: colors.outline)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(
                AppStrings.authOrDivider,
                style: AppTextStyles.label.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            Expanded(child: Divider(color: colors.outline)),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        OutlinedButton.icon(
          key: const Key('auth-entry-google'),
          onPressed: state.busy ? null : () => _google(notifier),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
          icon: const GoogleLogo(size: 22),
          label: Text(
            _signIn
                ? AppStrings.authLoginGoogleAction
                : AppStrings.authRegisterGoogleAction,
          ),
        ),
        if (_googlePending) ...[
          const SizedBox(height: AppSpacing.md),
          AuthFeedback.info(
            _signIn
                ? AppStrings.authGooglePendingSignIn
                : AppStrings.accountLinkGooglePending,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        _NoteCard(
          icon: _signIn ? Icons.info_outline_rounded : Icons.shield_rounded,
          text: _signIn
              ? AppStrings.authLoginNote
              : AppStrings.authRegisterNote,
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              _signIn
                  ? AppStrings.authLoginSwitchQuestion
                  : AppStrings.authRegisterSwitchQuestion,
            ),
            TextButton(
              onPressed: state.busy
                  ? null
                  : () => context.push(
                      _signIn ? '/auth/register' : '/auth/login',
                    ),
              style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
              child: Text(
                _signIn
                    ? AppStrings.authLoginSwitchAction
                    : AppStrings.authRegisterSwitchAction,
              ),
            ),
          ],
        ),
        if (_signIn)
          Align(
            alignment: Alignment.center,
            child: TextButton(
              onPressed: state.busy
                  ? null
                  : () => context.push('/auth/recovery'),
              style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
              child: const Text(AppStrings.authHelpAction),
            ),
          ),
        Align(
          alignment: Alignment.center,
          child: TextButton.icon(
            onPressed: state.busy ? null : () => _guest(notifier),
            style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
            icon: const Icon(Icons.person_outline_rounded, size: 18),
            label: const Text(AppStrings.authGuestAction),
          ),
        ),
      ],
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Container(
      decoration: AppSurfaces.sunken(context),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: colors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.label.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w400,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
