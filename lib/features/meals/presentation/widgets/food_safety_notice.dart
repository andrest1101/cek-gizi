import 'package:flutter/material.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/domain_ref/food_safety_rules.dart';
import 'package:cekgizi/shared/widgets/sheet_drag_handle.dart';

/// Baris peringatan keamanan pangan ringkas dari
/// `assets/rules/food_safety_rules.json`.
///
/// Menampilkan `short_message` tiap aturan + penanda singkat "Belum ditinjau"
/// bila perlu. Ketuk untuk membuka [FoodSafetyDetailSheet] yang memuat pesan
/// lengkap, sumber, dan catatan peninjauan sekali saja. Selalu ikon + teks
/// (bukan warna saja). Isi pesan diambil apa adanya dari berkas aturan milik
/// pemilik proyek.
class FoodSafetyNotice extends StatelessWidget {
  const FoodSafetyNotice({super.key, required this.rules, this.onTap});

  /// Aturan yang berlaku untuk pangan & usia anak; minimal satu.
  final List<FoodSafetyRule> rules;

  /// Aksi ketuk kustom; default membuka rincian aturan.
  final VoidCallback? onTap;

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
    final summary = rules.map((rule) => rule.shortMessage).join('. ');
    final radius = BorderRadius.circular(AppRadius.control + 4);
    final handleTap =
        onTap ??
        () {
          showFoodSafetyDetailSheet(context, rules: rules);
        };

    return Semantics(
      container: true,
      button: true,
      label: AppStrings.foodSafetyNoticeSemantics(
        summary,
        unreviewed: unreviewed,
      ),
      onTap: handleTap,
      excludeSemantics: true,
      child: Material(
        color: colors.accentContainer,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: handleTap,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.sm,
              AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: colors.accent.withValues(alpha: 0.45),
                width: 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (index, rule) in rules.indexed) ...[
                        if (index > 0) const SizedBox(height: AppSpacing.xs),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 1),
                              child: Icon(
                                iconFor(rule.warningType),
                                size: 16,
                                color: colors.onAccentContainer,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                rule.shortMessage,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: colors.onAccentContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (unreviewed) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 16 + AppSpacing.xs,
                          ),
                          child: Text(
                            AppStrings.foodSafetyUnreviewedShort,
                            style: AppTextStyles.label.copyWith(
                              color: colors.onAccentContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: colors.onAccentContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pesan jujur saat aturan keamanan pangan gagal dimuat dari asset lokal.
class FoodSafetyLoadErrorNotice extends StatelessWidget {
  const FoodSafetyLoadErrorNotice({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(Icons.info_outline_rounded, size: 18, color: colors.textSecondary),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            AppStrings.foodSafetyLoadError,
            style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
          ),
        ),
        TextButton(onPressed: onRetry, child: const Text(AppStrings.retry)),
      ],
    );
  }
}

/// Buka rincian peringatan keamanan pangan: pesan lengkap, sumber, dan
/// penanda "belum ditinjau" bila ada aturan yang belum ditinjau.
Future<void> showFoodSafetyDetailSheet(
  BuildContext context, {
  required List<FoodSafetyRule> rules,
}) async {
  if (rules.isEmpty) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => FoodSafetyDetailSheet(rules: rules),
  );
}

/// Isi bottom sheet rincian peringatan keamanan pangan.
class FoodSafetyDetailSheet extends StatelessWidget {
  const FoodSafetyDetailSheet({super.key, required this.rules});

  final List<FoodSafetyRule> rules;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final textTheme = Theme.of(context).textTheme;
    final media = MediaQuery.of(context);
    final unreviewed = rules.any((rule) => !rule.isReviewed);

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Container(
        key: const Key('food-safety-detail-sheet'),
        constraints: BoxConstraints(maxHeight: media.size.height * 0.85),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.card),
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: SheetDragHandle()),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.accentContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.health_and_safety_rounded,
                      size: 20,
                      color: colors.onAccentContainer,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Semantics(
                        header: true,
                        child: Text(
                          AppStrings.foodSafetyTitle,
                          style: textTheme.titleMedium?.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: AppStrings.actionClose,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Divider(height: 1, color: colors.outline),
              const SizedBox(height: AppSpacing.md),
              for (final (index, rule) in rules.indexed) ...[
                if (index > 0) ...[
                  const SizedBox(height: AppSpacing.md),
                  Divider(height: 1, color: colors.outline),
                  const SizedBox(height: AppSpacing.md),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: colors.accentContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        FoodSafetyNotice.iconFor(rule.warningType),
                        size: 17,
                        color: colors.onAccentContainer,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rule.shortMessage,
                            style: textTheme.labelLarge?.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            rule.message,
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          if (rule.source != null &&
                              rule.source!.trim().isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              AppStrings.foodSafetySource(rule.source!),
                              style: textTheme.labelMedium?.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ],
              if (unreviewed) ...[
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        AppStrings.foodSafetyUnreviewedNote,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton(
                key: const Key('food-safety-detail-close'),
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                child: const Text(AppStrings.actionClose),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
