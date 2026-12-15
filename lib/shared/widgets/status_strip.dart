import 'package:flutter/material.dart';

import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';

enum StatusStripTone { positive, attention, neutral }

/// Status singkat dengan ikon dan teks eksplisit, bukan warna saja.
class StatusStrip extends StatelessWidget {
  const StatusStrip({
    super.key,
    required this.icon,
    required this.label,
    this.tone = StatusStripTone.neutral,
    this.onHero = false,
  });

  final IconData icon;
  final String label;
  final StatusStripTone tone;
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final (background, foreground) = onHero
        ? (colors.heroTrack, colors.onHeroSurface)
        : switch (tone) {
            StatusStripTone.positive => (
              colors.primaryContainer,
              colors.primary,
            ),
            StatusStripTone.attention => (
              colors.accentContainer,
              colors.onAccentContainer,
            ),
            StatusStripTone.neutral => (
              colors.surfaceVariant,
              colors.textSecondary,
            ),
          };
    return Semantics(
      container: true,
      label: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: foreground),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
