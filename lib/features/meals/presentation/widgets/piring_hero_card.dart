import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/children/presentation/providers/children_providers.dart';
import 'package:cekgizi/features/meals/domain/services/piring_day.dart';
import 'package:cekgizi/features/meals/presentation/providers/meals_providers.dart';
import 'package:cekgizi/features/meals/presentation/widgets/food_group_logo.dart';
import 'package:cekgizi/features/meals/presentation/widgets/hero_pattern_painter.dart';
import 'package:cekgizi/features/meals/presentation/widgets/piring_ring.dart';
import 'package:cekgizi/shared/widgets/group_legend.dart';
import 'package:cekgizi/shared/widgets/motion/pulse_once.dart';
import 'package:cekgizi/shared/widgets/press_scale.dart';
import 'package:cekgizi/shared/widgets/skeleton.dart';

/// Kartu hero "Piring Hari Ini" di Beranda (PRD §6.3).
///
/// Satu-satunya permukaan solid berwarna di layar ini: hijau tua dengan teks
/// `onHeroSurface`. Susunan: ring → legenda kelompok → catatan target → CTA.
/// Status protein hewani sengaja tidak diulang di sini (tetap ada di Makan)
/// agar kartu tidak memanjang. Usia <6 bulan menampilkan versi ASI eksklusif
/// (tanpa ring).
class PiringHeroCard extends ConsumerWidget {
  const PiringHeroCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(selectedChildProvider).value;
    if (child == null) return const SizedBox.shrink();
    final ageMonths = child.ageInCompletedMonths(DateTime.now());
    if (ageMonths < 6) {
      return const _AsiExclusiveHero();
    }

    final piringAsync = ref.watch(piringTodayProvider(child.id));
    return piringAsync.when(
      loading: () => const _PiringSkeleton(),
      error: (error, stackTrace) => _PiringError(
        onRetry: () => ref.invalidate(piringTodayProvider(child.id)),
      ),
      data: (piring) => piring == null
          ? const SizedBox.shrink()
          : _PiringContent(key: ValueKey(child.id), piring: piring),
    );
  }
}

class _PiringContent extends ConsumerWidget {
  const _PiringContent({super.key, required this.piring});

  final PiringDay piring;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppTheme.colorsOf(context);
    final noProfile = piring.profile == null;
    final met = piring.countedCount;
    final total = piring.targetCount;

    return PulseOnce(
      trigger: piring.countedCount,
      child: Container(
        decoration: AppSurfaces.hero(
          context,
          radius: AppRadius.card + AppSpacing.xs,
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: CustomPaint(
                    painter: HeroPatternPainter(
                      color: colors.onHeroSurface.withValues(alpha: 0.09),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      AppStrings.piringTitle.toUpperCase(),
                      style: AppTextStyles.label.copyWith(
                        color: colors.onHeroSurfaceMuted,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Center(
                    child: PiringRing(
                      met: piring.countedGroups,
                      codes: piring.targetCodes,
                      size: 152,
                      strokeWidth: 14,
                      onHero: true,
                      semanticsLabel: AppStrings.piringGroupsMetSemantics(
                        met,
                        total,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  PulseOnce(
                    key: const Key('piring-target-status-pulse'),
                    trigger: piring.isTargetReached,
                    child: Semantics(
                      label: piring.logs.isEmpty
                          ? AppStrings.piringEmpty
                          : piring.isTargetReached
                          ? AppStrings.piringTargetReached
                          : AppStrings.makanTodayProgress(met, total),
                      excludeSemantics: true,
                      child: Text(
                        piring.logs.isEmpty
                            ? AppStrings.piringEmpty
                            : piring.isTargetReached
                            ? AppStrings.piringTargetReached
                            : AppStrings.makanTodayProgress(met, total),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.onHeroSurface,
                          fontWeight: piring.isTargetReached
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  GroupLegend(
                    codes: piring.targetCodes,
                    met: piring.countedGroups,
                    onHero: true,
                    columns: 2,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    noProfile
                        ? AppStrings.piringNoProfile
                        : AppStrings.piringTargetNote(
                            piring.profile!.targetGroups,
                            breastMilkNotCounted:
                                piring.profile!.countWithoutBreastMilk,
                          ),
                    style: AppTextStyles.label.copyWith(
                      color: colors.onHeroSurfaceMuted,
                      fontSize: 11,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PressScale(
                    haptic: true,
                    child: FilledButton.icon(
                      onPressed: () => context.go('/makan'),
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.onHeroSurface,
                        foregroundColor: colors.heroSurface,
                        minimumSize: const Size.fromHeight(52),
                      ),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text(AppStrings.piringCta),
                    ),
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

class _PiringSkeleton extends StatelessWidget {
  const _PiringSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return PulseOnce(
      trigger: 'asi-exclusive',
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: AppSurfaces.hero(
          context,
          radius: AppRadius.card + AppSpacing.xs,
        ),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Skeleton(width: 140, height: 12, color: colors.heroTrack),
            ),
            const SizedBox(height: AppSpacing.lg),
            Skeleton(
              width: 188,
              height: 188,
              radius: 94,
              color: colors.heroTrack,
            ),
            const SizedBox(height: AppSpacing.md),
            Skeleton(width: 220, height: 16, color: colors.heroTrack),
            const SizedBox(height: AppSpacing.md),
            Skeleton(height: 48, color: colors.heroTrack),
          ],
        ),
      ),
    );
  }
}

class _PiringError extends StatelessWidget {
  const _PiringError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: AppSurfaces.hero(
        context,
        radius: AppRadius.card + AppSpacing.xs,
      ),
      child: Column(
        children: [
          Icon(Icons.cloud_off_rounded, color: colors.onHeroSurface),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.makanLoadError,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.onHeroSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: colors.onHeroSurface),
            child: const Text(AppStrings.retry),
          ),
        ],
      ),
    );
  }
}

class _AsiExclusiveHero extends StatelessWidget {
  const _AsiExclusiveHero();

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Container(
      decoration: AppSurfaces.hero(
        context,
        radius: AppRadius.card + AppSpacing.xs,
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: CustomPaint(
                  painter: HeroPatternPainter(
                    color: colors.onHeroSurface.withValues(alpha: 0.09),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: colors.onHeroSurface,
                        shape: BoxShape.circle,
                      ),
                      child: const FoodGroupLogo(code: 'breast_milk', size: 40),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          AppStrings.asiExclusiveTitle,
                          style: AppTextStyles.titleMedium.copyWith(
                            color: colors.onHeroSurface,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppStrings.asiExclusiveBody,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.onHeroSurfaceMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: () => context.go('/makan'),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.onHeroSurface,
                    foregroundColor: colors.heroSurface,
                  ),
                  icon: const Icon(Icons.water_drop_outlined),
                  label: const Text(AppStrings.heroAsiCta),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
