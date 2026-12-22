import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/features/growth/domain/entities/anthropometry_index.dart';
import 'package:cekgizi/features/growth/domain/entities/sex.dart';
import 'package:cekgizi/features/growth/presentation/chart/chart_window.dart';
import 'package:cekgizi/features/growth/presentation/chart/sd_series.dart';

import '../../fakes.dart';

void main() {
  const tables = FakeAnthropometryTables();

  SdSeries fullFor(AnthropometryIndex index, {bool useTbTable = false}) =>
      SdSeriesBuilder.build(
        index: index,
        sex: Sex.male,
        useTbTable: useTbTable,
        tables: tables,
      );

  group('ChartWindow.fit PB/U–BB/U', () {
    test('jendela mengikuti data, kurva dipotong, ujung sejajar interval', () {
      final full = fullFor(AnthropometryIndex.haz);
      final points = [
        fakeMeasurement(
          id: 'm1',
          childId: 'c1',
          ageMonths: 30,
          lengthHeightCm: 88,
        ),
        fakeMeasurement(
          id: 'm2',
          childId: 'c1',
          ageMonths: 36,
          lengthHeightCm: 92,
        ),
        fakeMeasurement(
          id: 'm3',
          childId: 'c1',
          ageMonths: 42,
          lengthHeightCm: 96,
        ),
      ];

      final fitted = ChartWindow.fit(
        full: full,
        measurements: points,
        index: AnthropometryIndex.haz,
      );

      expect(fitted.minX, lessThan(30));
      expect(fitted.maxX, greaterThan(42));
      expect(fitted.minX, greaterThanOrEqualTo(full.minX));
      expect(fitted.maxX, lessThanOrEqualTo(full.maxX));
      expect(fitted.minX % fitted.xInterval, 0);
      expect(fitted.maxX % fitted.xInterval, 0);
      expect(fitted.median.first.x, fitted.minX);
      expect(fitted.median.last.x, fitted.maxX);
      for (final curve in [fitted.neg3, fitted.neg2, fitted.upper, fitted.median]) {
        expect(
          curve.every((p) => p.x >= fitted.minX && p.x <= fitted.maxX),
          isTrue,
        );
      }
      expect(fitted.upperIsPos3, isTrue);
      // Batas Y ikut melebar untuk titik anak di atas pita (nilai terkoreksi).
      expect(
        fitted.maxY,
        greaterThanOrEqualTo(points.last.chartY(AnthropometryIndex.haz)),
      );
      expect(
        fitted.minY,
        lessThanOrEqualTo(points.first.chartY(AnthropometryIndex.haz)),
      );
    });

    test('satu titik → jendela minimum 12 bulan dan dijepit 0..60', () {
      final full = fullFor(AnthropometryIndex.haz);

      final fitted = ChartWindow.fit(
        full: full,
        measurements: [
          fakeMeasurement(
            id: 'm1',
            childId: 'c1',
            ageMonths: 11,
            lengthHeightCm: 72,
          ),
        ],
        index: AnthropometryIndex.haz,
      );
      expect(fitted.minX, lessThan(11));
      expect(fitted.maxX, greaterThan(11));
      expect(fitted.maxX - fitted.minX, greaterThanOrEqualTo(12));
      expect(fitted.minX % fitted.xInterval, 0);
      expect(fitted.maxX % fitted.xInterval, 0);

      final atZero = ChartWindow.fit(
        full: full,
        measurements: [
          fakeMeasurement(
            id: 'm2',
            childId: 'c1',
            ageMonths: 0,
            lengthHeightCm: 50,
          ),
        ],
        index: AnthropometryIndex.haz,
      );
      expect(atZero.minX, 0);
      expect(atZero.maxX, greaterThanOrEqualTo(12));

      final atEnd = ChartWindow.fit(
        full: full,
        measurements: [
          fakeMeasurement(
            id: 'm3',
            childId: 'c1',
            ageMonths: 60,
            lengthHeightCm: 105,
          ),
        ],
        index: AnthropometryIndex.haz,
      );
      expect(atEnd.maxX, 60);
      expect(atEnd.minX, lessThanOrEqualTo(48));
    });

    test('titik di bawah pita memperluas batas Y', () {
      final full = fullFor(AnthropometryIndex.waz);
      final points = [
        fakeMeasurement(
          id: 'm1',
          childId: 'c1',
          ageMonths: 11,
          weightKg: 1.2,
        ),
        fakeMeasurement(
          id: 'm2',
          childId: 'c1',
          ageMonths: 12,
          weightKg: 1.3,
        ),
      ];

      final fitted = ChartWindow.fit(
        full: full,
        measurements: points,
        index: AnthropometryIndex.waz,
      );

      // Neg3 tabel uji = 2 → batas normal 1; titik 1,2 memaksa turun ke 0,7.
      expect(fitted.minY, closeTo(0.7, 1e-9));
      expect(fitted.upperIsPos3, isFalse);
      expect(fitted.outerUpper, isNotEmpty);
    });

    test('data kosong mengembalikan seri penuh', () {
      final full = fullFor(AnthropometryIndex.haz);
      final fitted = ChartWindow.fit(
        full: full,
        measurements: const [],
        index: AnthropometryIndex.haz,
      );
      expect(fitted.minX, full.minX);
      expect(fitted.maxX, full.maxX);
    });
  });

  group('ChartWindow.fit BB/PB–BB/TB', () {
    test('jendela mengikuti cm anak dan interval membagi habis 45..110', () {
      final full = fullFor(AnthropometryIndex.whz);
      final points = [
        fakeMeasurement(
          id: 'm1',
          childId: 'c1',
          ageMonths: 30,
          lengthHeightCm: 88,
          weightKg: 12,
        ),
        fakeMeasurement(
          id: 'm2',
          childId: 'c1',
          ageMonths: 30,
          lengthHeightCm: 90,
          weightKg: 12.6,
        ),
        fakeMeasurement(
          id: 'm3',
          childId: 'c1',
          ageMonths: 30,
          lengthHeightCm: 92,
          weightKg: 13.1,
        ),
      ];

      final fitted = ChartWindow.fit(
        full: full,
        measurements: points,
        index: AnthropometryIndex.whz,
      );

      expect(fitted.minX, lessThan(88));
      expect(fitted.maxX, greaterThan(92));
      expect(fitted.minX, greaterThanOrEqualTo(45));
      expect(fitted.maxX, lessThanOrEqualTo(110));
      expect(fitted.minX % fitted.xInterval, 0);
      expect(fitted.maxX % fitted.xInterval, 0);
      expect(fitted.median.first.x, fitted.minX);
      expect(fitted.median.last.x, fitted.maxX);
    });
  });
}
