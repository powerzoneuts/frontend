import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/core/config/app_environment.dart';
import 'package:uts_powerzone/core/security/secure_storage_service.dart';
import 'package:uts_powerzone/core/security/supabase_secure_storage.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_failure.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_session.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/domain/entities/user_role.dart';
import 'package:uts_powerzone/features/auth/domain/repositories/auth_repository.dart';
import 'package:uts_powerzone/features/auth/domain/usecases/verify_session_and_authorization_usecase.dart';
import 'package:uts_powerzone/features/auth/presentation/providers/auth_providers.dart';

class _StubAuthRepository implements AuthRepository {
  _StubAuthRepository({
    this.session,
    this.user,
    this.roles = const <UserRole>[],
    this.throwRoleLookupError = false,
    this.consentAccepted = true,
    this.surveyCompleted = true,
  });

  final AuthSession? session;
  final AuthUser? user;
  final List<UserRole> roles;
  final bool throwRoleLookupError;
  final bool consentAccepted;
  final bool surveyCompleted;

  @override
  bool get isConfigured => true;

  @override
  bool get isSimulated => false;

  @override
  String? get simulationLabel => null;

  @override
  Future<AuthSession?> restoreSession() async => session;

  @override
  Future<void> signInWithMicrosoft() async {}

  @override
  Future<void> signOut() async {}

  @override
  Future<AuthUser?> fetchInstitutionalProfile(String userId) async => user;

  @override
  Future<List<UserRole>> fetchAuthorizedRoles(String userId) async {
    if (throwRoleLookupError) {
      throw const RoleLookupFailure();
    }
    return roles;
  }

  @override
  Future<bool> hasAcceptedConsent(String userId) async => consentAccepted;

  @override
  Future<bool> hasCompletedInitialSurvey(String userId) async =>
      surveyCompleted;

  @override
  Stream<AuthEvent> watchAuthEvents() => const Stream<AuthEvent>.empty();
}

void main() {
  final AuthSession validSession = AuthSession(
    userId: 'uid-001',
    email: 'estudiante@correo.uts.edu.co',
    expiresAt: DateTime.now().add(const Duration(hours: 1)),
  );
  const AuthUser activeUser = AuthUser(
    id: 'uid-001',
    email: 'estudiante@correo.uts.edu.co',
    fullName: 'Estudiante Prueba',
    isActive: true,
  );

  group('Verificacion de sesion, roles y autorizacion fail-closed', () {
    test('retorna unauthenticated cuando no existe sesion', () async {
      final VerifySessionAndAuthorizationUseCase useCase =
          VerifySessionAndAuthorizationUseCase(_StubAuthRepository());

      final AuthState result = await useCase();

      expect(result.status, AuthStatus.unauthenticated);
      expect(result.hasVerifiedAccess, isFalse);
    });

    test('retorna sessionExpired cuando el token esta vencido', () async {
      final VerifySessionAndAuthorizationUseCase useCase =
          VerifySessionAndAuthorizationUseCase(
            _StubAuthRepository(
              session: AuthSession(
                userId: 'uid-exp',
                email: 'estudiante@correo.uts.edu.co',
                expiresAt: DateTime.now().subtract(const Duration(minutes: 5)),
              ),
            ),
          );

      final AuthState result = await useCase();

      expect(result.status, AuthStatus.sessionExpired);
      expect(result.failure, isA<SessionExpiredFailure>());
      expect(result.hasVerifiedAccess, isFalse);
    });

    test('retorna profileInactive si el perfil esta inactivo', () async {
      final VerifySessionAndAuthorizationUseCase useCase =
          VerifySessionAndAuthorizationUseCase(
            _StubAuthRepository(
              session: validSession,
              user: const AuthUser(
                id: 'uid-001',
                email: 'estudiante@correo.uts.edu.co',
                fullName: 'Usuario Inactivo',
                isActive: false,
              ),
              roles: const <UserRole>[UserRole.student],
            ),
          );

      final AuthState result = await useCase();

      expect(result.status, AuthStatus.profileInactive);
      expect(result.hasVerifiedAccess, isFalse);
    });

    test('retorna noRoleAssigned y nunca infiere estudiante por correo cuando faltan roles', () async {
      final VerifySessionAndAuthorizationUseCase useCase =
          VerifySessionAndAuthorizationUseCase(
            _StubAuthRepository(
              session: validSession,
              user: activeUser,
              roles: const <UserRole>[],
            ),
          );

      final AuthState result = await useCase();

      expect(result.status, AuthStatus.noRoleAssigned);
      expect(result.roles, isEmpty);
      expect(result.hasVerifiedAccess, isFalse);
    });

    test('error al consultar roles produce authorizationError y NO noRoleAssigned (fail-closed)', () async {
      final VerifySessionAndAuthorizationUseCase useCase =
          VerifySessionAndAuthorizationUseCase(
            _StubAuthRepository(
              session: validSession,
              user: activeUser,
              throwRoleLookupError: true,
            ),
          );

      final AuthState result = await useCase();

      expect(result.status, AuthStatus.authorizationError);
      expect(result.failure, isA<RoleLookupFailure>());
      expect(result.hasVerifiedAccess, isFalse);
    });

    test('estudiante sin encuesta va a onboardingPending, entrenador sin encuesta va a authorized', () async {
      final VerifySessionAndAuthorizationUseCase studentUseCase =
          VerifySessionAndAuthorizationUseCase(
            _StubAuthRepository(
              session: validSession,
              user: activeUser,
              roles: const <UserRole>[UserRole.student],
              consentAccepted: true,
              surveyCompleted: false,
            ),
          );

      final AuthState studentState = await studentUseCase();
      expect(studentState.status, AuthStatus.onboardingPending);
      expect(studentState.isFirstAccess, isTrue);

      final VerifySessionAndAuthorizationUseCase trainerUseCase =
          VerifySessionAndAuthorizationUseCase(
            _StubAuthRepository(
              session: validSession,
              user: activeUser,
              roles: const <UserRole>[UserRole.trainer],
              consentAccepted: true,
              surveyCompleted: false,
            ),
          );

      final AuthState trainerState = await trainerUseCase();
      expect(trainerState.status, AuthStatus.authorized);
      expect(trainerState.hasVerifiedAccess, isTrue);
    });

    test(
      'mapeo estricto de codigos de rol rechazando valores desconocidos',
      () {
        expect(UserRole.fromBackendCode('student'), UserRole.student);
        expect(UserRole.fromBackendCode('ESTUDIANTE'), UserRole.student);
        expect(UserRole.fromBackendCode('trainer'), UserRole.trainer);
        expect(UserRole.fromBackendCode('admin'), UserRole.admin);
        expect(UserRole.fromBackendCode('super_hacker'), isNull);
        expect(UserRole.fromBackendCode(null), isNull);
      },
    );
  });

  group('Aislamiento DEV/PROD y almacenamiento seguro de sesion', () {
    test(
      'PROD deshabilita completamente los proveedores de simulacion DEV',
      () {
        final ProviderContainer container = ProviderContainer(
          overrides: [appConfigProvider.overrideWithValue(AppConfig.prod())],
        );
        addTearDown(container.dispose);

        container.read(devSimulationActiveProvider.notifier).setActive(true);

        expect(container.read(devSimulationActiveProvider), isFalse);
        expect(container.read(devSimulatedAuthRepositoryProvider), isNull);
        expect(container.read(authRepositoryProvider).isSimulated, isFalse);
      },
    );

    test(
      'SecureSupabaseLocalStorage guarda y elimina sesion cifrada',
      () async {
        final InMemorySecureStorageService backend =
            InMemorySecureStorageService();
        final SecureSupabaseLocalStorage storage = SecureSupabaseLocalStorage(
          storage: backend,
          environment: AppEnvironment.dev,
        );
        final SecureGotrueAsyncStorage pkce = SecureGotrueAsyncStorage(
          storage: backend,
          environment: AppEnvironment.dev,
        );

        expect(await storage.hasAccessToken(), isFalse);
        await storage.persistSession('{"access_token":"secret-token"}');
        expect(await storage.hasAccessToken(), isTrue);
        expect(await storage.accessToken(), '{"access_token":"secret-token"}');
        await storage.removePersistedSession();
        expect(await storage.hasAccessToken(), isFalse);

        await pkce.setItem(key: 'pkce_verifier', value: 'verifier-123');
        expect(await pkce.getItem(key: 'pkce_verifier'), 'verifier-123');
        await pkce.removeItem(key: 'pkce_verifier');
        expect(await pkce.getItem(key: 'pkce_verifier'), isNull);
      },
    );
  });
}
