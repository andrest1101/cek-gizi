import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:cekgizi/core/theme/app_motion.dart';

/// Pulsa satu kali (skala [scale] lalu kembali 1) saat [trigger] berubah.
///
/// Dipakai untuk menandai pencapaian/status yang baru berubah tanpa animasi
/// berulang. Pulsa tidak dijalankan saat mount pertama; saat "kurangi
/// animasi" aktif, anak ditampilkan apa adanya.
class PulseOnce extends StatefulWidget {
  const PulseOnce({
    super.key,
    required this.trigger,
    required this.child,
    this.scale = 1.05,
    this.duration = AppMotion.normal,
    this.curve = AppMotion.easeOutCubic,
  });

  final Object? trigger;
  final Widget child;
  final double scale;
  final Duration duration;
  final Curve curve;

  @override
  State<PulseOnce> createState() => _PulseOnceState();
}

class _PulseOnceState extends State<PulseOnce>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduceMotionOf(context) && _controller.isAnimating) {
      _controller.value = 0;
    }
  }

  @override
  void didUpdateWidget(covariant PulseOnce oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger) _pulse();
  }

  void _pulse() {
    final effectiveDuration = AppMotion.of(context, widget.duration);
    if (effectiveDuration == Duration.zero) {
      _controller.value = 0;
      return;
    }
    _controller
      ..duration = effectiveDuration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduceMotionOf(context)) return widget.child;

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final wave = math.sin(
          math.pi * widget.curve.transform(_controller.value),
        );
        final currentScale = 1 + (widget.scale - 1) * wave;
        return Transform.scale(scale: currentScale, child: child);
      },
    );
  }
}
