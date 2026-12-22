import 'package:flutter/material.dart';

import 'package:cekgizi/core/theme/app_motion.dart';

/// Masuk halus satu blok: opacity 0→1 dan geser [offset]→0.
///
/// Dipakai sekali saat blok pertama muncul (tidak mengulang saat rebuild
/// biasa). Selalu lewat [AppMotion.of] sehingga "kurangi animasi" langsung
/// menampilkan keadaan akhir tanpa membungkus layout dengan efek.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.duration = AppMotion.normal,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 12),
    this.curve = AppMotion.easeOutCubic,
  });

  final Widget child;
  final Duration duration;
  final Duration delay;
  final Offset offset;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final effectiveDuration = AppMotion.of(context, duration);
    if (effectiveDuration == Duration.zero) return child;

    final total = effectiveDuration + delay;
    final delayFraction = delay.inMicroseconds / total.inMicroseconds;
    final effectiveCurve = delayFraction <= 0
        ? curve
        : Interval(delayFraction, 1, curve: curve);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: total,
      curve: effectiveCurve,
      builder: (context, value, child) {
        final t = value.clamp(0.0, 1.0);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(offset.dx * (1 - t), offset.dy * (1 - t)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
