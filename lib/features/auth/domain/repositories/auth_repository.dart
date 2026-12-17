import 'package:flutter/foundation.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_failure.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_session.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/domain/entities/user_role.dart';

/// Eventos emitidos por el proveedor subyacente de sesion.
enum AuthEventKind {
  initialSession,
  signedIn,
  tokenRefreshed,
  signedOut,
  userUpdated,
  authError,
}

@immutable
class AuthEvent {
  const AuthEvent({required this.kind, this.session, this.failure});

  final AuthEventKind kind;
  final AuthSession? session;
  final AuthFailure? failure;
}

/// Contrato de autenticacion y autorizacion independiente del SDK.
///
/// No expone metodos de registro ni inicio de sesion con contrasena.
abstract interface class AuthRepository {
  bool get isConfigured;
  bool get isSimulated;
  String? get simulationLabel;

  Stream<AuthEvent> watchAuthEvents();

  Future<AuthSession?> restoreSession();

  /// Inicia el flujo PKCE externo mediante Microsoft Entra ID (`OAuthProvider.azure`).
  Future<void> signInWithMicrosoft();

  /// Consulta el perfil institucional (`public.profiles`).
  Future<AuthUser?> fetchInstitutionalProfile(String userId);

  /// Consulta los roles autorizados (`public.user_roles` -> `public.roles`).
  Future<List<UserRole>> fetchAuthorizedRoles(String userId);

  /// Comprueba si el usuario tiene consentimiento vigente registrado en backend.
  Future<bool> hasAcceptedConsent(String userId);

  /// Comprueba si el estudiante completo su encuesta inicial (`student_surveys`).
  Future<bool> hasCompletedInitialSurvey(String userId);

  /// Cierra la sesion remota y elimina la sesion segura local.
  Future<void> signOut();
}
