import 'package:flutter/material.dart';

import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/children/domain/entities/child_profile.dart';
import 'package:cekgizi/features/growth/domain/entities/sex.dart';

/// Foto anak cutout statis sebagai aksen hero Beranda.
///
/// Aset dipilih dari jenis kelamin anak (bukan foto unggahan pengguna) agar
/// komposisi hero selalu konsisten. Foto profil lokal tetap dipakai di pill
/// identitas, daftar anak, dan Akun.
class HeroPortrait extends StatelessWidget {
  const HeroPortrait({super.key, required this.child});

  final ChildProfile child;

  static const String boyAsset = 'assets/images/foto_anak_laki_laki.png';
  static const String girlAsset = 'assets/images/foto_anak_perempuan.png';

  static String assetFor(Sex sex) => switch (sex) {
    Sex.male => boyAsset,
    Sex.female => girlAsset,
  };

  @override
  Widget build(BuildContext context) {
    final isFemale = child.sex == Sex.female;
    // Dekoratif murni: jangan dibacakan pembaca layar.
    return ExcludeSemantics(
      child: SizedBox(
        width: 224,
        height: 236,
        child: Image.asset(
          assetFor(child.sex),
          fit: BoxFit.contain,
          // Margin transparan kedua PNG berbeda: PNG perempuan menempel di
          // tepi bawah, PNG laki-laki punya margin bawah. Alignment ini
          // menyamakan tinggi kepala dan garis bawah tubuh keduanya.
          alignment: isFemale ? Alignment.topCenter : Alignment.bottomCenter,
          excludeFromSemantics: true,
          errorBuilder: (context, error, stackTrace) => const SizedBox(),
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
