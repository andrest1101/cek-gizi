import 'package:flutter/material.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/growth/presentation/growth_conclusion.dart';

/// Kartu kesimpulan tumbuh: jawaban singkat "tumbuh baik / perlu perhatian"
/// dari data pengukuran deterministik, dengan ikon + teks (bukan warna saja).
class GrowthConclusionCard extends StatelessWidget {
  const GrowthConclusionCard({super.key, required this.conclusion});

  final GrowthConclusion conclusion;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final (icon, color, background) = switch (conclusion.tone) {
      GrowthConclusionTone.good => (
        Icons.check_circle_rounded,
        colors.statusGood,
        colors.statusGood.withValues(alpha: 0.12),
      ),
      GrowthConclusionTone.watch => (
        Icons.info_rounded,
        colors.statusWatchText,
        colors.statusWatch.withValues(alpha: 0.16),
      ),
      GrowthConclusionTone.alert => (
        Icons.warning_rounded,
        colors.statusAlert,
        colors.statusAlert.withValues(alpha: 0.12),
      ),
      GrowthConclusionTone.insufficient => (
        Icons.timeline_rounded,
        colors.primary,
        colors.primaryContainer,
      ),
    };
    final semanticsLabel = [
      AppStrings.growthConclusionTitle,
      conclusion.title,
      conclusion.body,
      ...conclusion.facts,
    ].join('. ');

    return Semantics(
      container: true,
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Container(
          key: const Key('growth-conclusion-card'),
          decoration: AppSurfaces.card(context),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: background,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 24, color: color),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.growthConclusionTitle,
                          style: AppTextStyles.label.copyWith(
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          conclusion.title,
                          style: AppTextStyles.titleMedium.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                conclusion.body,
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.textSecondary,
                  height: 1.4,
                ),
              ),
              if (conclusion.facts.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Divider(height: 1, thickness: 1, color: colors.outline),
                const SizedBox(height: AppSpacing.sm),
                for (var i = 0; i < conclusion.facts.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == conclusion.facts.length - 1
                          ? 0
                          : AppSpacing.xs,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: colors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            conclusion.facts[i],
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
