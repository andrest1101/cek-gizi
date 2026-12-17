import 'package:flutter/material.dart';

import 'package:cekgizi/core/theme/app_theme.dart';

/// Mark AI Tanya Gizi - maskot resmi CekGizi AI.
///
/// Aset maskot berwarna dengan latar transparan. Secara default mark di-tint
/// mengikuti `colors.primary`; untuk penggunaan identitas penuh (seperti FAB)
/// [preserveColors] menampilkan artwork aset apa adanya.
class TanyaAiMark extends StatelessWidget {
  const TanyaAiMark({
    super.key,
    this.size = 22,
    this.color,
    this.preserveColors = false,
  });

  static const String assetPath = 'assets/images/Maskot_logo_Ai_Cek-Gizi.png';

  final double size;

  /// Warna tint opsional; default `colors.primary`.
  final Color? color;

  /// Tampilkan warna asli aset, bukan tint satu warna.
  final bool preserveColors;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final tint = color ?? colors.primary;
    return Image.asset(
      assetPath,
      width: size,
      height: size,
      color: preserveColors ? null : tint,
      colorBlendMode: preserveColors ? null : BlendMode.srcIn,
      filterQuality: FilterQuality.high,
      // Label peran diumumkan oleh induk (mis. kotak header).
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) => Icon(
        Icons.spa_rounded,
        size: size,
        color: preserveColors ? (color ?? colors.primary) : tint,
      ),
    );
  }
}
