/// Konfigurasi global aplikasi.
///
/// Nama aplikasi TIDAK boleh di-hardcode di UI/file lain - selalu ambil dari
/// [AppConfig.appName] (PRD § "Instruksi untuk AI agent" #5). Nilai dapat
/// dioverride saat build dengan `--dart-define=APP_NAME=...`.
abstract final class AppConfig {
  const AppConfig._();

  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'CekGizi',
  );

  /// Versi tampilan aplikasi. Selaraskan manual dengan `version:` di
  /// `pubspec.yaml` setiap kali versi naik (tanpa menambah dependency).
  static const String appVersion = '1.0.0';

  /// Versi referensi tabel Permenkes 2/2020 yang dipakai z-score.
  /// Diisi saat Batch 3 (tabel resmi disediakan pemilik proyek).
  static const String permenkesRefVersion = 'permenkes-2-2020';

  /// Batas harian Tanya Gizi yang DITAMPILKAN di UI ("sisa X/30").
  /// Penegak sesungguhnya adalah `CHAT_DAILY_LIMIT` di Edge Function (PRD
  /// §5.4/5.5) - selaraskan bila env diubah.
  static const int chatDailyLimit = 30;

  /// Redirect OAuth / tautan email kembali ke aplikasi (deep link).
  ///
  /// Skema ini HARUS terdaftar di Supabase (Authentication > URL
  /// Configuration > Redirect URLs), di Google Cloud Console (untuk OAuth),
  /// dan punya intent-filter yang cocok di `AndroidManifest.xml`. Bisa
  /// dioverride saat build bila konfigurasi server memakai skema lain.
  static const String authRedirectUrl = String.fromEnvironment(
    'AUTH_REDIRECT_URL',
    defaultValue: 'com.example.cekgizi://login-callback',
  );

  /// Supabase project URL (bukan rahasia).
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://hvjqjjqgwpmpqnchnxts.supabase.co',
  );

  /// Publishable key Supabase - dirancang PUBLIC untuk klien mobile dan
  /// dilindungi Row Level Security (PRD §8.4). Kunci service_role /
  /// sb_secret_* TIDAK PERNAH ada di aplikasi.
  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_3w4BFh1oJuGbXz4g4FXyOQ_fU8Ro_9S',
  );
}
