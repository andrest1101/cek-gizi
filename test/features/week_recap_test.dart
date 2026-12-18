import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/features/meals/domain/entities/food_log.dart';
import 'package:cekgizi/features/meals/domain/services/dietary_diversity.dart';
import 'package:cekgizi/features/meals/domain/services/history_summary.dart';
import 'package:cekgizi/features/meals/domain/services/week_recap.dart';

const _mpasi = DiversityProfile(
  minAgeMonths: 6,
  maxAgeMonths: 23,
  targetGroups: 5,
  countWithoutBreastMilk: false,
);

const _balita = DiversityProfile(
  minAgeMonths: 24,
  maxAgeMonths: 59,
  targetGroups: 5,
  countWithoutBreastMilk: true,
);

FoodLog _log({
  required DateTime at,
  required List<String> groups,
  String id = 'log',
}) {
  return FoodLog(
    id: id,
    childId: 'child-1',
    eatenAt: at,
    mealType: MealType.lunch,
    source: FoodLogSource.manual,
    items: [
      for (final group in groups) FoodLogItem(name: group, groups: [group]),
    ],
    groups: groups,
  );
}

HistorySummary _summary(
  List<FoodLog> logs, {
  required int Function(DateTime day) ageMonthsAt,
}) {
  return HistoryEvaluator.build(
    logs: logs,
    today: DateTime(2026, 11, 13, 10),
    ageMonthsAt: ageMonthsAt,
    profiles: const [_mpasi, _balita],
  );
}

void main() {
  group('WeekRecapEvaluator', () {
    test('tanpa catatan: hasLogs false dan tidak ada kelompok', () {
      final summary = _summary(const [], ageMonthsAt: (_) => 12);
      final recap = WeekRecapEvaluator.build(summary, windowDays: 7);

      expect(recap.hasLogs, isFalse);
      expect(recap.daysWithLogs, 0);
      expect(recap.evaluatedDays, 0);
      expect(recap.targetReachedDays, 0);
      expect(recap.animalProteinDays, 0);
      expect(recap.mostMissedGroup, isNull);
      expect(recap.mostMissedDays, 0);
      expect(recap.missingGroupCounts, isEmpty);
    });

    test('rekap 7 hari: hari tercatat, target tercapai, protein hewani, '
        'kelompok paling sering belum terisi', () {
      final summary = _summary(
        [
          _log(
            id: 'today',
            at: DateTime(2026, 11, 13, 8),
            groups: const ['eggs'],
          ),
          _log(
            id: 'yesterday',
            at: DateTime(2026, 11, 12, 8),
            groups: const [
              'grains_tubers',
              'legumes_nuts',
              'dairy',
              'flesh',
              'eggs',
            ],
          ),
          // Hari 8 hari lalu ada catatan tapi di luar jendela 7 hari.
          _log(
            id: 'too-old',
            at: DateTime(2026, 11, 5, 8),
            groups: const ['grains_tubers'],
          ),
        ],
        ageMonthsAt: (_) => 12,
      );
      final recap = WeekRecapEvaluator.build(summary, windowDays: 7);

      expect(recap.windowDays, 7);
      expect(recap.daysWithLogs, 2);
      expect(recap.evaluatedDays, 2);
      expect(recap.targetReachedDays, 1);
      expect(recap.animalProteinDays, 2);
      // Hari ini hanya memiliki eggs; hari kemarin tercapai target.
      // vit_a_fruit_veg belum tercatat di kedua hari -> tertinggi.
      expect(recap.mostMissedGroup, 'vit_a_fruit_veg');
      expect(recap.mostMissedDays, 2);
      expect(recap.missingGroupCounts['vit_a_fruit_veg'], 2);
      expect(recap.missingGroupCounts.containsKey('breast_milk'), isFalse);
    });

    test('windowDays harus 1 sampai summary.windowDays', () {
      final summary = _summary(const [], ageMonthsAt: (_) => 12);
      expect(
        () => WeekRecapEvaluator.build(summary, windowDays: 0),
        throwsArgumentError,
      );
      expect(
        () => WeekRecapEvaluator.build(summary, windowDays: 31),
        throwsArgumentError,
      );
    });

    test('usia < 6 bulan: hari tercatat tapi tidak dievaluasi target', () {
      final summary = _summary(
        [
          _log(
            id: 'today',
            at: DateTime(2026, 11, 13, 8),
            groups: const ['grains_tubers'],
          ),
        ],
        ageMonthsAt: (_) => 4,
      );
      final recap = WeekRecapEvaluator.build(summary, windowDays: 7);

      expect(recap.daysWithLogs, 1);
      expect(recap.evaluatedDays, 0);
      expect(recap.targetReachedDays, 0);
      expect(recap.animalProteinDays, 0);
      expect(recap.mostMissedGroup, isNull);
      expect(recap.missingGroupCounts, isEmpty);
    });

    test('profil 24-59 bulan: ASI tidak dihitung di missing', () {
      final summary = _summary(
        [
          _log(
            id: 'today',
            at: DateTime(2026, 11, 13, 8),
            groups: const ['breast_milk', 'eggs'],
          ),
        ],
        ageMonthsAt: (_) => 30,
      );
      final recap = WeekRecapEvaluator.build(summary, windowDays: 7);

      expect(recap.evaluatedDays, 1);
      expect(recap.missingGroupCounts.containsKey('breast_milk'), isFalse);
      expect(recap.mostMissedGroup, 'grains_tubers');
      expect(recap.mostMissedDays, 1);
    });
  });
}
