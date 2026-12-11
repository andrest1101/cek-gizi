import 'package:flutter/material.dart';

import 'package:cekgizi/core/theme/app_theme.dart';

/// Logo Google resmi dari `assets/images/google_logo.png`.
///
/// Dipakai di tombol Masuk/Tautkan Google agar bentuk dan warnanya sama
/// dengan yang dikenali pengguna. Dekoratif: label tombol di sebelahnya
/// sudah membawa makna untuk pembaca layar.
class GoogleLogo extends StatelessWidget {
  const GoogleLogo({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final decodeWidth = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return ExcludeSemantics(
      child: Image.asset(
        'assets/images/google_logo.png',
        width: size,
        height: size,
        cacheWidth: decodeWidth > 0 ? decodeWidth : null,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) =>
            Icon(Icons.g_mobiledata_rounded, size: size, color: colors.primary),
      ),
    );
  }
}
