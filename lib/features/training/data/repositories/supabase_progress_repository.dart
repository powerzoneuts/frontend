import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:uts_powerzone/features/training/domain/entities/progress_models.dart';
import 'package:uts_powerzone/features/training/domain/entities/training_failure.dart';
import 'package:uts_powerzone/features/training/domain/repositories/progress_repository.dart';

/// Adaptador oficial hacia Supabase para progreso fisico privado (`F06-B`).
///
/// Falla de forma segura y honesta mientras no existan credenciales reales,
/// verificacion de `public.physical_records` y politicas RLS.
class SupabaseProgressRepository implements ProgressRepository {
  const SupabaseProgressRepository({required this.client});

  final sb.SupabaseClient? client;

  static const String _unavailableMessage =
      'No podemos consultar ni guardar tu progreso físico en este momento. La integración institucional todavía no está disponible.';

  @override
  bool get isConfigured => client != null;

  @override
  bool get isSimulated => false;

  @override
  Future<ProgressOverviewSnapshot> fetchProgressOverview({
    required String userId,
  }) async {
    throw const TrainingServiceUnavailableFailure(
      message: _unavailableMessage,
      isBackendPending: true,
    );
  }

  @override
  Future<PhysicalProgressRecord> createProgressRecord({
    required String userId,
    required NewProgressRecordInput input,
  }) async {
    throw const TrainingServiceUnavailableFailure(
      message: _unavailableMessage,
      isBackendPending: true,
    );
  }
}
