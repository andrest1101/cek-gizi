import 'package:flutter/material.dart';

/// Semua token warna (PRD §7.2) sebagai `ThemeExtension`.
///
/// Widget DILARANG memakai literal warna - ambil dari sini:
/// `Theme.of(context).extension<AppColors>()!.primary`.
///
/// `statusWatch` = warna isi status "perlu perhatian" (ikon/pita),
/// `statusWatchText` = warna teks status tersebut (kontras ≥ 4,5:1).
/// Di tema gelap keduanya dibedakan agar isi tetap hangat dan teks terbaca.
///
/// **Permukaan hero (v2.1).** Satu layar punya satu permukaan solid dominan
/// ([heroSurface]) dengan teks di atasnya ([onHeroSurface],
/// [onHeroSurfaceMuted], [onHeroAccent]). Di light theme hero memakai hijau
/// tua `primary`; di dark theme hijau tua pekat + hairline [heroEdge] agar
/// tidak melebur dengan latar `#101713`.
///
/// **Tema gelap (v4.7).** Token hijau/oranye dibuat lebih dalam dan pekat
/// agar tidak pucat/menyilaukan, sambil tetap memenuhi kontras WCAG AA.
@immutable
final class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.outline,
    required this.textPrimary,
    required this.textSecondary,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.accent,
    required this.accentContainer,
    required this.onAccentContainer,
    required this.statusGood,
    required this.statusWatch,
    required this.statusWatchText,
    required this.statusAlert,
    required this.heroSurface,
    required this.onHeroSurface,
    required this.onHeroSurfaceMuted,
    required this.onHeroAccent,
    required this.heroTrack,
    required this.heroEdge,
  });

  /// Latar layar (krem hangat `#FBF7F0` / `#101713`).
  final Color background;

  /// Kartu, sheet, nav (`#FFFFFF` / `#151F19`).
  final Color surface;

  /// Blok halus, busur belum menyala (`#F1EBDD` / `#1B2720`).
  final Color surfaceVariant;

  /// Hairline 1px (`#E6DDCB` / `#2A3A31`).
  final Color outline;

  final Color textPrimary;
  final Color textSecondary;

  /// Aksi utama, busur menyala (`#1F6F54` / `#3FA87B`).
  final Color primary;
  final Color onPrimary;

  /// Permukaan tonal lembut - indikator tab aktif, lingkaran ikon.
  final Color primaryContainer;

  /// Busur protein hewani, sorotan hangat (`#E9893B` / `#E9893B`).
  final Color accent;

  /// Latar tonal hangat untuk pita/chip "perlu perhatian"
  /// (`#FBE8D6` / `#3A2415`). Pasangan teksnya [onAccentContainer].
  final Color accentContainer;

  /// Teks/ikon di atas [accentContainer] (kontras ≥ 4,5:1 di kedua mode).
  final Color onAccentContainer;

  /// Status normal (`#2E7D32` / `#58C97D`).
  final Color statusGood;

  /// Status perlu perhatian - isi (`#F2B84B` / `#D9A33F`).
  final Color statusWatch;

  /// Status perlu perhatian - teks (`#8A5A12` / `#E0B25A`).
  final Color statusWatchText;

  /// Status perlu diperiksa segera (`#C0392B` / `#F08A80`).
  final Color statusAlert;

  /// Permukaan hero dominan (`#1F6F54` / `#16402F`).
  final Color heroSurface;

  /// Teks/ikon utama di atas [heroSurface] (kontras ≥ 4,5:1 di kedua mode).
  final Color onHeroSurface;

  /// Teks sekunder di atas [heroSurface].
  final Color onHeroSurfaceMuted;

  /// Sorotan hangat di atas [heroSurface] (mis. protein hewani belum ada).
  final Color onHeroAccent;

  /// Busur ring yang belum terisi di atas [heroSurface].
  final Color heroTrack;

  /// Garis tepi hero. Transparan di light (kontras sudah cukup), hijau
  /// terang di dark agar batas permukaan terbaca.
  final Color heroEdge;

  static const light = AppColors(
    background: Color(0xFFFBF7F0),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFF1EBDD),
    outline: Color(0xFFE6DDCB),
    textPrimary: Color(0xFF1E2A25),
    textSecondary: Color(0xFF5F6B64),
    primary: Color(0xFF1F6F54),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD8EBDD),
    accent: Color(0xFFE9893B),
    accentContainer: Color(0xFFFBE8D6),
    onAccentContainer: Color(0xFF7A4318),
    statusGood: Color(0xFF2E7D32),
    statusWatch: Color(0xFFF2B84B),
    statusWatchText: Color(0xFF8A5A12),
    statusAlert: Color(0xFFC0392B),
    heroSurface: Color(0xFF1F6F54),
    onHeroSurface: Color(0xFFFFFFFF),
    onHeroSurfaceMuted: Color(0xFFD8E9DF),
    onHeroAccent: Color(0xFFFFE0C2),
    heroTrack: Color(0xFF3C8069),
    heroEdge: Color(0x00000000),
  );

  static const dark = AppColors(
    background: Color(0xFF101713),
    surface: Color(0xFF151F19),
    surfaceVariant: Color(0xFF1B2720),
    outline: Color(0xFF2A3A31),
    textPrimary: Color(0xFFE8F1EB),
    textSecondary: Color(0xFFA8B8AE),
    primary: Color(0xFF3FA87B),
    onPrimary: Color(0xFF04150E),
    primaryContainer: Color(0xFF0F2E22),
    accent: Color(0xFFE9893B),
    accentContainer: Color(0xFF3A2415),
    onAccentContainer: Color(0xFFF6C69C),
    statusGood: Color(0xFF58C97D),
    statusWatch: Color(0xFFD9A33F),
    statusWatchText: Color(0xFFE0B25A),
    statusAlert: Color(0xFFF08A80),
    heroSurface: Color(0xFF16402F),
    onHeroSurface: Color(0xFFECF7F1),
    onHeroSurfaceMuted: Color(0xFFB7D6C5),
    onHeroAccent: Color(0xFFF2B27A),
    heroTrack: Color(0xFF245B43),
    heroEdge: Color(0xFF2F6A52),
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? outline,
    Color? textPrimary,
    Color? textSecondary,
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? accent,
    Color? accentContainer,
    Color? onAccentContainer,
    Color? statusGood,
    Color? statusWatch,
    Color? statusWatchText,
    Color? statusAlert,
    Color? heroSurface,
    Color? onHeroSurface,
    Color? onHeroSurfaceMuted,
    Color? onHeroAccent,
    Color? heroTrack,
    Color? heroEdge,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      outline: outline ?? this.outline,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      accent: accent ?? this.accent,
      accentContainer: accentContainer ?? this.accentContainer,
      onAccentContainer: onAccentContainer ?? this.onAccentContainer,
      statusGood: statusGood ?? this.statusGood,
      statusWatch: statusWatch ?? this.statusWatch,
      statusWatchText: statusWatchText ?? this.statusWatchText,
      statusAlert: statusAlert ?? this.statusAlert,
      heroSurface: heroSurface ?? this.heroSurface,
      onHeroSurface: onHeroSurface ?? this.onHeroSurface,
      onHeroSurfaceMuted: onHeroSurfaceMuted ?? this.onHeroSurfaceMuted,
      onHeroAccent: onHeroAccent ?? this.onHeroAccent,
      heroTrack: heroTrack ?? this.heroTrack,
      heroEdge: heroEdge ?? this.heroEdge,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer: Color.lerp(
        primaryContainer,
        other.primaryContainer,
        t,
      )!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentContainer: Color.lerp(
        accentContainer,
        other.accentContainer,
        t,
      )!,
      onAccentContainer: Color.lerp(
        onAccentContainer,
        other.onAccentContainer,
        t,
      )!,
      statusGood: Color.lerp(statusGood, other.statusGood, t)!,
      statusWatch: Color.lerp(statusWatch, other.statusWatch, t)!,
      statusWatchText: Color.lerp(statusWatchText, other.statusWatchText, t)!,
      statusAlert: Color.lerp(statusAlert, other.statusAlert, t)!,
      heroSurface: Color.lerp(heroSurface, other.heroSurface, t)!,
      onHeroSurface: Color.lerp(onHeroSurface, other.onHeroSurface, t)!,
      onHeroSurfaceMuted: Color.lerp(
        onHeroSurfaceMuted,
        other.onHeroSurfaceMuted,
        t,
      )!,
      onHeroAccent: Color.lerp(onHeroAccent, other.onHeroAccent, t)!,
      heroTrack: Color.lerp(heroTrack, other.heroTrack, t)!,
      heroEdge: Color.lerp(heroEdge, other.heroEdge, t)!,
    );
  }
}
