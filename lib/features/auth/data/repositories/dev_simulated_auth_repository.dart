import 'dart:async';

import 'package:uts_powerzone/features/auth/domain/entities/auth_failure.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_session.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/domain/entities/user_role.dart';
import 'package:uts_powerzone/features/auth/domain/repositories/auth_repository.dart';

/// Escenarios de simulacion autorizados exclusivamente para ambiente DEV y pruebas.
enum DevAuthScenario {
  newStudent('Estudiante nuevo (onboarding completo)'),
  existingStudent('Estudiante existente (autorizado)'),
  trainer('Entrenador autorizado'),
  admin('Administrador autorizado'),
  noRole('Usuario sin rol asignado'),
  inactiveProfile('Perfil inactivo o bloqueado'),
  expiredSession('Sesión expirada'),
  networkError('Error de red al verificar'),
  roleLookupError('Error al consultar roles'),
  consentPending('Consentimiento pendiente'),
  surveyPending('Encuesta inicial pendiente'),
  missingConfig('Configuración institucional ausente');

  const DevAuthScenario(this.label);
  final String label;
}

/// Repositorio simulado exclusivamente para DEV y pruebas automatizadas.
///
/// Nunca debe instanciarse ni ser alcanzable en el flavor PROD.
class DevSimulatedAuthRepository implements AuthRepository {
  DevSimulatedAuthRepository({
    DevAuthScenario initialScenario = DevAuthScenario.newStudent,
  }) : _scenario = initialScenario {
    setScenario(initialScenario);
  }

  static const String bannerText =
      'Modo demostración · Sesión de estudiante ficticia';

  final StreamController<AuthEvent> _eventsController =
      StreamController<AuthEvent>.broadcast();

  DevAuthScenario _scenario;
  AuthSession? _activeSession;
  bool _consentAccepted = false;
  bool _surveyCompleted = false;
  String? _updatedPhone;

  DevAuthScenario get scenario => _scenario;

  void setScenario(DevAuthScenario next) {
    _scenario = next;
    _activeSession = null;
    _consentAccepted = switch (next) {
      DevAuthScenario.existingStudent ||
      DevAuthScenario.trainer ||
      DevAuthScenario.admin ||
      DevAuthScenario.surveyPending => true,
      _ => false,
    };
    _surveyCompleted = next == DevAuthScenario.existingStudent;
    _updatedPhone = null;
  }

  void markConsentAccepted() {
    _consentAccepted = true;
  }

  void markSurveyCompleted() {
    _surveyCompleted = true;
  }

  void updatePhone(String phone) {
    _updatedPhone = phone;
  }

  @override
  bool get isConfigured => _scenario != DevAuthScenario.missingConfig;

  @override
  bool get isSimulated => true;

  @override
  String? get simulationLabel => bannerText;

  @override
  Stream<AuthEvent> watchAuthEvents() => _eventsController.stream;

  @override
  Future<AuthSession?> restoreSession() async {
    if (!isConfigured) return null;
    if (_scenario == DevAuthScenario.expiredSession) {
      return AuthSession(
        userId: 'dev-user-expired',
        email: 'camila.torres@correo.uts.edu.co',
        expiresAt: DateTime.now().subtract(const Duration(minutes: 15)),
      );
    }
    return _activeSession;
  }

  @override
  Future<void> signInWithMicrosoft() async {
    if (!isConfigured) {
      throw const ConfigMissingFailure();
    }
    if (_scenario == DevAuthScenario.networkError) {
      throw const NetworkAuthFailure();
    }
    if (_scenario == DevAuthScenario.expiredSession) {
      _activeSession = AuthSession(
        userId: 'dev-user-expired',
        email: 'camila.torres@correo.uts.edu.co',
        expiresAt: DateTime.now().subtract(const Duration(minutes: 15)),
      );
      _eventsController.add(
        AuthEvent(kind: AuthEventKind.signedIn, session: _activeSession),
      );
      return;
    }

    final String userId = switch (_scenario) {
      DevAuthScenario.trainer => 'dev-trainer-01',
      DevAuthScenario.admin => 'dev-admin-01',
      _ => 'dev-student-01',
    };
    final String email = switch (_scenario) {
      DevAuthScenario.trainer => 'mateo.rincon@uts.edu.co',
      DevAuthScenario.admin => 'laura.gomez@uts.edu.co',
      _ => 'camila.torres@correo.uts.edu.co',
    };

    _activeSession = AuthSession(
      userId: userId,
      email: email,
      expiresAt: DateTime.now().add(const Duration(hours: 2)),
    );
    _eventsController.add(
      AuthEvent(kind: AuthEventKind.signedIn, session: _activeSession),
    );
  }

  @override
  Future<AuthUser?> fetchInstitutionalProfile(String userId) async {
    if (_scenario == DevAuthScenario.networkError) {
      throw const NetworkAuthFailure();
    }

    return switch (_scenario) {
      DevAuthScenario.trainer => AuthUser(
        id: userId,
        email: 'mateo.rincon@uts.edu.co',
        fullName: 'Mateo Rincón',
        firstName: 'Mateo',
        lastName: 'Rincón',
        phone: _updatedPhone ?? '3000000002',
        isActive: true,
      ),
      DevAuthScenario.admin => AuthUser(
        id: userId,
        email: 'laura.gomez@uts.edu.co',
        fullName: 'Laura Gómez',
        firstName: 'Laura',
        lastName: 'Gómez',
        phone: _updatedPhone ?? '3000000003',
        isActive: true,
      ),
      DevAuthScenario.inactiveProfile => AuthUser(
        id: userId,
        email: 'camila.torres@correo.uts.edu.co',
        fullName: 'Camila Torres',
        firstName: 'Camila',
        lastName: 'Torres',
        isActive: false,
      ),
      _ => AuthUser(
        id: userId,
        email: 'camila.torres@correo.uts.edu.co',
        fullName: 'Camila Torres',
        firstName: 'Camila',
        lastName: 'Torres',
        documentNumber: 'DEMO-0000',
        phone: _updatedPhone ?? '3000000001',
        isActive: true,
      ),
    };
  }

  @override
  Future<List<UserRole>> fetchAuthorizedRoles(String userId) async {
    if (_scenario == DevAuthScenario.roleLookupError) {
      throw const RoleLookupFailure();
    }
    return switch (_scenario) {
      DevAuthScenario.noRole => const <UserRole>[],
      DevAuthScenario.trainer => const <UserRole>[UserRole.trainer],
      DevAuthScenario.admin => const <UserRole>[UserRole.admin],
      _ => const <UserRole>[UserRole.student],
    };
  }

  @override
  Future<bool> hasAcceptedConsent(String userId) async => _consentAccepted;

  @override
  Future<bool> hasCompletedInitialSurvey(String userId) async =>
      _surveyCompleted;

  @override
  Future<void> signOut() async {
    _activeSession = null;
    _eventsController.add(const AuthEvent(kind: AuthEventKind.signedOut));
  }

  void dispose() {
    _eventsController.close();
  }
}
