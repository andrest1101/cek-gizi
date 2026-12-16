import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/shared/widgets/sheet_drag_handle.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/meals/domain/services/dietary_diversity.dart';
import 'package:cekgizi/features/meals/presentation/widgets/food_group_logo.dart';
import 'package:cekgizi/features/meals/presentation/providers/meals_providers.dart';
import 'package:cekgizi/shared/widgets/tonal_icon_circle.dart';

/// Buka penjelasan "Cara kerja Piring Hari Ini".
Future<void> showPiringInfoSheet(
  BuildContext context, {
  required DiversityProfile? profile,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => PiringInfoSheet(profile: profile),
  );
}

/// Penjelasan aturan yang dipakai Piring Hari Ini, tanpa istilah teknis dan
/// tanpa klaim medis. Target selalu berasal dari `nutrition_rules.json`.
class PiringInfoSheet extends ConsumerWidget {
  const PiringInfoSheet({super.key, required this.profile});

  final DiversityProfile? profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppTheme.colorsOf(context);
    final rulesAsync = ref.watch(nutritionRulesProvider);
    final media = MediaQuery.of(context);
    final reviewed = rulesAsync.value?.isReviewed;
    // Kegagalan memuat aturan tidak boleh tampak seperti "sudah ditinjau".
    final reviewUnknown = rulesAsync.hasError;

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.card),
        ),
        child: Container(
          color: colors.surface,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          constraints: BoxConstraints(maxHeight: media.size.height * 0.78),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: SheetDragHandle()),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.info_outline_rounded,
                      color: colors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            AppStrings.piringInfoTitle,
                            style: AppTextStyles.titleMedium.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppStrings.piringInfoIntro,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: SingleChildScrollView(
                  key: const Key('piring-info-sheet'),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _InfoBlock(
                        icon: Icons.today_rounded,
                        title: AppStrings.piringInfoResetTitle,
                        body: AppStrings.piringInfoResetBody,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _InfoBlock(
                        icon: Icons.donut_large_rounded,
                        title: AppStrings.piringInfoTargetTitle,
                        body: profile == null
                            ? AppStrings.piringNoProfile
                            : AppStrings.piringInfoTargetBody(
                                profile!.targetGroups,
                                breastMilkNotCounted:
                                    profile!.countWithoutBreastMilk,
                              ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _InfoBlock(
                        logoCode: 'breast_milk',
                        title: AppStrings.piringInfoAsiTitle,
                        body: AppStrings.piringInfoAsiBody,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _InfoBlock(
                        icon: Icons.egg_alt_rounded,
                        title: AppStrings.piringInfoAnimalTitle,
                        body: AppStrings.piringInfoAnimalBody,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _InfoBlock(
                        icon: Icons.edit_note_rounded,
                        title: AppStrings.piringInfoNotJudgingTitle,
                        body: AppStrings.piringInfoNotJudgingBody,
                      ),
                      if (reviewed == false || reviewUnknown) ...[
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: AppSurfaces.sunken(context),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                reviewUnknown
                                    ? Icons.cloud_off_rounded
                                    : Icons.science_outlined,
                                size: 18,
                                color: colors.statusWatchText,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  reviewUnknown
                                      ? AppStrings.piringReviewStatusError
                                      : AppStrings.piringUnreviewedCaption,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: colors.textSecondary,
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
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(AppStrings.piringInfoClose),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({
    this.icon,
    this.logoCode,
    required this.title,
    required this.body,
  }) : assert(
         (icon == null) != (logoCode == null),
         'Isi tepat satu: icon atau logoCode.',
       );

  final IconData? icon;
  final String? logoCode;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (logoCode != null)
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: FoodGroupLogo(code: logoCode!, size: 34),
          )
        else
          TonalIconCircle(
            icon: icon!,
            iconSemantics: title,
            size: 40,
            iconSize: 20,
          ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.titleMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
