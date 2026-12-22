import 'package:uts_powerzone/features/notifications/domain/entities/notification_models.dart';

/// Abstraccion del permiso de notificaciones del sistema operativo.
abstract interface class NotificationPermissionService {
  Future<SystemNotificationPermissionStatus> checkStatus();
  Future<SystemNotificationPermissionStatus> requestPermission();
  Future<bool> openSystemSettings();
}
