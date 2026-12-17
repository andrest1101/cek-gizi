import 'package:flutter/material.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/chat/presentation/widgets/tanya_ai_mark.dart';

/// Keadaan awal Tanya Gizi (v4.3): kartu sambutan + empat kartu pertanyaan
/// siap kirim yang lebih menjelaskan topiknya.
///
/// Kartu vertikal (bukan chip) dipilih agar label panjang tetap rapi pada
/// 360dp dan pembesaran teks 1,3. Ilustrasi tetap dekoratif; makna ada pada
/// teks di sebelahnya.
class ChatEmptyState extends StatelessWidget {
  const ChatEmptyState({super.key, required this.onAsk});

  final void Function(String question) onAsk;

  static const List<_Suggestion> _suggestions = [
    _Suggestion(
      Icons.restaurant_rounded,
      AppStrings.tanyaChipMpasi,
      AppStrings.tanyaChipMpasiHint,
    ),
    _Suggestion(
      Icons.eco_rounded,
      AppStrings.tanyaChipPickyEater,
      AppStrings.tanyaChipPickyEaterHint,
    ),
    _Suggestion(
      Icons.bakery_dining_rounded,
      AppStrings.tanyaChipSnack,
      AppStrings.tanyaChipSnackHint,
    ),
    _Suggestion(
      Icons.local_drink_rounded,
      AppStrings.tanyaChipMilk,
      AppStrings.tanyaChipMilkHint,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return ListView(
      key: const Key('tanya-empty-list'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.xl,
        AppSpacing.screenPadding,
        AppSpacing.xxl,
      ),
      children: [
        const _WelcomeCard(),
        const SizedBox(height: AppSpacing.xxl),
        Row(
          children: [
            Flexible(
              child: Text(
                AppStrings.tanyaQuickChipsTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Divider(height: 1, color: colors.outline)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (var index = 0; index < _suggestions.length; index++) ...[
          if (index > 0) const SizedBox(height: AppSpacing.sm),
          _SuggestionCard(
            suggestion: _suggestions[index],
            onTap: () => onAsk(_suggestions[index].label),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: AppSurfaces.sunken(
            context,
            radius: AppRadius.control + 4,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 16,
                color: colors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  AppStrings.tanyaPrivacyNote,
                  style: AppTextStyles.label.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Kartu sambutan: ilustrasi kecil di kiri, eyebrow, judul, dan penjelasan.
class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: AppSurfaces.card(context, radius: AppRadius.card + 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: colors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: const Center(child: TanyaAiMark(size: 48)),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.tanyaEmptyEyebrow,
                      style: AppTextStyles.label.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      AppStrings.tanyaEmptyTitle,
                      style: AppTextStyles.titleLarge.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            AppStrings.tanyaEmptyBody,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Suggestion {
  const _Suggestion(this.icon, this.label, this.hint);

  final IconData icon;
  final String label;
  final String hint;
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.suggestion, required this.onTap});

  final _Suggestion suggestion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Material(
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control + 4),
        side: BorderSide(color: colors.outline, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
                child: Icon(suggestion.icon, size: 20, color: colors.primary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      suggestion.label,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      suggestion.hint,
                      style: AppTextStyles.label.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
