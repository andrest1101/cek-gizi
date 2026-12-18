import 'package:flutter/material.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/domain_ref/food_safety_rules.dart';

/// Kartu peringatan keamanan pangan dari `assets/rules/food_safety_rules.json`.
///
/// Selalu ikon + teks (bukan warna saja) dan menampilkan penanda jujur
/// "belum ditinjau" selama aturan belum ditinjau ahli gizi/bidan (PRD §9.1).
/// Isi pesan diambil apa adanya dari berkas aturan milik pemilik proyek.
class FoodSafetyNotice extends StatelessWidget {
  const FoodSafetyNotice({super.key, required this.rules});

  /// Aturan yang berlaku untuk pangan & usia anak; minimal satu.
  final List<FoodSafetyRule> rules;

  static IconData iconFor(FoodSafetyWarningType type) => switch (type) {
    FoodSafetyWarningType.ageRestriction => Icons.no_food_rounded,
    FoodSafetyWarningType.chokingRisk => Icons.warning_amber_rounded,
    FoodSafetyWarningType.textureWarning => Icons.soup_kitchen_rounded,
    FoodSafetyWarningType.allergen => Icons.health_and_safety_rounded,
    FoodSafetyWarningType.general => Icons.info_outline_rounded,
  };

  @override
  Widget build(BuildContext context) {
    if (rules.isEmpty) return const SizedBox.shrink();
    final colors = AppTheme.colorsOf(context);
    final unreviewed = rules.any((rule) => !rule.isReviewed);

    return Semantics(
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: colors.accentContainer,
          borderRadius: BorderRadius.circular(AppRadius.control + 4),
          border: Border.all(
            color: colors.accent.withValues(alpha: 0.45),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.health_and_safety_rounded,
                    size: 18,
                    color: colors.onAccentContainer,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      AppStrings.foodSafetyTitle,
                      style: AppTextStyles.label.copyWith(
                        color: colors.onAccentContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            for (final rule in rules) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      iconFor(rule.warningType),
                      size: 18,
                      color: colors.onAccentContainer,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      rule.message,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.onAccentContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (unreviewed) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                AppStrings.foodSafetyUnreviewedNote,
                style: AppTextStyles.label.copyWith(
                  color: colors.onAccentContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
