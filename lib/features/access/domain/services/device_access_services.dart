import 'package:uts_powerzone/features/access/domain/entities/access_models.dart';

/// Resultado tipado de la verificacion de permisos y senal de ubicacion.
class LocationCheckResult {
  const LocationCheckResult({required this.status, this.fix, this.message});

  final LocationReadinessStatus status;
  final AccessLocationFix? fix;
  final String? message;
}

/// Contrato de dispositivo para permisos y lectura puntual de ubicacion.
abstract interface class LocationAccessService {
  Future<LocationReadinessStatus> checkReadiness();

  Future<LocationCheckResult> requestPermissionAndCaptureFix();

  Future<bool> openAppSettings();

  Future<bool> openLocationSettings();
}

/// Contrato de dispositivo para permisos bajo demanda de camara (solo rol autorizado).
abstract interface class CameraPermissionService {
  Future<CameraReadinessStatus> checkStatus();

  Future<CameraReadinessStatus> requestPermission();

  Future<bool> openAppSettings();
}
