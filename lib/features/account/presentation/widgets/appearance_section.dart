import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_colors.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/core/theme/theme_providers.dart';
import 'package:cekgizi/shared/widgets/section_heading.dart';
import 'package:cekgizi/shared/widgets/tonal_icon_circle.dart';

/// Bagian Tampilan di Akun: pilih Terang / Gelap / mengikuti Sistem.
///
/// Murni lokal (tersimpan di `LocalPrefs`), tidak bergantung pada Supabase
/// maupun pengaturan tema perangkat. Default aplikasi = terang.
class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key, this.embedded = false});

  /// `true` bila seksi ini dirender di dalam kartu grup Pengaturan:
  /// tanpa heading & dekorasi kartu sendiri (judul di dalam kartu tetap).
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppTheme.colorsOf(context);
    final mode = ref.watch(themeModeProvider);

    return Column(
      key: const Key('appearance-section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!embedded)
          const SectionHeading(title: AppStrings.accountAppearanceTitle),
        if (!embedded) const SizedBox(height: AppSpacing.md),
        Container(
          decoration: embedded ? null : AppSurfaces.card(context),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  TonalIconCircle(
                    icon: Icons.palette_rounded,
                    iconSemantics: AppStrings.accountAppearanceSemantics,
                    size: 40,
                    iconSize: 20,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.accountAppearanceTitle,
                          style: AppTextStyles.titleMedium.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppStrings.accountAppearanceBody,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              for (var i = 0; i < _themeOptions.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.sm),
                _ThemeOptionCard(
                  option: _themeOptions[i],
                  selected: mode == _themeOptions[i].mode,
                  onTap: () => ref
                      .read(themeModeProvider.notifier)
                      .set(_themeOptions[i].mode),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

final class _ThemeOption {
  const _ThemeOption({
    required this.mode,
    required this.label,
    required this.description,
    required this.icon,
  });

  final ThemeMode mode;
  final String label;
  final String description;
  final IconData icon;
}

const _themeOptions = <_ThemeOption>[
  _ThemeOption(
    mode: ThemeMode.light,
    label: AppStrings.accountThemeLight,
    description: AppStrings.accountThemeLightDesc,
    icon: Icons.light_mode_rounded,
  ),
  _ThemeOption(
    mode: ThemeMode.dark,
    label: AppStrings.accountThemeDark,
    description: AppStrings.accountThemeDarkDesc,
    icon: Icons.dark_mode_rounded,
  ),
  _ThemeOption(
    mode: ThemeMode.system,
    label: AppStrings.accountThemeSystem,
    description: AppStrings.accountThemeSystemDesc,
    icon: Icons.smartphone_rounded,
  ),
];

class _ThemeOptionCard extends StatelessWidget {
  const _ThemeOptionCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _ThemeOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final sunken = AppSurfaces.sunken(context, radius: AppRadius.control);
    final background = selected
        ? colors.primaryContainer
        : (sunken.color ?? colors.surfaceVariant);
    final borderColor = selected ? colors.primary : colors.outline;

    return Semantics(
      button: true,
      selected: selected,
      label:
          '${option.label}. ${option.description}'
          '${selected ? '. ${AppStrings.accountThemeSelectedSemantics}' : ''}',
      excludeSemantics: true,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          side: BorderSide(color: borderColor, width: selected ? 1.5 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('theme-option-${option.mode.name}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.control),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  _ThemePreview(mode: option.mode),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(
                              option.icon,
                              size: 18,
                              color: selected
                                  ? colors.primary
                                  : colors.textSecondary,
                            ),
                            const SizedBox(width: AppSpacing.xs + 2),
                            Expanded(
                              child: Text(
                                option.label,
                                style: AppTextStyles.label.copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          option.description,
                          softWrap: true,
                          style: AppTextStyles.label.copyWith(
                            color: colors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    size: 22,
                    color: selected ? colors.primary : colors.textSecondary,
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

/// Cuplikan tema datar tanpa gradien: latar, bilah aksi, dan kartu.
class _ThemePreview extends StatelessWidget {
  const _ThemePreview({required this.mode});

  final ThemeMode mode;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: colors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: mode == ThemeMode.system
          ? Row(
              children: [
                Expanded(
                  child: _palette(AppTheme.paletteOf(Brightness.light)),
                ),
                Container(width: 1, color: colors.outline),
                Expanded(
                  child: _palette(AppTheme.paletteOf(Brightness.dark)),
                ),
              ],
            )
          : _palette(
              AppTheme.paletteOf(
                mode == ThemeMode.dark ? Brightness.dark : Brightness.light,
              ),
            ),
    );
  }

  Widget _palette(AppColors palette) {
    return ColoredBox(
      color: palette.background,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 5,
              decoration: BoxDecoration(
                color: palette.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 3),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: palette.outline, width: 0.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
