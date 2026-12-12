import 'package:flutter/material.dart';

import 'package:cekgizi/core/config/app_config.dart';
import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/shared/illustrations/plate_viewfinder_illustration.dart';
import 'package:cekgizi/shared/widgets/app_logo_mark.dart';
import 'package:cekgizi/shared/widgets/section_reveal.dart';
import 'package:cekgizi/shared/widgets/tonal_icon_circle.dart';

/// Kerangka layar auth full-screen dengan bahasa visual yang sama seperti
/// onboarding dan consent: top bar merek, satu hero solid, konten yang bisa
/// digulir, dan footer aksi tetap di atas keyboard.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.icon,
    required this.children,
    this.stepLabel,
    this.onBack,
    this.footer,
    this.showIllustration = false,
    this.scrollKey,
  });

  final String eyebrow;
  final String title;
  final String body;
  final IconData icon;
  final List<Widget> children;
  final String? stepLabel;
  final VoidCallback? onBack;
  final Widget? footer;
  final bool showIllustration;
  final Key? scrollKey;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: [
              SafeArea(
                bottom: false,
                child: _AuthTopBar(stepLabel: stepLabel, onBack: onBack),
              ),
              Expanded(
                child: ListView(
                  key: scrollKey,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.xs,
                    AppSpacing.screenPadding,
                    AppSpacing.xxl,
                  ),
                  children: [
                    SectionReveal(
                      child: _AuthHero(
                        eyebrow: eyebrow,
                        title: title,
                        body: body,
                        icon: icon,
                        showIllustration: showIllustration,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    ...children,
                  ],
                ),
              ),
              if (footer != null)
                Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border(top: BorderSide(color: colors.outline)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenPadding,
                        AppSpacing.md,
                        AppSpacing.screenPadding,
                        AppSpacing.md,
                      ),
                      child: footer!,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthTopBar extends StatelessWidget {
  const _AuthTopBar({this.stepLabel, this.onBack});

  final String? stepLabel;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.sm,
        AppSpacing.screenPadding,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: onBack == null
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: AppStrings.authBack,
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
          ),
          const AppLogoMark(size: 36),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              AppConfig.appName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.titleMedium.copyWith(
                color: colors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (stepLabel != null)
            Flexible(
              flex: 2,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Semantics(
                  label: AppStrings.authStepSemantics,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs + 1,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      stepLabel!,
                      style: AppTextStyles.label.copyWith(
                        color: colors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AuthHero extends StatelessWidget {
  const _AuthHero({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.icon,
    required this.showIllustration,
  });

  final String eyebrow;
  final String title;
  final String body;
  final IconData icon;
  final bool showIllustration;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: AppSurfaces.hero(context),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -52,
            top: -52,
            child: _HeroRing(
              size: 168,
              color: colors.onHeroSurface.withValues(alpha: 0.10),
            ),
          ),
          Positioned(
            right: 12,
            bottom: -44,
            child: _HeroRing(
              size: 104,
              color: colors.onHeroSurface.withValues(alpha: 0.08),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    TonalIconCircle(
                      icon: icon,
                      iconSemantics: AppStrings.consentPrivacySemantics,
                      size: 44,
                      iconSize: 22,
                      backgroundColor: colors.onHeroSurface.withValues(
                        alpha: 0.14,
                      ),
                      iconColor: colors.onHeroSurface,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        eyebrow,
                        style: AppTextStyles.label.copyWith(
                          color: colors.onHeroSurfaceMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: AppTextStyles.titleLarge.copyWith(
                      fontSize: 24,
                      height: 1.25,
                      color: colors.onHeroSurface,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  body,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontSize: 13.5,
                    height: 1.5,
                    color: colors.onHeroSurfaceMuted,
                  ),
                ),
                if (showIllustration) ...[
                  const SizedBox(height: AppSpacing.lg),
                  const Center(
                    child: PlateViewfinderIllustration(size: 128, onHero: true),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroRing extends StatelessWidget {
  const _HeroRing({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color),
      ),
    );
  }
}
