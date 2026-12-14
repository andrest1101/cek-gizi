import 'package:flutter/widgets.dart';

import 'package:cekgizi/core/supabase/backend_ready.dart';

/// Inisialisasi backend saat startup aplikasi (dipanggil dari main).
///
/// Kegagalan jaringan TIDAK menghentikan aplikasi: frame pertama selalu
/// tergambar, dan pemanggil berikutnya (consent, daftar data) menunggu
/// [ensureBackendReady] yang bisa mencoba lagi. Tidak ada data anak/log
/// sensitif di sini.
Future<void> bootstrapBackend() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ensureBackendReady();
}

/// Pastikan backend siap dan ada sesi (anonim bila belum tertaut).
/// Tidak pernah melempar galat; `false` berarti belum siap dan pemanggil
/// boleh mencoba lagi nanti.
Future<bool> ensureAnonymousSession({
  Duration timeout = const Duration(seconds: 5),
}) async {
  // Batas timeout pemanggil dihormati, tetapi future kesiapan di backend_ready
  // tetap berjalan di latar (single-flight) dan bisa ditunggu lagi nanti.
  final client = await ensureBackendReady().timeout(
    timeout,
    onTimeout: () => null,
  );
  return client?.auth.currentSession != null;
}
