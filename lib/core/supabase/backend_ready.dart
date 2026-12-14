import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cekgizi/core/bootstrap/startup_guard.dart';
import 'package:cekgizi/core/config/app_config.dart';
import 'package:cekgizi/core/errors/failures.dart';
import 'package:cekgizi/core/supabase/timeout_http_client.dart';

/// Penjaga kesiapan backend: inisialisasi SDK + sesi anonim, satu kali jalan.
///
/// Sebelumnya bootstrap berjalan di latar dan kegagalannya dibuang, sehingga
/// consent bisa ditekan sebelum sesi ada (lalu gagal dengan pesan keliru
/// "periksa koneksi") dan query pertama bisa menggantung. Semua pemanggil
/// sekarang menunggu [ensureBackendReady]; hasil gagal tidak di-cache agar
/// percobaan berikutnya mencoba lagi.
Future<SupabaseClient?>? _inFlight;

/// Buang hasil cache setelah sesi dihapus (hapus data / keluar). Pemanggil
/// berikutnya akan membuat sesi anonim baru lewat [ensureBackendReady].
void resetBackendReady() {
  _inFlight = null;
}

Future<SupabaseClient?> ensureBackendReady() {
  final running = _inFlight;
  if (running != null) return running;

  final future = _prepare();
  _inFlight = future;
  future.then(
    (client) {
      if (client == null && identical(_inFlight, future)) {
        _inFlight = null;
      }
    },
    onError: (_) {
      if (identical(_inFlight, future)) _inFlight = null;
    },
  );
  return future;
}

/// Seperti [ensureBackendReady] tetapi gagal secara bertipe bila belum siap,
/// agar lapisan data bisa memetakannya ke pesan sesi (bukan pesan jaringan).
Future<SupabaseClient> requireBackendReady() async {
  final client = await ensureBackendReady();
  if (client == null) throw const UnauthenticatedFailure();
  return client;
}

Future<SupabaseClient?> _prepare() async {
  SupabaseClient? client;
  try {
    client = Supabase.instance.client;
  } catch (_) {
    final supabase = await runStartupTask(
      () => Supabase.initialize(
        url: AppConfig.supabaseUrl,
        publishableKey: AppConfig.supabasePublishableKey,
        httpClient: TimeoutHttpClient(
          http.Client(),
          timeout: const Duration(seconds: 15),
        ),
      ),
      timeout: const Duration(seconds: 8),
      label: 'init Supabase',
    );
    if (supabase == null) return null;
    client = supabase.client;
  }
  return _ensureSession(client);
}

Future<SupabaseClient?> _ensureSession(SupabaseClient client) async {
  if (client.auth.currentSession != null) return client;

  final signedIn = await runStartupTask(
    () async {
      await client.auth.signInAnonymously();
      return true;
    },
    timeout: const Duration(seconds: 5),
    label: 'sesi anonim',
  );
  if (signedIn == null) return null;
  return client.auth.currentSession != null ? client : null;
}

/// Provider yang bisa dioverride di test bila perlu.
final backendReadyProvider = FutureProvider<SupabaseClient?>(
  (ref) => ensureBackendReady(),
);
