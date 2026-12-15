import 'package:flutter/material.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/meals/presentation/widgets/food_group_logo.dart';

/// Legenda kelompok pangan dengan status tekstual; warna bukan sinyal tunggal.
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
    final colors = AppTheme.colorsOf(context);
    final safeColumns = columns.clamp(1, 2);
    final items = [
      for (final code in codes)
        _LegendItem(code: code, logged: met.contains(code), onHero: onHero),
    ];
    return Semantics(
      container: true,
      label: AppStrings.piringLegendSemantics,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (safeColumns == 1)
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: item,
              )
          else
            LayoutBuilder(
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
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _LegendKey(
                icon: Icons.check_circle_rounded,
                label: AppStrings.piringLegendMet,
                color: onHero
                    ? colors.onHeroSurfaceMuted
                    : colors.textSecondary,
                iconColor: colors.accent,
              ),
              _LegendKey(
                icon: Icons.circle_outlined,
                label: AppStrings.piringLegendMissing,
                color: onHero
                    ? colors.onHeroSurfaceMuted
                    : colors.textSecondary,
                iconColor: onHero
                    ? colors.onHeroSurfaceMuted
                    : colors.textSecondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendKey extends StatelessWidget {
  const _LegendKey({
    required this.icon,
    required this.label,
    required this.color,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 14, color: iconColor),
      const SizedBox(width: AppSpacing.xs),
      Text(label, style: AppTextStyles.label.copyWith(color: color)),
    ],
  );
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
        ? colors.onHeroSurfaceMuted
        : colors.textSecondary;
    return Semantics(
      label:
          '${AppStrings.groupLabel(code)}. '
          '${logged ? AppStrings.piringLegendMet : AppStrings.piringLegendMissing}',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FoodGroupLogo(code: code, size: 22),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.groupShortLabel(code),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  logged
                      ? AppStrings.piringLegendMet
                      : AppStrings.piringLegendMissing,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(
                    color: statusColor,
                    fontSize: 10,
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
