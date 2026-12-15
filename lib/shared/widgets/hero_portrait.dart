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
    return Semantics(
      label: 'Potret anak dekoratif pada Beranda',
      image: true,
      excludeSemantics: true,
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
/// referensi: satu lingkaran besar, satu oval tipis, dan dua titik kecil.
/// Semuanya dekoratif dan tidak pernah menjadi satu-satunya penanda status.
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
            Positioned(
              top: 24,
              left: 8,
              child: _AccentDot(
                color: colors.accent.withValues(alpha: 0.7),
                size: 11,
              ),
            ),
            Positioned(
              bottom: 36,
              left: 20,
              child: _AccentDot(
                color: colors.primary.withValues(alpha: 0.28),
                size: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccentDot extends StatelessWidget {
  const _AccentDot({required this.color, this.size = 18});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: SizedBox(width: size, height: size),
  );
}
