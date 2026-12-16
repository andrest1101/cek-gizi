/// Batas lebar konten yang konsisten untuk ponsel, tablet, dan landscape.
///
/// Di ponsel (≤ 720dp) semua nilai ini tidak berefek. Di tablet konten
/// berhenti melebar dan tetap nyaman dibaca; kamera dan splash sengaja tidak
/// memakai frame karena memang full-bleed.
abstract final class AppLayout {
  const AppLayout._();

  /// Lebar maksimum konten utama (tab, percakapan, navigasi).
  static const double contentMaxWidth = 720;

  /// Lebar maksimum formulir dan layar pra-aplikasi (onboarding, consent).
  static const double formMaxWidth = 560;
}
