import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// PRD §5/§6: aplikasi bergantung penuh pada Supabase + Edge Functions.
/// Izin INTERNET harus ada di manifest UTAMA, bukan hanya di manifest debug —
/// jika tidak, build release memblokir semua request jaringan (gejala:
/// halaman loading/error sementara konten lokal seperti Resep tetap normal).
void main() {
  test('AndroidManifest main mencantumkan INTERNET dan ACCESS_NETWORK_STATE', () {
    final file = File(
      'android${Platform.pathSeparator}app${Platform.pathSeparator}src'
      '${Platform.pathSeparator}main${Platform.pathSeparator}AndroidManifest.xml',
    );
    expect(file.existsSync(), isTrue, reason: 'AndroidManifest.xml tidak ada');

    final content = file.readAsStringSync();
    expect(
      content,
      contains('android.permission.INTERNET'),
      reason: 'Izin INTERNET wajib untuk Supabase/Edge Functions di release',
    );
    expect(
      content,
      contains('android.permission.ACCESS_NETWORK_STATE'),
      reason: 'Izin ACCESS_NETWORK_STATE dipakai untuk status konektivitas',
    );
  });
}
