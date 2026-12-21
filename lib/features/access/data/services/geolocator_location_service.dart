import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_models.dart';
import 'package:uts_powerzone/features/access/domain/services/device_access_services.dart';

/// Adaptador real de ubicacion en primer plano usando `geolocator`.
///
/// Solicita permisos exclusivamente bajo demanda al intentar generar acceso QR;
/// nunca solicita permisos en el login ni en segundo plano.
class GeolocatorLocationService implements LocationAccessService {
  const GeolocatorLocationService({this.maxAcceptableAccuracyMeters = 150});

  final double maxAcceptableAccuracyMeters;

  @override
  Future<LocationReadinessStatus> checkReadiness() async {
    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return LocationReadinessStatus.serviceDisabled;
      }

      final LocationPermission permission = await Geolocator.checkPermission();
      return _mapPermission(permission);
    } catch (_) {
      return LocationReadinessStatus.unavailableOrInsufficient;
    }
  }

  @override
  Future<LocationCheckResult> requestPermissionAndCaptureFix() async {
    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationCheckResult(
          status: LocationReadinessStatus.serviceDisabled,
          message: 'La ubicación del dispositivo está desactivada. Actívala para comprobar tu cercanía al gimnasio.',
        );
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      final LocationReadinessStatus mapped = _mapPermission(permission);
      if (mapped != LocationReadinessStatus.ready) {
        return LocationCheckResult(
          status: mapped,
          message: switch (mapped) {
            LocationReadinessStatus.deniedForever => 'El permiso de ubicación quedó bloqueado en el sistema. Ábrelo desde los ajustes de la aplicación para poder ingresar.',
            LocationReadinessStatus.denied => 'Necesitamos el permiso de ubicación mientras usas la app para validar que estás en la sede.',
            _ => 'No fue posible confirmar el permiso de ubicación en este dispositivo.',
          },
        );
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );

      if (!position.accuracy.isFinite ||
          position.accuracy <= 0 ||
          position.accuracy > maxAcceptableAccuracyMeters) {
        return const LocationCheckResult(
          status: LocationReadinessStatus.unavailableOrInsufficient,
          message: 'La señal de ubicación es insuficiente en este punto. Intenta nuevamente cerca de una zona abierta o verifica el GPS.',
        );
      }

      return LocationCheckResult(
        status: LocationReadinessStatus.ready,
        fix: AccessLocationFix(
          latitude: position.latitude,
          longitude: position.longitude,
          accuracyMeters: position.accuracy,
          capturedAt: position.timestamp,
          isMocked: position.isMocked,
        ),
      );
    } on LocationServiceDisabledException {
      return const LocationCheckResult(
        status: LocationReadinessStatus.serviceDisabled,
        message: 'La ubicación del dispositivo está desactivada. Actívala para continuar.',
      );
    } on PermissionDeniedException {
      return const LocationCheckResult(
        status: LocationReadinessStatus.denied,
        message: 'No se otorgó permiso de ubicación. Autorízalo cuando lo solicite el sistema.',
      );
    } on TimeoutException {
      return const LocationCheckResult(
        status: LocationReadinessStatus.unavailableOrInsufficient,
        message: 'No pudimos obtener una lectura de ubicación a tiempo. Intenta nuevamente.',
      );
    } catch (_) {
      return const LocationCheckResult(
        status: LocationReadinessStatus.unavailableOrInsufficient,
        message: 'La ubicación no está disponible en este momento. Verifica tu GPS e inténtalo otra vez.',
      );
    }
  }

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  LocationReadinessStatus _mapPermission(LocationPermission permission) {
    return switch (permission) {
      LocationPermission.always ||
      LocationPermission.whileInUse => LocationReadinessStatus.ready,
      LocationPermission.denied => LocationReadinessStatus.denied,
      LocationPermission.deniedForever => LocationReadinessStatus.deniedForever,
      LocationPermission.unableToDetermine =>
        LocationReadinessStatus.unavailableOrInsufficient,
    };
  }
}
