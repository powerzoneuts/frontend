import 'package:flutter/foundation.dart';

/// Errores tipados de autenticacion y autorizacion institucional.
///
/// Nunca expone detalles internos de SQL, stack traces ni tokens.
@immutable
sealed class AuthFailure {
  const AuthFailure({required this.message, this.canRetry = true});

  final String message;
  final bool canRetry;
}

final class NetworkAuthFailure extends AuthFailure {
  const NetworkAuthFailure({
    super.message = 'No hay conexión con el servicio institucional. Comprueba tu red e inténtalo de nuevo.',
    super.canRetry = true,
  });
}

final class ConfigMissingFailure extends AuthFailure {
  const ConfigMissingFailure({
    super.message = 'La integración institucional con Supabase y Microsoft Entra ID aún está pendiente de configuración.',
    super.canRetry = false,
  });
}

final class BrowserLaunchFailure extends AuthFailure {
  const BrowserLaunchFailure({
    super.message = 'No pudimos abrir el navegador seguro para iniciar sesión con Microsoft.',
    super.canRetry = true,
  });
}

final class OAuthCancelledFailure extends AuthFailure {
  const OAuthCancelledFailure({
    super.message =
        'El inicio de sesión con Microsoft fue cancelado antes de completarse.',
    super.canRetry = true,
  });
}

final class InvalidCallbackFailure extends AuthFailure {
  const InvalidCallbackFailure({
    super.message = 'No pudimos validar la respuesta de autenticación. Intenta ingresar nuevamente.',
    super.canRetry = true,
  });
}

final class UnauthorizedAccountFailure extends AuthFailure {
  const UnauthorizedAccountFailure({
    super.message =
        'Esta cuenta no está autorizada para acceder a UTS POWER ZONE.',
    super.canRetry = false,
  });
}

final class InstitutionalDomainFailure extends AuthFailure {
  const InstitutionalDomainFailure({
    super.message = 'Solo se permiten cuentas institucionales autorizadas de las Unidades Tecnológicas de Santander.',
    super.canRetry = false,
  });
}

final class SessionExpiredFailure extends AuthFailure {
  const SessionExpiredFailure({
    super.message = 'Tu sesión institucional venció. Inicia sesión nuevamente con Microsoft.',
    super.canRetry = true,
  });
}

final class ProfileNotFoundFailure extends AuthFailure {
  const ProfileNotFoundFailure({
    super.message =
        'No encontramos tu perfil institucional habilitado en el sistema.',
    super.canRetry = false,
  });
}

final class ProfileInactiveFailure extends AuthFailure {
  const ProfileInactiveFailure({
    super.message =
        'Tu perfil institucional se encuentra inactivo o bloqueado.',
    super.canRetry = false,
  });
}

final class NoRoleAssignedFailure extends AuthFailure {
  const NoRoleAssignedFailure({
    super.message = 'Tu cuenta aún no tiene un rol habilitado en UTS POWER ZONE. Solicita habilitación institucional.',
    super.canRetry = false,
  });
}

final class RoleLookupFailure extends AuthFailure {
  const RoleLookupFailure({
    super.message = 'No pudimos verificar tus permisos institucionales. Por seguridad el acceso permanece bloqueado.',
    super.canRetry = true,
  });
}

final class StorageAuthFailure extends AuthFailure {
  const StorageAuthFailure({
    super.message =
        'No pudimos acceder al almacenamiento seguro del dispositivo.',
    super.canRetry = true,
  });
}

final class UnknownAuthFailure extends AuthFailure {
  const UnknownAuthFailure({
    super.message = 'Ocurrió un inconveniente inesperado al validar tu acceso.',
    super.canRetry = true,
  });
}
