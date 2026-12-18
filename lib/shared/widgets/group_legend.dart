import 'package:flutter/material.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/meals/presentation/widgets/food_group_logo.dart';

/// Legenda kelompok pangan yang ringkas: satu kunci status di atas grid dan
/// tiap kelompok berupa ubin [logo + nama + ikon status].
///
/// Status tidak pernah warna saja: bentuk ikon (ceklis vs lingkaran kosong),
/// ketebalan nama, dan permukaan ubin berbeda; teks kunci + `Semantics` per
/// ubin menjelaskan artinya tanpa mengulang "Belum tercatat" delapan kali.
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _LegendKey(onHero: onHero),
          const SizedBox(height: AppSpacing.sm),
          if (safeColumns == 1)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  items[i],
                ],
              ],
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
        ],
      ),
    );
  }
}

/// Kunci makna ikon, ditulis sekali agar teks tidak mengulang di tiap ubin.
class _LegendKey extends StatelessWidget {
  const _LegendKey({required this.onHero});

  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final labelColor = onHero
        ? colors.onHeroSurfaceMuted
        : colors.textSecondary;
    final metColor = onHero ? colors.onHeroAccent : colors.primary;

    Widget entry(IconData icon, Color color, String label) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTextStyles.label.copyWith(
              color: labelColor,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              height: 1.25,
            ),
          ),
        ],
      );
    }

    return ExcludeSemantics(
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          entry(
            Icons.check_circle_rounded,
            metColor,
            AppStrings.piringLegendMet,
          ),
          entry(
            Icons.circle_outlined,
            labelColor,
            AppStrings.piringLegendMissing,
          ),
        ],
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
    final textColor = onHero
        ? (logged ? colors.onHeroSurface : colors.onHeroSurfaceMuted)
        : (logged ? colors.textPrimary : colors.textSecondary);
    final iconColor = onHero
        ? (logged ? colors.onHeroAccent : colors.onHeroSurfaceMuted)
        : (logged ? colors.primary : colors.textSecondary);
    final status = logged
        ? AppStrings.piringLegendMet
        : AppStrings.piringLegendMissing;

    final BoxDecoration decoration;
    if (onHero) {
      decoration = BoxDecoration(
        color: logged ? colors.onHeroSurface.withValues(alpha: 0.10) : null,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(
          color: colors.onHeroSurface.withValues(alpha: logged ? 0.30 : 0.14),
        ),
      );
    } else if (logged) {
      decoration = BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: colors.primary, width: 1.2),
      );
    } else {
      decoration = AppSurfaces.sunken(context, radius: AppRadius.control);
    }

    return Semantics(
      label: '${AppStrings.groupLabel(code)}. $status',
      excludeSemantics: true,
      child: Container(
        key: ValueKey('group-legend-item-$code'),
        constraints: const BoxConstraints(minHeight: 52),
        alignment: Alignment.centerLeft,
        decoration: decoration,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs + 2,
          vertical: AppSpacing.xs + 2,
        ),
        child: Row(
          children: [
            FoodGroupLogo(code: code, size: 20),
            const SizedBox(width: AppSpacing.xs + 2),
            Expanded(
              child: Text(
                AppStrings.groupShortLabel(code),
                softWrap: true,
                style: AppTextStyles.label.copyWith(
                  color: textColor,
                  fontSize: 12,
                  fontWeight: logged ? FontWeight.w700 : FontWeight.w500,
                  height: 1.25,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              logged ? Icons.check_circle_rounded : Icons.circle_outlined,
              size: 16,
              color: iconColor,
            ),
          ],
        ),
      ),
    );
  }
}
