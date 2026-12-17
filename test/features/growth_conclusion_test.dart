import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/features/growth/domain/entities/growth_measurement.dart';
import 'package:cekgizi/features/growth/presentation/growth_conclusion.dart';

import '../fakes.dart';

void main() {
  GrowthConclusion conclusionOf(List<GrowthMeasurement> measurements) {
    return GrowthConclusion.from(measurements)!;
  }

  test('tanpa pengukuran tidak ada kesimpulan', () {
    expect(GrowthConclusion.from(const []), isNull);
  });

  test('satu ukuran normal: belum cukup data', () {
    final conclusion = conclusionOf([
      fakeMeasurement(
        id: 'm1',
        childId: 'c1',
        measuredOn: DateTime(2026, 9, 1),
      ),
    ]);

    expect(conclusion.tone, GrowthConclusionTone.insufficient);
    expect(conclusion.title, AppStrings.growthConclusionInsufficientTitle);
    expect(conclusion.body, AppStrings.growthConclusionInsufficientBody);
    expect(
      conclusion.facts,
      contains(AppStrings.growthConclusionFactTrendInsufficient),
    );
    expect(
      conclusion.facts,
      contains(AppStrings.growthConclusionFactsNormal(3, 3)),
    );
  });

  test('dua ukuran normal dengan berat naik: tumbuh baik', () {
    final conclusion = conclusionOf([
      fakeMeasurement(
        id: 'm1',
        childId: 'c1',
        measuredOn: DateTime(2026, 9, 1),
        weightKg: 7.6,
      ),
      fakeMeasurement(
        id: 'm2',
        childId: 'c1',
        measuredOn: DateTime(2026, 10, 1),
        weightKg: 8.2,
      ),
    ]);

    expect(conclusion.tone, GrowthConclusionTone.good);
    expect(conclusion.title, AppStrings.growthConclusionGoodTitle);
    expect(conclusion.body, AppStrings.growthConclusionGoodBody);
    expect(
      conclusion.facts,
      contains(AppStrings.growthConclusionFactTrendOk),
    );
    expect(conclusion.facts.any((f) => f.contains('+0,6 kg')), isTrue);
  });

  test('berat turun: perlu perhatian dengan alasan berat turun', () {
    final conclusion = conclusionOf([
      fakeMeasurement(
        id: 'm1',
        childId: 'c1',
        measuredOn: DateTime(2026, 9, 1),
        weightKg: 8.4,
      ),
      fakeMeasurement(
        id: 'm2',
        childId: 'c1',
        measuredOn: DateTime(2026, 10, 1),
        weightKg: 8.0,
      ),
    ]);

    expect(conclusion.tone, GrowthConclusionTone.watch);
    expect(conclusion.title, AppStrings.growthConclusionWatchTitle);
    expect(conclusion.body, AppStrings.growthConclusionTrendWeightDrop);
    expect(
      conclusion.facts,
      contains(AppStrings.growthConclusionFactTrendAttention),
    );
  });

  test('kategori tinggi menurut usia menurun: perlu perhatian', () {
    final conclusion = conclusionOf([
      fakeMeasurement(
        id: 'm1',
        childId: 'c1',
        measuredOn: DateTime(2026, 9, 1),
        weightKg: 8.0,
        haz: 'normal',
      ),
      fakeMeasurement(
        id: 'm2',
        childId: 'c1',
        measuredOn: DateTime(2026, 10, 1),
        weightKg: 8.2,
        haz: 'short',
      ),
    ]);

    expect(conclusion.tone, GrowthConclusionTone.watch);
    expect(conclusion.body, AppStrings.growthConclusionTrendHazWorsened);
  });

  test('status perlu perhatian pada ukuran terakhir', () {
    final conclusion = conclusionOf([
      fakeMeasurement(
        id: 'm1',
        childId: 'c1',
        measuredOn: DateTime(2026, 9, 1),
        weightKg: 7.6,
      ),
      fakeMeasurement(
        id: 'm2',
        childId: 'c1',
        measuredOn: DateTime(2026, 10, 1),
        weightKg: 8.2,
        waz: 'low',
      ),
    ]);

    expect(conclusion.tone, GrowthConclusionTone.watch);
    expect(conclusion.title, AppStrings.growthConclusionWatchTitle);
    expect(conclusion.facts, contains(AppStrings.growthConclusionFactsNormal(2, 3)));
  });

  test('status di luar rentang (null) tidak diklasifikasi, perlu perhatian', () {
    final conclusion = conclusionOf([
      fakeMeasurement(
        id: 'm1',
        childId: 'c1',
        measuredOn: DateTime(2026, 10, 1),
        whz: null,
      ),
    ]);

    expect(conclusion.tone, GrowthConclusionTone.watch);
    expect(conclusion.title, AppStrings.growthConclusionWatchTitle);
    expect(conclusion.facts, contains(AppStrings.growthConclusionFactsNormal(2, 3)));
  });

  test('status perlu diperiksa mengalahkan tren dan perhatian', () {
    final conclusion = conclusionOf([
      fakeMeasurement(
        id: 'm1',
        childId: 'c1',
        measuredOn: DateTime(2026, 9, 1),
        weightKg: 8.4,
        haz: 'short',
      ),
      fakeMeasurement(
        id: 'm2',
        childId: 'c1',
        measuredOn: DateTime(2026, 10, 1),
        weightKg: 8.0,
        haz: 'very_short',
        waz: 'very_low',
      ),
    ]);

    expect(conclusion.tone, GrowthConclusionTone.alert);
    expect(conclusion.title, AppStrings.growthConclusionAlertTitle);
  });
}
