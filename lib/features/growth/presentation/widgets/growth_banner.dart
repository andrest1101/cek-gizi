import 'package:flutter/material.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/core/utils/date_format.dart';
import 'package:cekgizi/features/children/domain/entities/child_profile.dart';
import 'package:cekgizi/features/growth/domain/entities/growth_measurement.dart';
import 'package:cekgizi/features/growth/domain/services/growth_trend_evaluator.dart';
import 'package:cekgizi/shared/illustrations/onboarding_growth_illustration.dart';

/// Banner ringkas di puncak layar Tumbuh: ajakan memantau, ilustrasi
/// skematik (tanpa angka), tanggal ukur terakhir, dan arah tren.
///
/// Ilustrasi dekoratif dikecualikan dari semantik; pembaca layar menerima
/// satu kalimat utuh dari banner ini. Meta tanggal & tren dibuat selebar
/// kartu agar tidak sempit di 360dp pada text scale 1,3.
class GrowthBanner extends StatelessWidget {
  const GrowthBanner({
    super.key,
    required this.child,
    required this.latest,
    required this.trend,
  });

  final ChildProfile child;
  final GrowthMeasurement latest;
  final GrowthTrend trend;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final dateLabel = IdDateFormat.full(latest.measuredOn);
    final (trendIcon, trendLabel, trendColor) = switch (trend) {
      GrowthTrend.needsAttention => (
        Icons.trending_down_rounded,
        AppStrings.growthBannerTrendAttention,
        colors.statusWatchText,
      ),
      GrowthTrend.tracked => (
        Icons.trending_up_rounded,
        AppStrings.growthBannerTrendOk,
        colors.primary,
      ),
      GrowthTrend.insufficientData => (
        Icons.timeline_rounded,
        AppStrings.growthBannerTrendInsufficient,
        colors.textSecondary,
      ),
    };
    final semantics =
        '${AppStrings.growthBannerTitle(child.nickname)}. '
        '${AppStrings.growthBannerDateLabel} $dateLabel. $trendLabel.';

    return Semantics(
      container: true,
      label: semantics,
      child: ExcludeSemantics(
        child: Container(
          key: const Key('growth-banner'),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              color: colors.primary.withValues(alpha: 0.18),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.growthBannerTitle(child.nickname),
                          style: AppTextStyles.titleMedium.copyWith(
                            color: colors.textPrimary,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          AppStrings.growthBannerBody,
                          style: AppTextStyles.label.copyWith(
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w400,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const SizedBox(
                    width: 76,
                    child: OnboardingGrowthIllustration(size: 76),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _MetaRow(
                icon: Icons.calendar_today_rounded,
                color: colors.textSecondary,
                label: '${AppStrings.growthBannerDateLabel} · $dateLabel',
              ),
              const SizedBox(height: AppSpacing.xs),
              _MetaRow(icon: trendIcon, color: trendColor, label: trendLabel),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.label.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}
