import 'package:cekgizi/features/meals/domain/services/dietary_diversity.dart';
import 'package:cekgizi/features/meals/domain/services/history_summary.dart';

/// Rekap 7 hari terakhir untuk layar Riwayat Makan.
///
/// Dihitung deterministik dari [HistorySummary] (log + aturan
/// `nutrition_rules.json`), tanpa data baru dan tanpa AI.
final class WeekRecap {
  const WeekRecap({
    required this.windowDays,
    required this.daysWithLogs,
    required this.evaluatedDays,
    required this.targetReachedDays,
    required this.animalProteinDays,
    required this.missingGroupCounts,
    required this.mostMissedGroup,
    required this.mostMissedDays,
  });

  final int windowDays;

  /// Hari yang punya minimal satu catatan pada jendela ini.
  final int daysWithLogs;

  /// Hari yang punya catatan DAN profil usia tersedia (dasar hitungan
  /// kelompok yang belum terisi).
  final int evaluatedDays;

  /// Hari dengan target keragaman tercapai.
  final int targetReachedDays;

  /// Hari dengan minimal satu sumber protein hewani.
  final int animalProteinDays;

  /// Jumlah hari (dari [evaluatedDays]) tiap kelompok pangan belum terisi.
  ///
  /// ASI tidak dimasukkan ke peta ini: rekap menyorot kelompok makanan yang
  /// bisa dilengkapi, bukan menghakimi pemberian ASI.
  final Map<String, int> missingGroupCounts;

  /// Kelompok pangan non-ASI yang paling sering belum terisi, atau null bila
  /// tidak ada catatan / semua kelompok makanan sudah terisi. Seri dipilih
  /// menurut urutan tetap [FoodGroup.allCodes] agar deterministik.
  final String? mostMissedGroup;

  /// Berapa hari [mostMissedGroup] belum terisi (0 bila null).
  final int mostMissedDays;

  bool get hasLogs => daysWithLogs > 0;
}

/// Penyusun [WeekRecap] dari ringkasan riwayat yang sudah ada.
abstract final class WeekRecapEvaluator {
  const WeekRecapEvaluator._();

  static const int defaultWindowDays = 7;

  static WeekRecap build(
    HistorySummary summary, {
    int windowDays = defaultWindowDays,
  }) {
    if (windowDays <= 0 || windowDays > summary.windowDays) {
      throw ArgumentError.value(
        windowDays,
        'windowDays',
        'harus 1 sampai ${summary.windowDays}',
      );
    }
    final days = summary.recent(windowDays);
    var daysWithLogs = 0;
    var evaluatedDays = 0;
    var targetReachedDays = 0;
    var animalProteinDays = 0;
    final missingCounts = <String, int>{};

    for (final day in days) {
      if (!day.hasLogs) continue;
      daysWithLogs++;
      if (day.targetReached) targetReachedDays++;
      if (day.animalProteinPresent) animalProteinDays++;

      final piring = day.piring;
      if (piring.profile == null) continue;
      evaluatedDays++;
      final counted = piring.countedGroups;
      for (final code in piring.targetCodes) {
        if (code == 'breast_milk' || counted.contains(code)) continue;
        missingCounts[code] = (missingCounts[code] ?? 0) + 1;
      }
    }

    String? mostMissed;
    var mostMissedDays = 0;
    for (final code in FoodGroup.allCodes) {
      if (code == 'breast_milk') continue;
      final count = missingCounts[code] ?? 0;
      if (count > mostMissedDays) {
        mostMissed = code;
        mostMissedDays = count;
      }
    }

    return WeekRecap(
      windowDays: windowDays,
      daysWithLogs: daysWithLogs,
      evaluatedDays: evaluatedDays,
      targetReachedDays: targetReachedDays,
      animalProteinDays: animalProteinDays,
      missingGroupCounts: Map.unmodifiable(missingCounts),
      mostMissedGroup: mostMissed,
      mostMissedDays: mostMissedDays,
    );
  }
}
