import 'package:flutter/material.dart';

import 'package:cekgizi/core/theme/app_layout.dart';

/// Membatasi lebar konten dan memusatkannya di layar lebar.
///
/// Di ponsel tidak mengubah apa pun (lebar layar < [maxWidth]). Di tablet atau
/// landscape, daftar/formulir tidak lagi melebar dari tepi ke tepi.
///
/// Sengaja memakai padding horizontal, bukan `Center`/`Align`: `Align` ikut
/// melebar setinggi constraints induk, yang membuat bilah navigasi setinggi
/// layar. Padding hanya menambah ruang horizontal dan tinggi mengikuti anak.
class ContentFrame extends StatelessWidget {
  const ContentFrame({
    super.key,
    required this.child,
    this.maxWidth = AppLayout.contentMaxWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final excess = constraints.maxWidth - maxWidth;
        final inset = excess > 0 ? excess / 2 : 0.0;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: inset),
          child: child,
        );
      },
    );
  }
}
