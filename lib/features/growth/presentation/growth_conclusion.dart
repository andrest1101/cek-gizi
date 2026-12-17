import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/features/growth/domain/entities/anthropometry_index.dart';
import 'package:cekgizi/features/growth/domain/entities/growth_measurement.dart';
import 'package:cekgizi/features/growth/domain/services/growth_trend_evaluator.dart';
import 'package:cekgizi/features/growth/presentation/growth_summary.dart';
import 'package:cekgizi/features/growth/presentation/widgets/status_copy.dart';

/// Nada kesimpulan tumbuh. `insufficient` dipakai saat status terakhir aman
/// tetapi belum ada cukup data untuk menilai arah pertumbuhan.
enum GrowthConclusionTone { good, watch, alert, insufficient }

/// Kesimpulan pertumbuhan deterministik dari data pengukuran & aturan resmi.
///
/// Murni Dart tanpa UI dan tanpa AI: hanya memakai klasifikasi Permenkes yang
/// sudah tersimpan, [GrowthStatusSummary], [GrowthTrendEvaluator], dan
/// selisih berat. Bukan diagnosis.
final class GrowthConclusion {
  const GrowthConclusion({
    required this.tone,
    required this.title,
    required this.body,
    required this.facts,
  });

  final GrowthConclusionTone tone;
  final String title;
  final String body;
  final List<String> facts;

  /// Null bila belum ada pengukuran.
  static GrowthConclusion? from(List<GrowthMeasurement> measurements) {
    if (measurements.isEmpty) return null;

    final ordered = GrowthSummary.sorted(measurements);
    final latest = ordered.last;
    final worst = GrowthStatusSummary.worstOf(latest);
    final trend = GrowthSummary.trendOf(ordered);
    final weightDelta = GrowthSummary.weightDeltaOf(ordered);

    final entries = <({AnthropometryIndex index, String? status})>[
      (index: AnthropometryIndex.haz, status: latest.statusHaz),
      (index: AnthropometryIndex.waz, status: latest.statusWaz),
      (index: AnthropometryIndex.whz, status: latest.statusWhz),
    ];
    var normalCount = 0;
    for (final entry in entries) {
      if (entry.status != null &&
          GrowthStatusCopy.toneOf(entry.index, entry.status) ==
              StatusTone.good) {
        normalCount++;
      }
    }

    final facts = <String>[
      AppStrings.growthConclusionFactsNormal(normalCount, entries.length),
      if (weightDelta != null) GrowthStatusCopy.weightDeltaLabel(weightDelta),
      if (ordered.length < 2)
        AppStrings.growthConclusionFactTrendInsufficient
      else if (trend.trend == GrowthTrend.needsAttention)
        AppStrings.growthConclusionFactTrendAttention
      else if (worst.tone == StatusTone.good)
        AppStrings.growthConclusionFactTrendOk,
    ];

    if (worst.tone == StatusTone.alert) {
      return GrowthConclusion(
        tone: GrowthConclusionTone.alert,
        title: AppStrings.growthConclusionAlertTitle,
        body: '${worst.body} ${worst.action}.',
        facts: facts,
      );
    }

    if (trend.trend == GrowthTrend.needsAttention) {
      final body = switch (trend.reasonCode) {
        'weight_drop' => AppStrings.growthConclusionTrendWeightDrop,
        'haz_worsened' => AppStrings.growthConclusionTrendHazWorsened,
        _ => AppStrings.growthConclusionTrendGeneric,
      };
      return GrowthConclusion(
        tone: GrowthConclusionTone.watch,
        title: AppStrings.growthConclusionWatchTitle,
        body: body,
        facts: facts,
      );
    }

    if (worst.tone == StatusTone.watch) {
      return GrowthConclusion(
        tone: GrowthConclusionTone.watch,
        title: AppStrings.growthConclusionWatchTitle,
        body: '${worst.body} ${worst.action}.',
        facts: facts,
      );
    }

    if (ordered.length < 2) {
      return GrowthConclusion(
        tone: GrowthConclusionTone.insufficient,
        title: AppStrings.growthConclusionInsufficientTitle,
        body: AppStrings.growthConclusionInsufficientBody,
        facts: facts,
      );
    }

    return GrowthConclusion(
      tone: GrowthConclusionTone.good,
      title: AppStrings.growthConclusionGoodTitle,
      body: AppStrings.growthConclusionGoodBody,
      facts: facts,
    );
  }
}
