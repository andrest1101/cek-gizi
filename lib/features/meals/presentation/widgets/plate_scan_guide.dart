import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:cekgizi/core/theme/app_motion.dart';
import 'package:cekgizi/core/theme/app_theme.dart';

/// Panduan bidik pemindai makanan (PRD §6.4): lingkaran piring yang bersih,
/// sudut bingkai kamera, dan garis pindai halus.
///
/// Sengaja tanpa bentuk makanan clip-art agar menyatu dengan preview kamera.
/// Murni `CustomPainter` dengan token tema; garis pindai ikut
/// [AppMotion.of] sehingga berhenti di tengah saat "kurangi animasi" aktif.
class PlateScanGuide extends StatefulWidget {
  const PlateScanGuide({super.key, this.size = 288});

  final double size;

  @override
  State<PlateScanGuide> createState() => _PlateScanGuideState();
}

class _PlateScanGuideState extends State<PlateScanGuide>
    with SingleTickerProviderStateMixin {
  static const _sweepDuration = Duration(milliseconds: 2400);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _sweepDuration,
  );
  bool _animating = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shouldAnimate =
        AppMotion.of(context, _sweepDuration) != Duration.zero;
    if (shouldAnimate == _animating) return;
    _animating = shouldAnimate;
    if (shouldAnimate) {
      _controller.repeat(reverse: true);
    } else {
      _controller.stop();
      _controller.value = 0.5;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final colors = AppTheme.colorsOf(context);
          final progress = _animating
              ? Curves.easeInOut.transform(_controller.value)
              : 0.5;
          return CustomPaint(
            size: Size.square(widget.size),
            painter: _PlateScanGuidePainter(
              progress: progress,
              line: colors.onPrimary,
              accent: colors.accent,
            ),
          );
        },
      ),
    );
  }
}

class _PlateScanGuidePainter extends CustomPainter {
  const _PlateScanGuidePainter({
    required this.progress,
    required this.line,
    required this.accent,
  });

  final double progress;
  final Color line;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final shortest = math.min(size.width, size.height);
    final unit = shortest / 288;
    final outer = shortest * 0.46;
    final plateRadius = shortest * 0.36;
    final innerRadius = plateRadius * 0.87;

    // ── Sudut bingkai kamera: empat lengkung bersih ─────────────────────
    final bracketPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = math.max(1.8, 3.2 * unit)
      ..color = line.withValues(alpha: 0.94);
    final bracket = outer * 0.24;
    for (final dx in const [-1, 1]) {
      for (final dy in const [-1, 1]) {
        final x = center.dx + dx * outer;
        final y = center.dy + dy * outer;
        final path = Path()
          ..moveTo(x - dx * bracket, y)
          ..lineTo(x, y)
          ..lineTo(x, y - dy * bracket);
        canvas.drawPath(path, bracketPaint);
      }
    }

    // ── Piring: bidang halus + dua cincin tipis ─────────────────────────
    canvas.drawCircle(
      center,
      plateRadius,
      Paint()..color = line.withValues(alpha: 0.06),
    );
    canvas.drawCircle(
      center,
      plateRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.6, 2.6 * unit)
        ..color = line.withValues(alpha: 0.92),
    );
    canvas.drawCircle(
      center,
      innerRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, 1.3 * unit)
        ..color = line.withValues(alpha: 0.36),
    );

    // ── Garis pindai: bergerak naik-turun di dalam bidang piring ────────
    final offsetY = (progress * 2 - 1) * plateRadius * 0.74;
    final chord = math.sqrt(
      math.max(0, innerRadius * innerRadius - offsetY * offsetY),
    );
    if (chord <= 0) return;
    final y = center.dy + offsetY;
    final core = math.max(2, 2.8 * unit);
    final halo = core * 3.6;

    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: innerRadius)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          center.dx - chord,
          y - halo / 2,
          center.dx + chord,
          y + halo / 2,
        ),
        Radius.circular(halo / 2),
      ),
      Paint()..color = accent.withValues(alpha: 0.2),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          center.dx - chord,
          y - core / 2,
          center.dx + chord,
          y + core / 2,
        ),
        Radius.circular(core / 2),
      ),
      Paint()..color = accent,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PlateScanGuidePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.line != line ||
      oldDelegate.accent != accent;
}
