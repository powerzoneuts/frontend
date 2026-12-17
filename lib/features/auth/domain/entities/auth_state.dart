import 'package:flutter/foundation.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_failure.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_session.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/domain/entities/user_role.dart';

/// Maquina de estados completa de autenticacion y autorizacion institucional.
enum AuthStatus {
  initializing,
  unauthenticated,
  configurationPending,
  openingExternalAuth,
  awaitingOAuthCallback,
  verifyingSession,
  verifyingProfile,
  verifyingRoles,
  consentPending,
  onboardingPending,
  authorized,
  noRoleAssigned,
  profileInactive,
  sessionExpired,
  recoverableError,
  authorizationError,
  signingOut,
}

@immutable
class AuthState {
  const AuthState({
    required this.status,
    this.session,
    this.user,
    this.roles = const <UserRole>[],
    this.activeRole,
    this.failure,
    this.isSimulated = false,
    this.simulationLabel,
    this.consentAccepted = false,
    this.surveyCompleted = false,
    this.isFirstAccess = false,
  });

  const AuthState.initializing()
    : status = AuthStatus.initializing,
      session = null,
      user = null,
      roles = const <UserRole>[],
      activeRole = null,
      failure = null,
      isSimulated = false,
      simulationLabel = null,
      consentAccepted = false,
      surveyCompleted = false,
      isFirstAccess = false;

  final AuthStatus status;
  final AuthSession? session;
  final AuthUser? user;
  final List<UserRole> roles;
  final UserRole? activeRole;
  final AuthFailure? failure;
  final bool isSimulated;
  final String? simulationLabel;
  final bool consentAccepted;
  final bool surveyCompleted;
  final bool isFirstAccess;

  bool get isBusy =>
      status == AuthStatus.initializing ||
      status == AuthStatus.openingExternalAuth ||
      status == AuthStatus.awaitingOAuthCallback ||
      status == AuthStatus.verifyingSession ||
      status == AuthStatus.verifyingProfile ||
      status == AuthStatus.verifyingRoles ||
      status == AuthStatus.signingOut;

  bool get hasVerifiedAccess =>
      status == AuthStatus.authorized &&
      session != null &&
      user != null &&
      user!.isActive &&
      roles.isNotEmpty &&
      activeRole != null;

  AuthState copyWith({
    AuthStatus? status,
    AuthSession? session,
    AuthUser? user,
    List<UserRole>? roles,
    UserRole? activeRole,
    AuthFailure? failure,
    bool clearFailure = false,
    bool? isSimulated,
    String? simulationLabel,
    bool? consentAccepted,
    bool? surveyCompleted,
    bool? isFirstAccess,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: session ?? this.session,
      user: user ?? this.user,
      roles: roles ?? this.roles,
      activeRole: activeRole ?? this.activeRole,
      failure: clearFailure ? null : (failure ?? this.failure),
      isSimulated: isSimulated ?? this.isSimulated,
      simulationLabel: simulationLabel ?? this.simulationLabel,
      consentAccepted: consentAccepted ?? this.consentAccepted,
      surveyCompleted: surveyCompleted ?? this.surveyCompleted,
      isFirstAccess: isFirstAccess ?? this.isFirstAccess,
    );
  }

  /// Limpia cualquier dato previo de sesion, perfil o rol (estrategia fail-closed).
  AuthState cleared({
    required AuthStatus nextStatus,
    AuthFailure? failure,
    bool? isSimulated,
    String? simulationLabel,
  }) {
    return AuthState(
      status: nextStatus,
      failure: failure,
      isSimulated: isSimulated ?? this.isSimulated,
      simulationLabel: simulationLabel ?? this.simulationLabel,
    );
  }
}
