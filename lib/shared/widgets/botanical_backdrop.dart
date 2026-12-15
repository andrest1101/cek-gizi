import 'package:flutter/material.dart';

import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_theme.dart';

/// Komposisi editorial datar di belakang header Beranda.
class BotanicalBackdrop extends StatelessWidget {
  const BotanicalBackdrop({
    super.key,
    required this.child,
    this.showOrnaments = true,
  });

  final Widget child;
  final bool showOrnaments;

  @override
  Widget build(BuildContext context) {
    if (!showOrnaments) return child;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -34,
          right: -AppSpacing.screenPadding,
          width: 252,
          height: 240,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: CustomPaint(
                painter: _BotanicalPainter(
                  color: AppTheme.colorsOf(
                    context,
                  ).primary.withValues(alpha: 0.1),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 176,
          left: -20,
          width: 120,
          height: 140,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: CustomPaint(
                painter: _BotanicalPainter(
                  color: AppTheme.colorsOf(
                    context,
                  ).primary.withValues(alpha: 0.09),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 112,
          left: -AppSpacing.screenPadding,
          width: 128,
          height: 152,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: CustomPaint(
                painter: _BotanicalPainter(
                  color: AppTheme.colorsOf(
                    context,
                  ).accent.withValues(alpha: 0.13),
                  flipped: true,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 144,
          right: 174,
          width: 52,
          height: 52,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: CustomPaint(
                painter: _DoodlePainter(
                  color: AppTheme.colorsOf(
                    context,
                  ).primary.withValues(alpha: 0.2),
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _BotanicalPainter extends CustomPainter {
  const _BotanicalPainter({required this.color, this.flipped = false});

  final Color color;
  final bool flipped;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final stem = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.save();
    if (flipped) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final path = Path()
      ..moveTo(size.width * 0.18, size.height * 0.98)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.55,
        size.width * 0.84,
        size.height * 0.04,
      );
    canvas.drawPath(path, stem);
    _leaf(canvas, paint, Offset(size.width * 0.36, size.height * 0.72), -0.65);
    _leaf(canvas, paint, Offset(size.width * 0.54, size.height * 0.49), 0.48);
    _leaf(canvas, paint, Offset(size.width * 0.68, size.height * 0.28), -0.52);
    _leaf(canvas, paint, Offset(size.width * 0.82, size.height * 0.1), 0.55);
    canvas.restore();
  }

  void _leaf(Canvas canvas, Paint paint, Offset center, double rotation) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(17, -13, 28, 0)
      ..quadraticBezierTo(15, 13, 0, 0);
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BotanicalPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.flipped != flipped;
}

class _DoodlePainter extends CustomPainter {
  const _DoodlePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final heart = Path()
      ..moveTo(size.width * 0.5, size.height * 0.86)
      ..cubicTo(
        size.width * 0.34,
        size.height * 0.71,
        size.width * 0.1,
        size.height * 0.54,
        size.width * 0.18,
        size.height * 0.34,
      )
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.17,
        size.width * 0.43,
        size.height * 0.26,
        size.width * 0.5,
        size.height * 0.4,
      )
      ..cubicTo(
        size.width * 0.59,
        size.height * 0.24,
        size.width * 0.79,
        size.height * 0.18,
        size.width * 0.85,
        size.height * 0.36,
      )
      ..cubicTo(
        size.width * 0.92,
        size.height * 0.55,
        size.width * 0.66,
        size.height * 0.74,
        size.width * 0.5,
        size.height * 0.86,
      );
    canvas.drawPath(heart, paint);
  }

  @override
  bool shouldRepaint(_DoodlePainter oldDelegate) => oldDelegate.color != color;
}
