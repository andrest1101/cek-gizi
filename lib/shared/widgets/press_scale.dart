import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:cekgizi/core/theme/app_motion.dart';

/// Umpan balik tekan halus untuk tombol aksi utama.
///
/// Memakai [Listener] (bukan GestureDetector) agar tidak merebut gesture tombol
/// di dalamnya. Durasi mengikuti [AppMotion] dan otomatis nol bila pengguna
/// meminta pengurangan animasi. [haptic] opsional memberi getaran pilih ringan
/// saat ditekan untuk aksi utama/kartu.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.scale = 0.98,
    this.haptic = false,
  });

  final Widget child;
  final double scale;
  final bool haptic;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    if (mounted) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? widget.scale : 1,
      duration: AppMotion.of(context, AppMotion.fast),
      curve: AppMotion.easeOutCubic,
      child: Listener(
        onPointerDown: (_) {
          if (widget.haptic) HapticFeedback.selectionClick();
          _setPressed(true);
        },
        onPointerUp: (_) => _setPressed(false),
        onPointerCancel: (_) => _setPressed(false),
        child: widget.child,
      ),
    );
  }
}
