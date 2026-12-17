import 'package:flutter/material.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_layout.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/chat/presentation/widgets/tanya_ai_mark.dart';

/// Membuka penjelasan singkat tentang Tanya Gizi: fungsi, data yang dikirim,
/// kuota harian, dan jalur darurat.
///
/// Isinya hanya merangkum aturan yang sudah berlaku di PRD - tidak ada data
/// gizi baru, diagnosis, atau janji kemampuan.
Future<void> showTanyaAboutSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => const TanyaAboutSheet(),
  );
}

class TanyaAboutSheet extends StatelessWidget {
  const TanyaAboutSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppLayout.formMaxWidth),
          child: SingleChildScrollView(
            key: const Key('tanya-about-sheet'),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              0,
              AppSpacing.screenPadding,
              AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(
                          AppRadius.control + 4,
                        ),
                      ),
                      child: const Center(child: TanyaAiMark(size: 26)),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              AppStrings.tanyaAboutTitle,
                              style: AppTextStyles.titleLarge.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            AppStrings.tanyaAboutSubtitle,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                const _AboutRow(
                  icon: Icons.school_outlined,
                  title: AppStrings.tanyaAboutEducationTitle,
                  body: AppStrings.tanyaAboutEducationBody,
                ),
                const _AboutRow(
                  icon: Icons.shield_outlined,
                  title: AppStrings.tanyaAboutPrivacyTitle,
                  body: AppStrings.tanyaAboutPrivacyBody,
                ),
                _AboutRow(
                  icon: Icons.hourglass_empty_rounded,
                  title: AppStrings.tanyaAboutQuotaTitle,
                  body: AppStrings.tanyaAboutQuotaBody(),
                ),
                const _AboutRow(
                  icon: Icons.emergency_outlined,
                  title: AppStrings.tanyaAboutEmergencyTitle,
                  body: AppStrings.tanyaAboutEmergencyBody,
                  alert: true,
                ),
                const SizedBox(height: AppSpacing.xs),
                Container(
                  width: double.infinity,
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
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 52),
                    ),
                    child: const Text(AppStrings.tanyaAboutClose),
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

/// Baris penjelasan dengan ikon tonal. [alert] memakai nada perhatian untuk
/// jalur darurat - selalu berpasangan dengan ikon dan judul bertulisan.
class _AboutRow extends StatelessWidget {
  const _AboutRow({
    required this.icon,
    required this.title,
    required this.body,
    this.alert = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final tint = alert ? colors.statusAlert : colors.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 18, color: tint),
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
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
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
      ),
    );
  }
}
