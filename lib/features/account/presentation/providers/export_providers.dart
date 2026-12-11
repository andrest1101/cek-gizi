import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cekgizi/core/storage/local_prefs.dart';
import 'package:cekgizi/core/supabase/supabase_client_provider.dart';
import 'package:cekgizi/features/account/data/repositories/data_export_repository_impl.dart';
import 'package:cekgizi/features/account/domain/entities/export_document.dart';
import 'package:cekgizi/features/account/domain/repositories/data_export_repository.dart';
import 'package:cekgizi/features/account/domain/use_cases/export_user_data.dart';

final dataExportRepositoryProvider = Provider<DataExportRepository>(
  (ref) => DataExportRepositoryImpl(
    ref.watch(supabaseClientProvider),
    ref.watch(localPrefsProvider),
  ),
);

enum ExportPhase { idle, working, done, empty, error }

final class ExportState {
  const ExportState({
    this.phase = ExportPhase.idle,
    this.format = ExportFormat.json,
  });

  final ExportPhase phase;
  final ExportFormat format;

  bool get busy => phase == ExportPhase.working;
}

final exportProvider = NotifierProvider<ExportNotifier, ExportState>(
  ExportNotifier.new,
);

class ExportNotifier extends Notifier<ExportState> {
  @override
  ExportState build() => const ExportState();

  void selectFormat(ExportFormat format) {
    state = ExportState(format: format);
  }

  void reset() {
    state = const ExportState();
  }

  Future<void> export(ExportFormat format) async {
    state = ExportState(phase: ExportPhase.working, format: format);
    try {
      final count = await ExportUserData(
        ref.read(dataExportRepositoryProvider),
      )(format);
      state = ExportState(
        phase: count == 0 ? ExportPhase.empty : ExportPhase.done,
        format: format,
      );
    } on ExportFailure {
      state = ExportState(phase: ExportPhase.error, format: format);
    } catch (_) {
      state = ExportState(phase: ExportPhase.error, format: format);
    }
  }
}
