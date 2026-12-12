import 'dart:async';

import 'package:http/http.dart' as http;

/// Klien HTTP dengan batas waktu untuk SDK Supabase.
///
/// Semua request Auth/Postgrest melewati klien ini saat `Supabase.initialize`,
/// sehingga koneksi yang menggantung berakhir sebagai timeout (dan tampil
/// sebagai error + Coba lagi) alih-alih loading selamanya. Nilai default
/// 15 detik cukup untuk jaringan mobile yang berubah-ubah.
class TimeoutHttpClient extends http.BaseClient {
  TimeoutHttpClient(this._inner, {this.timeout = const Duration(seconds: 15)});

  final http.Client _inner;
  final Duration timeout;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return _inner.send(request).timeout(timeout);
  }

  @override
  void close() => _inner.close();
}
