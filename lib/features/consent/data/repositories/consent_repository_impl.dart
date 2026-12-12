import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cekgizi/core/errors/failures.dart';
import 'package:cekgizi/core/supabase/backend_ready.dart';
import 'package:cekgizi/features/consent/domain/repositories/consent_repository.dart';

/// Simpan persetujuan consent ke `user_consents` (RLS: hanya baris miliknya).
final class ConsentRepositoryImpl implements ConsentRepository {
  const ConsentRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<void> acceptConsent({required String version}) async {
    // Tunggu SDK + sesi anonim siap. Tanpa sesi, `auth.uid()` di server
    // bernilai null dan upsert ditolak — itu bukan kegagalan internet.
    await requireBackendReady();
    try {
      await _client.from('user_consents').upsert({'version': version});
    } on PostgrestException catch (error) {
      if (error.code == '42501' || error.code == '23502') {
        throw const UnauthenticatedFailure();
      }
      rethrow;
    }
  }
}
