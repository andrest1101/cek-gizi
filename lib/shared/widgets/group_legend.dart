import 'package:flutter/material.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/meals/presentation/widgets/food_group_logo.dart';

/// Legenda kelompok pangan dengan status ikon + teks; warna bukan sinyal
/// tunggal. Setiap kelompok tampil sebagai ubin agar status "Tercatat" /
/// "Belum tercatat" mudah dipindai dan tidak terpotong di 360dp @1,3.
class GroupLegend extends StatelessWidget {
  const GroupLegend({
    super.key,
    required this.codes,
    required this.met,
    this.onHero = false,
    this.columns = 1,
  });

  final List<String> codes;
  final Set<String> met;
  final bool onHero;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final safeColumns = columns.clamp(1, 2);
    final items = [
      for (final code in codes)
        _LegendItem(code: code, logged: met.contains(code), onHero: onHero),
    ];
    return Semantics(
      container: true,
      label: AppStrings.piringLegendSemantics,
      child: safeColumns == 1
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  items[i],
                ],
              ],
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final width = (constraints.maxWidth - AppSpacing.sm) / 2;
                return Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final item in items)
                      SizedBox(width: width, child: item),
                  ],
                );
              },
            ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.code,
    required this.logged,
    required this.onHero,
  });

  final String code;
  final bool logged;
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final textColor = onHero ? colors.onHeroSurface : colors.textPrimary;
    final statusColor = onHero
        ? (logged ? colors.onHeroSurface : colors.onHeroSurfaceMuted)
        : (logged ? colors.textPrimary : colors.textSecondary);
    final iconColor = onHero
        ? (logged ? colors.onHeroAccent : colors.onHeroSurfaceMuted)
        : (logged ? colors.statusGood : colors.textSecondary);
    final status = logged
        ? AppStrings.piringLegendMet
        : AppStrings.piringLegendMissing;

    return Semantics(
      label: '${AppStrings.groupLabel(code)}. $status',
      excludeSemantics: true,
      child: Container(
        decoration: onHero
            ? BoxDecoration(
                color: colors.onHeroSurface.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadius.control),
                border: Border.all(
                  color: colors.onHeroSurface.withValues(alpha: 0.12),
                ),
              )
            : AppSurfaces.sunken(context, radius: AppRadius.control),
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FoodGroupLogo(code: code, size: 24),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.groupShortLabel(code),
                    softWrap: true,
                    style: AppTextStyles.label.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs + 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Icon(
                          logged
                              ? Icons.check_circle_rounded
                              : Icons.circle_outlined,
                          size: 14,
                          color: iconColor,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          status,
                          softWrap: true,
                          style: AppTextStyles.label.copyWith(
                            color: statusColor,
                            fontSize: 11.5,
                            fontWeight: logged
                                ? FontWeight.w700
                                : FontWeight.w500,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
