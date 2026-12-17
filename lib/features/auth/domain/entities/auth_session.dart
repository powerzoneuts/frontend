import 'package:flutter/foundation.dart';

/// Sesion autenticada independiente del SDK de Supabase.
///
/// No expone tokens sin procesar hacia la capa de presentacion ni logs.
@immutable
class AuthSession {
  const AuthSession({
    required this.userId,
    required this.email,
    required this.expiresAt,
  });

  final String userId;
  final String email;
  final DateTime? expiresAt;

  bool isExpiredAt(DateTime now) {
    final DateTime? exp = expiresAt;
    if (exp == null) return false;
    return !exp.isAfter(now);
  }
}
