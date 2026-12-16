import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/children/domain/entities/child_profile.dart';
import 'package:cekgizi/features/children/presentation/providers/child_photo_providers.dart';

/// Foto bayi cutout lokal sebagai aksen hero; profil foto lokal tetap privat.
class HeroPortrait extends ConsumerWidget {
  const HeroPortrait({super.key, required this.child});

  final ChildProfile child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = ref.watch(childPhotoPathProvider(child.id)).value;
    // Dekoratif murni: jangan dibacakan pembaca layar.
    return ExcludeSemantics(
      child: Container(
        width: 224,
        height: 236,
        decoration: const BoxDecoration(),
        child: path == null
            ? Image.asset(
                'assets/images/hero_child.webp',
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                excludeFromSemantics: true,
                errorBuilder: (context, error, stackTrace) => const SizedBox(),
              )
            : Image.file(
                File(path),
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  'assets/images/hero_child.webp',
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomCenter,
                  excludeFromSemantics: true,
                  errorBuilder: (context, assetError, assetStack) =>
                      const SizedBox(),
                ),
              ),
      ),
    );
  }
}

/// Aksen hijau lembut di belakang cutout, mengikuti blob pastel pada
/// referensi: satu lingkaran besar dan satu oval tipis.
///
/// Sengaja tanpa titik aksen kecil: posisinya pernah masuk ke area pill
/// identitas anak sehingga menutupi nama. Semuanya dekoratif dan tidak
/// pernah menjadi satu-satunya penanda status.
class HomePortraitAccent extends StatelessWidget {
  const HomePortraitAccent({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final blob = colors.primaryContainer.withValues(
      alpha: isDark ? 0.55 : 0.34,
    );
    final oval = colors.primaryContainer.withValues(
      alpha: isDark ? 0.38 : 0.18,
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: 236,
        height: 252,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: const Offset(-6, -10),
              child: DecoratedBox(
                decoration: BoxDecoration(color: blob, shape: BoxShape.circle),
                child: const SizedBox.square(dimension: 236),
              ),
            ),
            Positioned(
              top: 4,
              right: -6,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: oval,
                  borderRadius: BorderRadius.circular(60),
                ),
                child: const SizedBox(width: 86, height: 112),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
