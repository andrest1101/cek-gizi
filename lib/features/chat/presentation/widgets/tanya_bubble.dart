import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/chat/presentation/widgets/tanya_ai_mark.dart';
import 'package:cekgizi/shared/widgets/press_scale.dart';

/// Pintu masuk Tanya Gizi: FAB bulat berisi logo AI saja.
///
/// Tanya bukan tab: tombol ini satu-satunya pintunya. Bentuk bulat dengan
/// maskot dipilih agar ringkas dan tidak menutupi konten; tooltip dan
/// Semantics "Buka Tanya Gizi" menjaga aksesibilitas tanpa teks visual.
class TanyaBubble extends StatelessWidget {
  const TanyaBubble({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return PressScale(
      scale: 0.94,
      haptic: true,
      child: FloatingActionButton(
        heroTag: null,
        tooltip: AppStrings.tanyaBubbleSemantics,
        shape: const CircleBorder(),
        onPressed: () => context.push('/tanya'),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        child: ClipOval(
          child: SizedBox.square(
            dimension: 56,
            child: Transform.scale(
              // PNG maskot memiliki ruang transparan di sekeliling artwork.
              // Zoom artwork, lalu crop di batas lingkaran FAB agar robot lebih
              // besar namun tetap menyisakan sedikit latar hijau di tepinya.
              scale: 1.2,
              child: const TanyaAiMark(size: 56, preserveColors: true),
            ),
          ),
        ),
      ),
    );
  }
}
