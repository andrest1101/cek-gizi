import 'package:flutter/material.dart';

import 'package:cekgizi/core/theme/app_motion.dart';
import 'package:cekgizi/shared/widgets/motion/fade_slide_in.dart';

/// Masuk bertingkat untuk item ke-[index] dalam satu kelompok/daftar.
///
/// Jeda dihitung lewat [AppMotion.staggerDelay] dan dibatasi
/// [AppMotion.maxStaggerItems] agar daftar panjang tetap responsif. Setelah
/// animasi selesai, rebuild biasa tidak memutar ulang animasi.
class StaggeredReveal extends StatelessWidget {
  const StaggeredReveal({
    super.key,
    required this.index,
    required this.child,
    this.duration = AppMotion.normal,
    this.offset = const Offset(0, 12),
    this.curve = AppMotion.easeOutCubic,
  });

  final int index;
  final Widget child;
  final Duration duration;
  final Offset offset;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    return FadeSlideIn(
      duration: duration,
      delay: AppMotion.staggerDelay(context, index),
      offset: offset,
      curve: curve,
      child: child,
    );
  }
}
