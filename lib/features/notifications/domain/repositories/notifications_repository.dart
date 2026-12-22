import 'package:uts_powerzone/features/notifications/domain/entities/notification_models.dart';

/// Contrato de lectura/lectura confirmada de avisos y preferencias (`F07-A`).
abstract interface class NotificationsRepository {
  bool get isConfigured;
  bool get isSimulated;

  Future<NoticesPage> fetchNotices({
    required String userId,
    int page = 0,
    int pageSize = 5,
  });

  Future<int> markAsRead({required String userId, required String noticeId});

  Future<List<NotificationCategoryPreference>> fetchPreferences({
    required String userId,
  });

  Future<NotificationCategoryPreference> updatePreference({
    required String userId,
    required NoticeCategory category,
    required bool enabled,
  });
}
