import 'package:flutter/material.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/core/utils/date_format.dart';
import 'package:cekgizi/features/growth/domain/entities/growth_measurement.dart';
import 'package:cekgizi/features/growth/presentation/widgets/status_copy.dart';
import 'package:cekgizi/shared/widgets/metric_tile.dart';
import 'package:cekgizi/shared/widgets/motion/pulse_once.dart';
import 'package:cekgizi/shared/widgets/press_scale.dart';
import 'package:cekgizi/shared/widgets/tonal_icon_circle.dart';

/// Kartu ukuran terakhir di layar Tumbuh: dua metrik besar, tanggal, dan
/// CTA utama "Tambah ukuran" (56dp). Menggantikan CTA kecil di dalam kartu
/// status agar satu aksi jelas per layar.
class GrowthLatestCard extends StatelessWidget {
  const GrowthLatestCard({
    super.key,
    required this.latest,
    required this.onAdd,
  });

  final GrowthMeasurement latest;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return PulseOnce(
      trigger:
          '${latest.id}|${latest.measuredOn.millisecondsSinceEpoch}|'
          '${latest.weightKg}|${latest.lengthHeightCm}',
      scale: 1.02,
      child: Container(
        key: const Key('growth-latest-card'),
        decoration: AppSurfaces.card(context),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const TonalIconCircle(
                  icon: Icons.straighten_rounded,
                  iconSemantics: AppStrings.growthLatestCardTitle,
                  size: 40,
                  iconSize: 20,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    AppStrings.growthLatestCardTitle,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  IdDateFormat.short(latest.measuredOn),
                  style: AppTextStyles.label.copyWith(
                    color: colors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: MetricTile(
                    label: AppStrings.growthLatestWeight,
                    value: GrowthStatusCopy.formatKgCm(latest.weightKg),
                    unit: 'kg',
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: MetricTile(
                    label: AppStrings.growthLatestHeight,
                    value: GrowthStatusCopy.formatKgCm(latest.lengthHeightCm),
                    unit: 'cm',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            PressScale(
              haptic: true,
              child: FilledButton.icon(
                onPressed: onAdd,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                icon: const Icon(Icons.add_rounded),
                label: const Text(AppStrings.growthAddMeasurement),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
