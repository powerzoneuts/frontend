import 'package:permission_handler/permission_handler.dart';
import 'package:uts_powerzone/features/notifications/domain/entities/notification_models.dart';
import 'package:uts_powerzone/features/notifications/domain/services/notification_permission_service.dart';

/// Adaptador sobre `permission_handler` para permisos de notificación Android.
class PermissionHandlerNotificationService
    implements NotificationPermissionService {
  const PermissionHandlerNotificationService();

  @override
  Future<SystemNotificationPermissionStatus> checkStatus() async {
    try {
      final PermissionStatus status = await Permission.notification.status;
      return _map(status);
    } catch (_) {
      return SystemNotificationPermissionStatus.unavailable;
    }
  }

  @override
  Future<SystemNotificationPermissionStatus> requestPermission() async {
    try {
      final PermissionStatus status = await Permission.notification.request();
      return _map(status);
    } catch (_) {
      return SystemNotificationPermissionStatus.unavailable;
    }
  }

  @override
  Future<bool> openSystemSettings() async {
    try {
      return await openAppSettings();
    } catch (_) {
      return false;
    }
  }

  SystemNotificationPermissionStatus _map(PermissionStatus status) {
    if (status.isGranted || status.isProvisional) {
      return SystemNotificationPermissionStatus.granted;
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return SystemNotificationPermissionStatus.permanentlyDenied;
    }
    if (status.isDenied) {
      return SystemNotificationPermissionStatus.denied;
    }
    return SystemNotificationPermissionStatus.unavailable;
  }
}
