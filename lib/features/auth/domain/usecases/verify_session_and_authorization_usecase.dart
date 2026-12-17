import 'package:uts_powerzone/features/auth/domain/entities/auth_failure.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_session.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/domain/entities/user_role.dart';
import 'package:uts_powerzone/features/auth/domain/repositories/auth_repository.dart';

/// Ejecuta la cadena fail-closed: sesion -> perfil -> roles -> consentimiento -> onboarding.
class VerifySessionAndAuthorizationUseCase {
  const VerifySessionAndAuthorizationUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthState> call({AuthSession? knownSession}) async {
    final bool isSim = _repository.isSimulated;
    final String? simLabel = _repository.simulationLabel;

    if (!_repository.isConfigured) {
      return AuthState(
        status: AuthStatus.configurationPending,
        failure: const ConfigMissingFailure(),
        isSimulated: isSim,
        simulationLabel: simLabel,
      );
    }

    try {
      final AuthSession? session =
          knownSession ?? await _repository.restoreSession();

      if (session == null) {
        return AuthState(
          status: AuthStatus.unauthenticated,
          isSimulated: isSim,
          simulationLabel: simLabel,
        );
      }

      if (session.isExpiredAt(DateTime.now())) {
        await _repository.signOut();
        return AuthState(
          status: AuthStatus.sessionExpired,
          failure: const SessionExpiredFailure(),
          isSimulated: isSim,
          simulationLabel: simLabel,
        );
      }

      final AuthUser? profile = await _repository.fetchInstitutionalProfile(
        session.userId,
      );
      if (profile == null) {
        return AuthState(
          status: AuthStatus.authorizationError,
          session: session,
          failure: const ProfileNotFoundFailure(),
          isSimulated: isSim,
          simulationLabel: simLabel,
        );
      }

      if (!profile.isActive) {
        return AuthState(
          status: AuthStatus.profileInactive,
          session: session,
          user: profile,
          failure: const ProfileInactiveFailure(),
          isSimulated: isSim,
          simulationLabel: simLabel,
        );
      }

      final List<UserRole> roles = await _repository.fetchAuthorizedRoles(
        session.userId,
      );
      if (roles.isEmpty) {
        return AuthState(
          status: AuthStatus.noRoleAssigned,
          session: session,
          user: profile,
          failure: const NoRoleAssignedFailure(),
          isSimulated: isSim,
          simulationLabel: simLabel,
        );
      }

      final UserRole primaryRole = _selectPrimaryRole(roles);
      final bool consentAccepted = await _repository.hasAcceptedConsent(
        session.userId,
      );
      if (!consentAccepted) {
        return AuthState(
          status: AuthStatus.consentPending,
          session: session,
          user: profile,
          roles: roles,
          activeRole: primaryRole,
          isFirstAccess: true,
          isSimulated: isSim,
          simulationLabel: simLabel,
        );
      }

      if (primaryRole == UserRole.student) {
        final bool surveyDone = await _repository.hasCompletedInitialSurvey(
          session.userId,
        );
        if (!surveyDone) {
          return AuthState(
            status: AuthStatus.onboardingPending,
            session: session,
            user: profile,
            roles: roles,
            activeRole: primaryRole,
            consentAccepted: true,
            surveyCompleted: false,
            isFirstAccess: true,
            isSimulated: isSim,
            simulationLabel: simLabel,
          );
        }
      }

      return AuthState(
        status: AuthStatus.authorized,
        session: session,
        user: profile,
        roles: roles,
        activeRole: primaryRole,
        consentAccepted: true,
        surveyCompleted: primaryRole == UserRole.student,
        isSimulated: isSim,
        simulationLabel: simLabel,
      );
    } on AuthFailure catch (failure) {
      final AuthStatus nextStatus = switch (failure) {
        SessionExpiredFailure() => AuthStatus.sessionExpired,
        ConfigMissingFailure() => AuthStatus.configurationPending,
        ProfileInactiveFailure() => AuthStatus.profileInactive,
        NoRoleAssignedFailure() => AuthStatus.noRoleAssigned,
        UnauthorizedAccountFailure() ||
        InstitutionalDomainFailure() ||
        ProfileNotFoundFailure() ||
        RoleLookupFailure() => AuthStatus.authorizationError,
        _ => AuthStatus.recoverableError,
      };
      return AuthState(
        status: nextStatus,
        failure: failure,
        isSimulated: isSim,
        simulationLabel: simLabel,
      );
    } catch (_) {
      return AuthState(
        status: AuthStatus.recoverableError,
        failure: const UnknownAuthFailure(),
        isSimulated: isSim,
        simulationLabel: simLabel,
      );
    }
  }

  /// Prioriza roles confirmados por backend sin inferir ni conceder por defecto.
  UserRole _selectPrimaryRole(List<UserRole> roles) {
    if (roles.contains(UserRole.admin)) return UserRole.admin;
    if (roles.contains(UserRole.trainer)) return UserRole.trainer;
    return roles.first;
  }
}
