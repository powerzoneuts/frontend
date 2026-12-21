import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:uts_powerzone/features/access/domain/entities/access_models.dart';
import 'package:uts_powerzone/features/access/domain/services/device_access_services.dart';

/// Adaptador real de permiso de camara bajo demanda para el escaner de porteria.
class PermissionHandlerCameraService implements CameraPermissionService {
  const PermissionHandlerCameraService();

  @override
  Future<CameraReadinessStatus> checkStatus() async {
    try {
      final ph.PermissionStatus status = await ph.Permission.camera.status;
      return _mapStatus(status);
    } catch (_) {
      return CameraReadinessStatus.unavailable;
    }
  }

  @override
  Future<CameraReadinessStatus> requestPermission() async {
    try {
      final ph.PermissionStatus current = await ph.Permission.camera.status;
      if (current.isGranted || current.isLimited) {
        return CameraReadinessStatus.ready;
      }
      if (current.isPermanentlyDenied) {
        return CameraReadinessStatus.deniedForever;
      }
      final ph.PermissionStatus requested = await ph.Permission.camera
          .request();
      return _mapStatus(requested);
    } catch (_) {
      return CameraReadinessStatus.unavailable;
    }
  }

  @override
  Future<bool> openAppSettings() => ph.openAppSettings();

  CameraReadinessStatus _mapStatus(ph.PermissionStatus status) {
    if (status.isGranted || status.isLimited) {
      return CameraReadinessStatus.ready;
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return CameraReadinessStatus.deniedForever;
    }
    if (status.isDenied) {
      return CameraReadinessStatus.denied;
    }
    return CameraReadinessStatus.unavailable;
  }
}
