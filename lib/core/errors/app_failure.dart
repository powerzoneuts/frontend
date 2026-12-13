import 'package:flutter/foundation.dart';

/// Modelo tipado de fallos para capas de presentacion y dominio futuras.
@immutable
sealed class AppFailure {
  const AppFailure({required this.message, this.cause});

  final String message;
  final Object? cause;
}

/// Error de navegacion o ruta no registrada.
final class NavigationFailure extends AppFailure {
  const NavigationFailure({required super.message, this.location, super.cause});

  final String? location;
}

/// Error de validacion de estado o entrada.
final class ValidationFailure extends AppFailure {
  const ValidationFailure({required super.message, super.cause});
}

/// Error inesperado no clasificado.
final class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure({required super.message, super.cause});
}
