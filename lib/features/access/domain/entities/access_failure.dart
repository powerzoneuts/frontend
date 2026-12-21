import 'package:flutter/foundation.dart';

/// Motivos tipados de rechazo o bloqueo provenientes del servidor autorizado.
enum AccessRejectionReason {
  backendPending,
  noActiveReservation,
  outsideGeofence,
  capacityFull,
  tokenExpired,
  tokenAlreadyUsed,
  tokenInvalid,
  profileInactive,
  unauthorizedRole,
  activeSessionExists,
  noActiveSessionToExit,
}

/// Tipo de incidente con permisos o servicio de ubicacion del dispositivo.
enum LocationIssueKind {
  serviceDisabled,
  denied,
  deniedForever,
  unavailableOrInsufficient,
}

/// Tipo de incidente con permisos o hardware de camara del dispositivo.
enum CameraIssueKind { denied, deniedForever, unavailable }

/// Fallo tipado para el modulo de Acceso QR, geolocalizacion y porteria.
@immutable
sealed class AccessFailure {
  const AccessFailure({required this.message, this.cause});

  final String message;
  final Object? cause;
}

/// Backend institucional o configuracion de sede aun no habilitada.
final class AccessServiceUnavailableFailure extends AccessFailure {
  const AccessServiceUnavailableFailure({
    super.message = 'El control de acceso institucional aún no está disponible. Intenta nuevamente más tarde o consulta ayuda.',
    super.cause,
  });
}

/// Error de red o tiempo de espera agotado al consultar el servidor.
final class AccessNetworkFailure extends AccessFailure {
  const AccessNetworkFailure({
    super.message = 'No fue posible conectar con el servidor de acceso. Verifica tu conexión e inténtalo de nuevo.',
    super.cause,
  });
}

/// Incidente de permisos, servicio o precision de geolocalizacion.
final class AccessLocationFailure extends AccessFailure {
  const AccessLocationFailure({
    required this.kind,
    required super.message,
    super.cause,
  });

  final LocationIssueKind kind;
}

/// Incidente de permisos o disponibilidad de camara para el escaner de porteria.
final class AccessCameraFailure extends AccessFailure {
  const AccessCameraFailure({
    required this.kind,
    required super.message,
    super.cause,
  });

  final CameraIssueKind kind;
}

/// Rechazo explicito emitido por el servidor o por la validacion institucional.
final class AccessRejectedFailure extends AccessFailure {
  const AccessRejectedFailure({
    required this.reason,
    required super.message,
    super.cause,
  });

  final AccessRejectionReason reason;
}
