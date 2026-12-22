import 'package:flutter/material.dart';

/// Durasi & kurva motion (PRD §7.4): 200-250ms easeOutCubic;
/// cincin Piring Hari Ini menyala bertahap 400ms. Hormati
/// `MediaQuery.disableAnimations` di call site (lihat [of]).
abstract final class AppMotion {
  const AppMotion._();

  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration ring = Duration(milliseconds: 400);

  /// Jeda antarbagian untuk masuk bertingkat; totalnya dibatasi
  /// [maxStaggerItems] agar daftar panjang tidak terasa lambat.
  static const Duration staggerStep = Duration(milliseconds: 40);
  static const int maxStaggerItems = 6;

  static const Curve easeOutCubic = Curves.easeOutCubic;
  static const Curve easeInOutCubic = Curves.easeInOutCubic;

  /// `true` bila pengguna meminta pengurangan animasi.
  static bool reduceMotionOf(BuildContext context) =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  /// Hormati pengaturan aksesibilitas "kurangi animasi": kembalikan
  /// [baseline] apa adanya, atau `Duration.zero` bila pengguna meminta.
  static Duration of(BuildContext context, Duration baseline) =>
      reduceMotionOf(context) ? Duration.zero : baseline;

  /// Jeda masuk untuk item ke-[index], dibatasi [maxStaggerItems].
  /// Saat "kurangi animasi" aktif, hasilnya selalu `Duration.zero`.
  static Duration staggerDelay(BuildContext context, int index) {
    if (reduceMotionOf(context)) return Duration.zero;
    final clamped = index < 0
        ? 0
        : (index >= maxStaggerItems ? maxStaggerItems - 1 : index);
    return staggerStep * clamped;
  }
}
