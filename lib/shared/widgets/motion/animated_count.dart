import 'package:flutter/material.dart';

import 'package:cekgizi/core/theme/app_motion.dart';

/// Angka yang menghitung naik/turun halus menuju [value].
///
/// Nilai tetap deterministik dari domain; widget ini hanya meng-animasikan
/// tampilan. Pembaca layar selalu mendapat label nilai akhir lewat
/// [Semantics] agar tidak mengejar angka antara. Saat "kurangi animasi" aktif,
/// nilai akhir langsung tampil.
class AnimatedCount extends StatelessWidget {
  const AnimatedCount({
    super.key,
    required this.value,
    required this.format,
    this.from = 0,
    this.style,
    this.semanticsLabel,
    this.duration = AppMotion.normal,
    this.curve = AppMotion.easeOutCubic,
  });

  final num value;
  final num from;
  final String Function(num value) format;
  final TextStyle? style;
  final String? semanticsLabel;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final finalLabel = semanticsLabel ?? format(value);
    final effectiveDuration = AppMotion.of(context, duration);
    if (effectiveDuration == Duration.zero) {
      return Semantics(
        label: finalLabel,
        excludeSemantics: true,
        child: Text(format(value), style: style),
      );
    }

    return Semantics(
      label: finalLabel,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: from.toDouble(), end: value.toDouble()),
        duration: effectiveDuration,
        curve: curve,
        builder: (context, animated, _) => Text(format(animated), style: style),
      ),
    );
  }
}
