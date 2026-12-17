import 'dart:math' as math;

import 'package:cekgizi/core/theme/app_colors.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Kontras relatif WCAG 2.1 dari dua warna opaque.
double _contrast(Color a, Color b) {
  double channel(double value) => value <= 0.04045
      ? value / 12.92
      : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  double luminance(Color color) =>
      0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
  final la = luminance(a);
  final lb = luminance(b);
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('AppTheme', () {
    test('light theme uses PRD tokens', () {
      final theme = AppTheme.light();
      final colors = theme.extension<AppColors>()!;
      expect(colors.background, const Color(0xFFFBF7F0));
      expect(colors.primary, const Color(0xFF1F6F54));
      expect(colors.primaryContainer, const Color(0xFFD8EBDD));
      expect(theme.scaffoldBackgroundColor, colors.background);
      expect(theme.brightness, Brightness.light);
    });

    test('dark theme uses deep, readable tokens', () {
      final theme = AppTheme.dark();
      final colors = theme.extension<AppColors>()!;
      expect(colors.background, const Color(0xFF101713));
      expect(colors.primary, const Color(0xFF3FA87B));
      expect(colors.primaryContainer, const Color(0xFF0F2E22));
      expect(colors.heroSurface, const Color(0xFF16402F));
      expect(colors.statusAlert, const Color(0xFFF08A80));
      expect(theme.brightness, Brightness.dark);
    });

    test('hero tokens stay readable in both themes (WCAG AA)', () {
      for (final colors in [AppColors.light, AppColors.dark]) {
        expect(colors.heroSurface, isNot(colors.background));
        expect(
          _contrast(colors.onHeroSurface, colors.heroSurface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(colors.onHeroSurfaceMuted, colors.heroSurface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(colors.onHeroAccent, colors.heroSurface),
          greaterThanOrEqualTo(4.5),
        );
      }
    });

    test('light hero uses the deep primary green', () {
      expect(AppColors.light.heroSurface, AppColors.light.primary);
    });

    test('warm chip tokens stay readable in both themes (WCAG AA)', () {
      for (final colors in [AppColors.light, AppColors.dark]) {
        expect(
          _contrast(colors.onAccentContainer, colors.accentContainer),
          greaterThanOrEqualTo(4.5),
        );
        expect(colors.accentContainer, isNot(colors.surface));
      }
    });

    test('text theme uses PlusJakartaSans and PRD sizes', () {
      final textTheme = AppTheme.light().textTheme;
      expect(textTheme.displaySmall?.fontFamily, AppTextStyles.fontFamily);
      expect(textTheme.displaySmall?.fontSize, 28);
      expect(textTheme.titleLarge?.fontSize, 22);
      expect(textTheme.titleMedium?.fontSize, 17);
      expect(textTheme.bodyLarge?.fontSize, 16);
      expect(textTheme.bodySmall?.fontSize, 14);
      expect(textTheme.labelLarge?.fontSize, 13);
    });
  });

  group('Token contrast matrix (WCAG AA)', () {
    // Pasangan yang benar-benar dipakai UI. Teks minimal 4,5:1; ikon/komponen
    // minimal 3:1 (WCAG 1.4.11). Token hiasan (outline, heroEdge) tidak diuji.
    List<(String, Color, Color, double)> textPairs(AppColors c, String mode) => [
      ('$mode textPrimary/background', c.textPrimary, c.background, 4.5),
      ('$mode textPrimary/surface', c.textPrimary, c.surface, 4.5),
      (
        '$mode textPrimary/surfaceVariant',
        c.textPrimary,
        c.surfaceVariant,
        4.5,
      ),
      (
        '$mode textPrimary/primaryContainer',
        c.textPrimary,
        c.primaryContainer,
        4.5,
      ),
      ('$mode textSecondary/background', c.textSecondary, c.background, 4.5),
      ('$mode textSecondary/surface', c.textSecondary, c.surface, 4.5),
      (
        '$mode textSecondary/surfaceVariant',
        c.textSecondary,
        c.surfaceVariant,
        4.5,
      ),
      ('$mode onPrimary/primary', c.onPrimary, c.primary, 4.5),
      (
        '$mode primary/primaryContainer',
        c.primary,
        c.primaryContainer,
        4.5,
      ),
      (
        '$mode onAccentContainer/accentContainer',
        c.onAccentContainer,
        c.accentContainer,
        4.5,
      ),
      ('$mode statusGood/background', c.statusGood, c.background, 4.5),
      ('$mode statusGood/surface', c.statusGood, c.surface, 4.5),
      (
        '$mode statusWatchText/background',
        c.statusWatchText,
        c.background,
        4.5,
      ),
      ('$mode statusWatchText/surface', c.statusWatchText, c.surface, 4.5),
      ('$mode statusAlert/background', c.statusAlert, c.background, 4.5),
      ('$mode statusAlert/surface', c.statusAlert, c.surface, 4.5),
      (
        '$mode onHeroSurface/heroSurface',
        c.onHeroSurface,
        c.heroSurface,
        4.5,
      ),
      (
        '$mode onHeroSurfaceMuted/heroSurface',
        c.onHeroSurfaceMuted,
        c.heroSurface,
        4.5,
      ),
      (
        '$mode onHeroAccent/heroSurface',
        c.onHeroAccent,
        c.heroSurface,
        4.5,
      ),
      // Ikon aksi utama di atas latar (non-teks).
      ('$mode primary/background', c.primary, c.background, 3),
      ('$mode primary/surface', c.primary, c.surface, 3),
    ];

    for (final (mode, colors) in [
      ('light', AppColors.light),
      ('dark', AppColors.dark),
    ]) {
      test('$mode: semua pasangan teks/ikon memenuhi ambang', () {
        for (final (name, fg, bg, minimum) in textPairs(colors, mode)) {
          expect(
            _contrast(fg, bg),
            greaterThanOrEqualTo(minimum),
            reason: '$name gagal kontras minimal $minimum:1',
          );
        }
      });
    }

    test('splash tetap terbaca (konstan light & dark)', () {
      expect(
        _contrast(AppSurfaces.onSplashSurface, AppSurfaces.splashSurface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(AppSurfaces.onSplashSurfaceMuted, AppSurfaces.splashSurface),
        greaterThanOrEqualTo(4.5),
      );
    });
  });

  group('AppColors extension', () {
    test('copyWith overrides only requested tokens', () {
      final updated = AppColors.light.copyWith(
        primary: const Color(0xFF000000),
      );
      expect(updated.primary, const Color(0xFF000000));
      expect(updated.background, AppColors.light.background);
      expect(updated.accent, AppColors.light.accent);
    });

    test('lerp returns midpoint colors', () {
      final lerped = AppColors.light.lerp(AppColors.dark, 0.5);
      expect(
        lerped.background,
        Color.lerp(AppColors.light.background, AppColors.dark.background, 0.5),
      );
    });

    test('status colors are distinct from surface', () {
      for (final colors in [AppColors.light, AppColors.dark]) {
        expect(colors.statusGood, isNot(colors.surface));
        expect(colors.statusAlert, isNot(colors.surface));
      }
    });
  });

  group('Spacing and radius tokens (PRD 7.4)', () {
    test('spacing scale is 4pt based', () {
      expect(
        [
          AppSpacing.xs,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.xxl,
          AppSpacing.xxxl,
        ],
        [4, 8, 12, 16, 20, 24, 32],
      );
      expect(AppSpacing.screenPadding, 20);
      expect(AppSpacing.sectionGap, 28);
    });

    test('radius tokens match PRD', () {
      expect(AppRadius.control, 12);
      expect(AppRadius.card, 20);
      expect(AppRadius.pill, 999);
    });
  });
}
