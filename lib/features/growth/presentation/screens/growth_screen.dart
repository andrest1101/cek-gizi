import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_motion.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/core/utils/date_format.dart';
import 'package:cekgizi/features/children/domain/entities/child_profile.dart';
import 'package:cekgizi/features/children/presentation/providers/children_providers.dart';
import 'package:cekgizi/features/growth/domain/entities/anthropometry_index.dart';
import 'package:cekgizi/features/growth/domain/entities/growth_measurement.dart';
import 'package:cekgizi/features/growth/presentation/growth_conclusion.dart';
import 'package:cekgizi/features/growth/presentation/growth_summary.dart';
import 'package:cekgizi/features/growth/presentation/providers/growth_providers.dart';
import 'package:cekgizi/features/growth/presentation/widgets/add_measurement_sheet.dart';
import 'package:cekgizi/features/growth/presentation/widgets/growth_banner.dart';
import 'package:cekgizi/features/growth/presentation/widgets/growth_chart.dart';
import 'package:cekgizi/features/growth/presentation/widgets/growth_conclusion_card.dart';
import 'package:cekgizi/features/growth/presentation/widgets/growth_latest_card.dart';
import 'package:cekgizi/features/growth/presentation/widgets/status_copy.dart';
import 'package:cekgizi/features/growth/presentation/widgets/zscore_summary_strip.dart';
import 'package:cekgizi/features/chat/presentation/widgets/tanya_bubble.dart';
import 'package:cekgizi/shared/illustrations/seedling_illustration.dart';
import 'package:cekgizi/shared/widgets/botanical_backdrop.dart';
import 'package:cekgizi/shared/widgets/child_gate.dart';
import 'package:cekgizi/shared/widgets/content_frame.dart';
import 'package:cekgizi/shared/widgets/editorial_header.dart';
import 'package:cekgizi/shared/widgets/empty_state.dart';
import 'package:cekgizi/shared/widgets/error_card.dart';
import 'package:cekgizi/shared/widgets/section_header.dart';
import 'package:cekgizi/shared/widgets/skeleton.dart';
import 'package:cekgizi/shared/widgets/status_pill.dart';
import 'package:cekgizi/shared/widgets/z_score_table.dart';

/// Layar Tumbuh (PRD §6.5): status terbaru, grafik pita SD, riwayat ukur.
class GrowthScreen extends ConsumerStatefulWidget {
  const GrowthScreen({super.key});

  @override
  ConsumerState<GrowthScreen> createState() => _GrowthScreenState();
}

class _GrowthScreenState extends ConsumerState<GrowthScreen> {
  AnthropometryIndex _index = AnthropometryIndex.haz;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: const TanyaBubble(),
      body: SafeArea(
        // Memuat/gagal/kosong dibedakan oleh ChildGate.
        child: ChildGate(
          builder: (context, child) => _GrowthBody(
            child: child,
            index: _index,
            onIndexChanged: (value) => setState(() => _index = value),
          ),
        ),
      ),
    );
  }
}

class _GrowthBody extends ConsumerWidget {
  const _GrowthBody({
    required this.child,
    required this.index,
    required this.onIndexChanged,
  });

  final ChildProfile child;
  final AnthropometryIndex index;
  final ValueChanged<AnthropometryIndex> onIndexChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final measurementsAsync = ref.watch(measurementsProvider(child.id));

    // Grafik sengaja full-bleed: blok lain dibungkus padding, grafik tidak.
    Widget block(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
      child: child,
    );

    return PageBackdrop(
      child: ContentFrame(
        child: ListView(
          key: const Key('growth-list'),
          padding: const EdgeInsets.only(
            top: AppSpacing.md,
            bottom: AppSpacing.xxxl + AppSpacing.lg,
          ),
          children: [
            block(
              EditorialHeader(
                eyebrow: AppStrings.growthEyebrow,
                title: AppStrings.growthHeaderTitle,
                subtitle: AppStrings.growthSubtitle,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            measurementsAsync.when(
              loading: () => block(const _GrowthSkeleton()),
              error: (error, stackTrace) => block(
                ErrorCard(
                  message: AppStrings.growthLoadError,
                  onRetry: () => ref.invalidate(measurementsProvider(child.id)),
                ),
              ),
              data: (measurements) {
                if (measurements.isEmpty) {
                  return block(
                    _GrowthEmptyCard(
                      onAdd: () => showMeasurementSheet(context),
                    ),
                  );
                }

                final sorted = GrowthSummary.sorted(measurements);
                final latest = sorted.last;
                final trend = GrowthSummary.trendOf(measurements).trend;
                final conclusion = GrowthConclusion.from(measurements);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    block(
                      GrowthBanner(child: child, latest: latest, trend: trend),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (conclusion != null) ...[
                      block(GrowthConclusionCard(conclusion: conclusion)),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    block(
                      GrowthLatestCard(
                        latest: latest,
                        onAdd: () => showMeasurementSheet(context),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    block(
                      ZScoreSummaryStrip(
                        latest: latest,
                        selected: index,
                        onChanged: onIndexChanged,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    GrowthChartCard(
                      child: child,
                      index: index,
                      measurementsAsync: measurementsAsync,
                    ),
                    const SizedBox(height: AppSpacing.sectionGap),
                    block(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SectionHeader(
                            title: AppStrings.growthHistoryTitle,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          for (final measurement in sorted.reversed)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              child: _MeasurementTile(measurement: measurement),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Keadaan benar-benar kosong di layar Tumbuh: satu ajakan mengukur.
class _GrowthEmptyCard extends StatelessWidget {
  const _GrowthEmptyCard({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('growth-empty-card'),
      decoration: AppSurfaces.card(context),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: EmptyState(
        icon: Icons.straighten_rounded,
        iconSemantics: AppStrings.growthNoMeasurementsTitle,
        illustration: const SeedlingIllustration(),
        title: AppStrings.growthNoMeasurementsTitle,
        body: AppStrings.growthNoMeasurementsBody,
        action: FilledButton(
          onPressed: onAdd,
          child: const Text(AppStrings.growthNoMeasurementsCta),
        ),
      ),
    );
  }
}

/// Kerangka Tumbuh saat pengukuran masih dimuat.
class _GrowthSkeleton extends StatelessWidget {
  const _GrowthSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Skeleton(height: 172),
        SizedBox(height: AppSpacing.lg),
        Skeleton(height: 96),
        SizedBox(height: AppSpacing.lg),
        Skeleton(height: 184),
      ],
    );
  }
}

/// Kartu grafik: pemilih indeks, grafik pita SD, legenda, dan sumber tabel.
class GrowthChartCard extends ConsumerWidget {
  const GrowthChartCard({
    super.key,
    required this.child,
    required this.index,
    required this.measurementsAsync,
  });

  final ChildProfile child;
  final AnthropometryIndex index;
  final AsyncValue<List<GrowthMeasurement>> measurementsAsync;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppTheme.colorsOf(context);
    final measurements = measurementsAsync.value;
    final latest = measurements == null || measurements.isEmpty
        ? null
        : GrowthSummary.sorted(measurements).last;
    final latestValue = latest == null
        ? null
        : switch (index) {
            AnthropometryIndex.haz =>
              '${GrowthStatusCopy.formatKgCm(latest.lengthHeightCm)} cm',
            AnthropometryIndex.waz =>
              '${GrowthStatusCopy.formatKgCm(latest.weightKg)} kg',
            AnthropometryIndex.whz =>
              '${GrowthStatusCopy.formatKgCm(latest.weightKg)} kg',
          };

    // Permukaan grafik menyentuh tepi layar: tidak ada kartu melayang.
    // Kedalaman tetap dari tone + hairline, bukan bayangan.
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(color: colors.outline, width: 1),
          bottom: BorderSide(color: colors.outline, width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    AppStrings.growthChartTitle,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ),
              if (latestValue != null) ...[
                const SizedBox(width: AppSpacing.sm),
                _LatestValuePill(
                  label: latestValue,
                  semantics:
                      '${AppStrings.growthLatestValueSemantics}: $latestValue',
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          measurementsAsync.when(
            loading: () => const Skeleton(height: 240),
            error: (error, stackTrace) => _ChartError(
              onRetry: () => ref.invalidate(measurementsProvider(child.id)),
            ),
            data: (measurements) {
              final sorted = GrowthSummary.sorted(measurements);
              if (sorted.isEmpty) return const _ChartEmpty();
              final latest = sorted.last;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final height = (constraints.maxWidth * 0.78).clamp(
                        230.0,
                        320.0,
                      );
                      return SizedBox(
                        height: height,
                        child: GrowthChart(
                          child: child,
                          measurements: sorted,
                          index: index,
                          semanticsLabel: _semanticsLabel(latest, index),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ChartReading(latest: latest, index: index),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.touch_app_outlined,
                        size: 16,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          AppStrings.growthChartTapHint,
                          style: AppTextStyles.label.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const _ChartLegend(),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    AppStrings.growthChartCaption,
                    style: AppTextStyles.label.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  if (sorted.length < 2) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: colors.textSecondary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            AppStrings.growthTrendHint,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  static String _semanticsLabel(
    GrowthMeasurement latest,
    AnthropometryIndex index,
  ) {
    final value = switch (index) {
      AnthropometryIndex.haz =>
        'Tinggi ${GrowthStatusCopy.formatKgCm(latest.lengthHeightCm)} cm',
      AnthropometryIndex.waz =>
        'Berat ${GrowthStatusCopy.formatKgCm(latest.weightKg)} kg',
      AnthropometryIndex.whz =>
        'Berat ${GrowthStatusCopy.formatKgCm(latest.weightKg)} kg menurut '
            'panjang/tinggi',
    };
    return 'Grafik pertumbuhan. Pengukuran terakhir $value, '
        'usia ${latest.ageMonths} bulan.';
  }
}

/// Pil angka terakhir pada grafik: nilai ukur terbaru untuk indeks aktif.
/// Warna bukan satu-satunya sinyal - pil ini murni informasi, bukan status.
class _LatestValuePill extends StatelessWidget {
  const _LatestValuePill({required this.label, required this.semantics});

  final String label;
  final String semantics;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Semantics(
      label: semantics,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.label.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

/// Bacaan singkat indeks aktif di bawah grafik: status terakhir dalam bahasa
/// sehari-hari, selalu berpasangan ikon + teks.
class _ChartReading extends StatelessWidget {
  const _ChartReading({required this.latest, required this.index});

  final GrowthMeasurement latest;
  final AnthropometryIndex index;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final status = GrowthStatusCopy.statusOf(latest, index);
    final copy = GrowthStatusCopy.forIndex(index, status);
    final category = GrowthStatusCopy.categoryLabel(index, status);
    final indexLabel = switch (index) {
      AnthropometryIndex.haz => AppStrings.growthTabLengthHeight,
      AnthropometryIndex.waz => AppStrings.growthTabWeight,
      AnthropometryIndex.whz => AppStrings.growthTabWeightHeight,
    };
    final (icon, toneColor) = switch (copy.tone) {
      StatusTone.good => (Icons.check_circle_rounded, colors.statusGood),
      StatusTone.watch => (Icons.info_rounded, colors.statusWatchText),
      StatusTone.alert => (Icons.warning_rounded, colors.statusAlert),
    };
    final label = '$indexLabel: $category';

    return Semantics(
      container: true,
      label: '${AppStrings.growthChartReadingTitle}. $label. ${copy.body}',
      child: ExcludeSemantics(
        child: Container(
          key: const Key('growth-chart-reading'),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: AppSurfaces.sunken(context),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(icon, size: 20, color: toneColor),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppTextStyles.label.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      copy.body,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChartEmpty extends StatelessWidget {
  const _ChartEmpty();

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xxl,
      ),
      decoration: AppSurfaces.sunken(context, radius: AppRadius.card),
      child: Column(
        children: [
          Icon(Icons.show_chart_rounded, size: 32, color: colors.textSecondary),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.growthNoMeasurementsBody,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartError extends StatelessWidget {
  const _ChartError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: AppSurfaces.sunken(context, radius: AppRadius.card),
      child: Column(
        children: [
          Icon(Icons.cloud_off_rounded, color: colors.textSecondary),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.growthReferenceError,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(onPressed: onRetry, child: const Text(AppStrings.retry)),
        ],
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend();

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.sm,
      children: [
        _LegendItem(
          label: AppStrings.growthLegendBand,
          swatch: Container(
            width: 14,
            height: 12,
            decoration: BoxDecoration(
              color: colors.statusGood.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
        _LegendItem(
          label: AppStrings.growthLegendBandWatch,
          swatch: Container(
            width: 14,
            height: 12,
            decoration: BoxDecoration(
              color: colors.statusWatch.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
        _LegendItem(
          label: AppStrings.growthLegendLimit,
          swatch: SizedBox(
            width: 14,
            height: 12,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < 3; i++)
                    Container(width: 3, height: 2, color: colors.textSecondary),
                ],
              ),
            ),
          ),
        ),
        _LegendItem(
          label: AppStrings.growthLegendMedian,
          swatch: SizedBox(
            width: 14,
            height: 12,
            child: Center(
              child: Container(
                width: 14,
                height: 2,
                color: colors.textSecondary,
              ),
            ),
          ),
        ),
        _LegendItem(
          label: AppStrings.growthLegendChild,
          swatch: SizedBox(
            width: 14,
            height: 12,
            child: Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.label, required this.swatch});

  final String label;
  final Widget swatch;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 210),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          swatch,
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              softWrap: true,
              style: AppTextStyles.label.copyWith(
                color: AppTheme.colorsOf(context).textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MeasurementTile extends ConsumerStatefulWidget {
  const _MeasurementTile({required this.measurement});

  final GrowthMeasurement measurement;

  @override
  ConsumerState<_MeasurementTile> createState() => _MeasurementTileState();
}

class _MeasurementTileState extends ConsumerState<_MeasurementTile> {
  bool _expanded = false;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.growthDeleteTitle),
        content: const Text(AppStrings.growthDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(AppStrings.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final childId = ref.read(selectedChildProvider).value?.id;
    if (childId == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(measurementsProvider(childId).notifier)
          .deleteMeasurement(widget.measurement.id);
      messenger.showSnackBar(SnackBar(content: Text(AppStrings.growthDeleted)));
    } catch (_) {
      // Kegagalan jaringan tidak boleh hilang diam-diam: data masih ada.
      messenger.showSnackBar(
        SnackBar(content: Text(AppStrings.growthDeleteError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final measurement = widget.measurement;
    final value =
        '${GrowthStatusCopy.formatKgCm(measurement.weightKg)} kg · '
        '${GrowthStatusCopy.formatKgCm(measurement.lengthHeightCm)} cm';
    final category = GrowthStatusCopy.categoryLabel(
      AnthropometryIndex.haz,
      measurement.statusHaz,
    );
    final tone = GrowthStatusCopy.toneOf(
      AnthropometryIndex.haz,
      measurement.statusHaz,
    );

    return Container(
      key: ValueKey('measurement-${measurement.id}'),
      decoration: AppSurfaces.card(context),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: _expanded,
            label:
                '$value. $category. '
                '${_expanded ? AppStrings.growthDetailCloseSemantics : AppStrings.growthDetailOpenSemantics}',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => setState(() => _expanded = !_expanded),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              value,
                              softWrap: true,
                              style: AppTextStyles.titleMedium.copyWith(
                                color: colors.textPrimary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            StatusPill(label: category, tone: tone),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Icon(
                        _expanded
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        color: colors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: AppMotion.of(context, AppMotion.normal),
            curve: AppMotion.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _expanded
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Divider(height: 1, color: colors.outline),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.md,
                          AppSpacing.lg,
                          AppSpacing.md,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              '${IdDateFormat.full(measurement.measuredOn)} · '
                              '${measurement.ageMonths} ${AppStrings.childAgeMonths}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: AppSurfaces.sunken(context),
                              child: ZScoreTable(measurement: measurement),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () => showMeasurementSheet(
                                    context,
                                    existing: measurement,
                                  ),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                  ),
                                  label: const Text(AppStrings.actionEdit),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                TextButton.icon(
                                  onPressed: () => _confirmDelete(context),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                  ),
                                  label: const Text(AppStrings.actionDelete),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
