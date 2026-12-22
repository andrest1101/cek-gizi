import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:cekgizi/core/theme/app_motion.dart';

/// Gaya transisi halaman aplikasi.
enum AppPageTransitionStyle {
  /// Pergantian halaman akar (`go`): pudar + skala sangat tipis.
  fadeThrough,

  /// Halaman detail yang didorong (`push`): geser dari kanan + pudar.
  push,

  /// Kamera pemindai layar penuh: pudar + skala masuk halus.
  scan,
}

/// Bangun halaman GoRouter dengan transisi kustom yang mengikuti [AppMotion].
///
/// Durasi tetap dalam rentang PRD §7.4 (200–250ms, `easeOutCubic`). Saat
/// "kurangi animasi" aktif, durasi menjadi nol dan builder langsung
/// mengembalikan halaman tanpa efek gerak.
Page<void> appMotionPage({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
  AppPageTransitionStyle style = AppPageTransitionStyle.fadeThrough,
}) {
  final duration = AppMotion.of(context, AppMotion.normal);
  return CustomTransitionPage<void>(
    key: state.pageKey,
    name: state.name,
    arguments: state.extra,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (AppMotion.reduceMotionOf(context)) return child;
      final curved = animation.drive(CurveTween(curve: AppMotion.easeOutCubic));
      return switch (style) {
        AppPageTransitionStyle.fadeThrough => FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: curved.drive(Tween<double>(begin: 0.992, end: 1)),
            child: child,
          ),
        ),
        AppPageTransitionStyle.push => FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: curved.drive(
              Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero),
            ),
            child: child,
          ),
        ),
        AppPageTransitionStyle.scan => FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: curved.drive(Tween<double>(begin: 0.98, end: 1)),
            child: child,
          ),
        ),
      };
    },
    child: child,
  );
}
