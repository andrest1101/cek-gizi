import 'package:flutter/material.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_motion.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/growth/domain/entities/anthropometry_index.dart';
import 'package:cekgizi/features/growth/domain/entities/growth_measurement.dart';
import 'package:cekgizi/features/growth/presentation/widgets/status_copy.dart';

/// Ringkasan tiga z-score pengukuran terakhir, sekaligus pemilih indeks grafik.
///
/// Satu pil tersegmen kompak: label → angka z → status ikon+teks. Ubin
/// terpilih memakai `primary` solid agar jelas seperti kontrol segmen; ubin
/// lain transparan di atas `sunken`. Status tetap dibedakan lewat ikon +
/// teks, bukan warna saja.
class ZScoreSummaryStrip extends StatelessWidget {
  const ZScoreSummaryStrip({
    super.key,
    required this.latest,
    required this.selected,
    required this.onChanged,
  });

  final GrowthMeasurement latest;
  final AnthropometryIndex selected;
  final ValueChanged<AnthropometryIndex> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppSurfaces.sunken(context, radius: AppRadius.card),
      padding: const EdgeInsets.all(4),
      // ListView memberi constraint tinggi tak-terbatas; `stretch` di dalam
      // Row butuh tinggi terukur → `IntrinsicHeight` menghitung tinggi
      // mengikuti ubin tertinggi (bukan stretch infinity).
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final index in AnthropometryIndex.values)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _ZTile(
                    index: index,
                    measurement: latest,
                    selected: index == selected,
                    onTap: () => onChanged(index),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ZTile extends StatelessWidget {
  const _ZTile({
    required this.index,
    required this.measurement,
    required this.selected,
    required this.onTap,
  });

  final AnthropometryIndex index;
  final GrowthMeasurement measurement;
  final bool selected;
  final VoidCallback onTap;

  (String, String?, double) get _data => switch (index) {
    AnthropometryIndex.haz => (
      AppStrings.growthTabLengthHeightShort,
      measurement.statusHaz,
      measurement.haz,
    ),
    AnthropometryIndex.waz => (
      AppStrings.growthTabWeightShort,
      measurement.statusWaz,
      measurement.waz,
    ),
    AnthropometryIndex.whz => (
      AppStrings.growthTabWeightHeightShort,
      measurement.statusWhz,
      measurement.whz,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final (label, statusCode, z) = _data;
    final tone = GrowthStatusCopy.toneOf(index, statusCode);
    final status = GrowthStatusCopy.categoryLabel(index, statusCode);
    final (icon, toneColor) = switch (tone) {
      StatusTone.good => (Icons.check_circle_rounded, colors.statusGood),
      StatusTone.watch => (Icons.info_rounded, colors.statusWatchText),
      StatusTone.alert => (Icons.warning_rounded, colors.statusAlert),
    };
    final foreground = selected ? colors.onPrimary : colors.textSecondary;
    final iconColor = selected ? colors.onPrimary : toneColor;

    return Semantics(
      button: true,
      selected: selected,
      label: '$label. z ${GrowthStatusCopy.formatZ(z)}. $status',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: ConstrainedBox(
            // Tetap di atas 48dp agar target sentuh aman, tetapi jauh lebih
            // ringkas dari versi 84dp supaya kartu tidak mendominasi layar.
            constraints: const BoxConstraints(minHeight: 64),
            child: AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.fast),
              curve: AppMotion.easeOutCubic,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xs + 2,
              ),
              decoration: BoxDecoration(
                color: selected ? colors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label.copyWith(
                      color: foreground,
                      fontSize: 10,
                      letterSpacing: 0.3,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    GrowthStatusCopy.formatZ(z),
                    style: AppTextStyles.heroNumber.copyWith(
                      color: selected ? colors.onPrimary : colors.textPrimary,
                      fontSize: 20,
                      height: 1.15,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 12, color: iconColor),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          status,
                          maxLines: 2,
                          softWrap: true,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.label.copyWith(
                            color: iconColor,
                            fontSize: 9.5,
                            height: 1.15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
