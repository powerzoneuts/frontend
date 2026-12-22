import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:uts_powerzone/features/notifications/domain/entities/notification_failure.dart';
import 'package:uts_powerzone/features/notifications/domain/entities/notification_models.dart';
import 'package:uts_powerzone/features/notifications/domain/repositories/notifications_repository.dart';

/// Adaptador oficial hacia Supabase para avisos y preferencias (`F07-B`).
///
/// Falla de forma honesta mientras no existan credenciales reales, tablas,
/// politicas RLS ni proveedor push verificado.
class SupabaseNotificationsRepository implements NotificationsRepository {
  const SupabaseNotificationsRepository({required this.client});

  final sb.SupabaseClient? client;

  static const String _unavailableMessage =
      'No podemos consultar tus avisos ni guardar preferencias en este momento. La integración institucional de notificaciones todavía no está disponible.';

  @override
  bool get isConfigured => client != null;

  @override
  bool get isSimulated => false;

  NotificationServiceUnavailableFailure _pending() =>
      const NotificationServiceUnavailableFailure(
        message: _unavailableMessage,
        isBackendPending: true,
      );

  @override
  Future<NoticesPage> fetchNotices({
    required String userId,
    int page = 0,
    int pageSize = 5,
  }) async {
    throw _pending();
  }

  @override
  Future<int> markAsRead({
    required String userId,
    required String noticeId,
  }) async {
    throw _pending();
  }

  @override
  Future<List<NotificationCategoryPreference>> fetchPreferences({
    required String userId,
  }) async {
    throw _pending();
  }

  @override
  Future<NotificationCategoryPreference> updatePreference({
    required String userId,
    required NoticeCategory category,
    required bool enabled,
  }) async {
    throw _pending();
  }
}
