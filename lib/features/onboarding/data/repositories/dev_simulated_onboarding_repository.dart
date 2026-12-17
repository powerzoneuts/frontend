import 'package:uts_powerzone/features/auth/data/repositories/dev_simulated_auth_repository.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/onboarding/domain/entities/consent_policy.dart';
import 'package:uts_powerzone/features/onboarding/domain/entities/initial_survey.dart';
import 'package:uts_powerzone/features/onboarding/domain/repositories/onboarding_repository.dart';

/// Repositorio simulado de onboarding exclusivamente para ambiente DEV y pruebas.
class DevSimulatedOnboardingRepository implements OnboardingRepository {
  DevSimulatedOnboardingRepository(this._authRepository);

  final DevSimulatedAuthRepository _authRepository;
  bool _alreadySubmitted = false;

  @override
  Future<ConsentPolicy> fetchConsentPolicy() async {
    return const ConsentPolicy(
      version: '1.0-demo',
      title: 'Aviso de tratamiento de datos personales',
      summary: 'Texto de demostración de la autorización de tratamiento de datos personales e información física básica para el uso del gimnasio UTS.',
      purposes: <String>[
        'Validación de acceso e identidad institucional en el gimnasio UTS.',
        'Registro del perfil inicial y contacto básico del usuario.',
        'Recopilación de objetivos y medidas básicas no clínicas para orientar rutinas.',
      ],
      isOfficialApproved: false,
    );
  }

  @override
  Future<void> acceptConsent({
    required String userId,
    required String policyVersion,
  }) async {
    _authRepository.markConsentAccepted();
  }

  @override
  Future<AuthUser> updatePhone({
    required String userId,
    required String phone,
  }) async {
    _authRepository.updatePhone(phone);
    final AuthUser? current = await _authRepository.fetchInstitutionalProfile(
      userId,
    );
    return current ??
        AuthUser(
          id: userId,
          email: 'camila.torres@correo.uts.edu.co',
          fullName: 'Camila Torres',
          phone: phone,
        );
  }

  @override
  Future<List<TrainingGoalOption>> fetchTrainingGoals() async {
    return const <TrainingGoalOption>[
      TrainingGoalOption(
        id: 'dev-goal-hypertrophy',
        label: 'Hipertrofia',
        description: 'Aumento progresivo de masa muscular.',
      ),
      TrainingGoalOption(
        id: 'dev-goal-fat-loss',
        label: 'Pérdida de grasa',
        description: 'Mejora de composición con gasto calórico.',
      ),
      TrainingGoalOption(
        id: 'dev-goal-toning',
        label: 'Tonificación',
        description: 'Definición y firmeza muscular general.',
      ),
      TrainingGoalOption(
        id: 'dev-goal-endurance',
        label: 'Resistencia',
        description: 'Capacidad cardiovascular y tolerancia al esfuerzo.',
      ),
      TrainingGoalOption(
        id: 'dev-goal-strength',
        label: 'Fuerza',
        description: 'Incremento de fuerza máxima y control técnico.',
      ),
      TrainingGoalOption(
        id: 'dev-goal-conditioning',
        label: 'Acondicionamiento físico',
        description: 'Bienestar físico general y movilidad.',
      ),
    ];
  }

  @override
  Future<int> fetchMaxWeeklySchedules() async =>
      InitialSurveyDraft.defaultMaxWeeklyDays;

  @override
  Future<void> submitInitialSurvey({
    required String userId,
    required InitialSurveyDraft draft,
  }) async {
    if (!draft.isAllComplete) {
      throw const OnboardingFailure(
        message: 'Completa las cinco preguntas antes de finalizar.',
      );
    }
    // Idempotencia ante reintentos en sesion DEV.
    if (_alreadySubmitted) {
      _authRepository.markSurveyCompleted();
      return;
    }
    _alreadySubmitted = true;
    _authRepository.markSurveyCompleted();
  }
}
