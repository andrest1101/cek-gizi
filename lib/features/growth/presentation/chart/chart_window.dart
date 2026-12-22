import 'dart:math' as math;

import 'package:cekgizi/features/growth/domain/entities/anthropometry_index.dart';
import 'package:cekgizi/features/growth/domain/entities/growth_measurement.dart';
import 'package:cekgizi/features/growth/presentation/chart/sd_series.dart';

/// Jendela tampilan grafik yang mengikuti rentang data anak.
///
/// Tanpa ini, grafik selalu memakai seluruh tabel rujukan (0–60 bulan atau
/// 45–110 cm) sehingga garis anak menumpuk di satu sisi. Jendela dihitung
/// dari titik yang ditampilkan, dibulatkan ke kelipatan interval sumbu X
/// agar label sumbu tidak bertambah nilai ujung yang berdempetan, lalu
/// kurva SD dipotong ke jendela tersebut. Batas Y ikut menyertakan titik anak
/// supaya ukuran di luar pita tidak pernah terpotong.
abstract final class ChartWindow {
  const ChartWindow._();

  /// Lebar minimum jendela (bulan untuk PB/U–BB/U, cm untuk BB/PB–BB/TB).
  static const double _defaultMinSpan = 12;

  static SdSeries fit({
    required SdSeries full,
    required List<GrowthMeasurement> measurements,
    required AnthropometryIndex index,
  }) {
    if (measurements.isEmpty) return full;

    final isWhz = index == AnthropometryIndex.whz;
    final xs = [for (final m in measurements) m.chartX(index)];
    final ys = [for (final m in measurements) m.chartY(index)];
    final dataMinX = xs.reduce(math.min);
    final dataMaxX = xs.reduce(math.max);
    const minSpan = _defaultMinSpan;

    double left;
    double right;
    if (dataMaxX - dataMinX < minSpan) {
      final center = (dataMinX + dataMaxX) / 2;
      left = center - minSpan / 2;
      right = center + minSpan / 2;
    } else {
      final span = dataMaxX - dataMinX;
      // Sisi kanan sedikit lebih lega: tempat label SD di tepi kanan grafik.
      left = dataMinX - (span * 0.06).clamp(1.0, 6.0);
      right = dataMaxX + (span * 0.14).clamp(2.0, 6.0);
    }

    if (left < full.minX) {
      right += full.minX - left;
      left = full.minX;
    }
    if (right > full.maxX) {
      left -= right - full.maxX;
      right = full.maxX;
    }
    if (left < full.minX) left = full.minX;
    if (right > full.maxX) right = full.maxX;

    final interval = _xInterval(isWhz: isWhz, span: right - left);
    left = (left / interval).floorToDouble() * interval;
    right = (right / interval).ceilToDouble() * interval;
    if (left < full.minX) left = full.minX;
    if (right > full.maxX) right = full.maxX;
    if (right <= left) {
      left = full.minX;
      right = full.maxX;
    }

    final neg3 = _clip(full.neg3, left, right);
    final neg2 = _clip(full.neg2, left, right);
    final upper = _clip(full.upper, left, right);
    final outerUpper = _clip(full.outerUpper, left, right);
    final median = _clip(full.median, left, right);
    if (neg3.isEmpty || neg2.isEmpty || upper.isEmpty || median.isEmpty) {
      // Jendela jatuh di luar titik tabel (seharusnya tidak terjadi karena
      // sudah di-clamp) - lebih aman kembali ke seri penuh daripada kosong.
      return full;
    }

    var curveMinY = double.infinity;
    var curveMaxY = double.negativeInfinity;
    for (final points in [neg3, neg2, upper, outerUpper, median]) {
      for (final point in points) {
        if (point.y < curveMinY) curveMinY = point.y;
        if (point.y > curveMaxY) curveMaxY = point.y;
      }
    }
    var minY = curveMinY - 1;
    var maxY = curveMaxY + 1;
    for (final y in ys) {
      if (y - 0.5 < minY) minY = y - 0.5;
      if (y + 0.5 > maxY) maxY = y + 0.5;
    }

    return SdSeries(
      neg3: neg3,
      neg2: neg2,
      upper: upper,
      outerUpper: outerUpper,
      median: median,
      minX: left,
      maxX: right,
      minY: minY,
      maxY: maxY,
      xInterval: interval,
      upperIsPos3: full.upperIsPos3,
    );
  }

  static List<SdPoint> _clip(List<SdPoint> points, double minX, double maxX) {
    const epsilon = 1e-9;
    return [
      for (final point in points)
        if (point.x >= minX - epsilon && point.x <= maxX + epsilon) point,
    ];
  }

  /// Interval label sumbu X: dipilih agar jumlah label ±5–7 dan selalu
  /// membagi habis batas tabel (0/60 bulan; 45/110 cm).
  static double _xInterval({required bool isWhz, required double span}) {
    final candidates = isWhz
        ? const [5.0, 10.0]
        : const [1.0, 2.0, 3.0, 6.0, 12.0];
    for (final candidate in candidates) {
      if (span / candidate <= 6) return candidate;
    }
    return candidates.last;
  }
}
