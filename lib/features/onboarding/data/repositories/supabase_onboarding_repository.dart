import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:uts_powerzone/features/auth/data/models/supabase_profile_dto.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/onboarding/domain/entities/consent_policy.dart';
import 'package:uts_powerzone/features/onboarding/domain/entities/initial_survey.dart';
import 'package:uts_powerzone/features/onboarding/domain/repositories/onboarding_repository.dart';

/// Adaptador real de onboarding sobre Supabase.
///
/// Mientras el contrato backend (`training_goals`, `student_surveys`,
/// `submit_initial_survey` y politica oficial) no este verificado, bloquea
/// persistencias no aprobadas sin inventar confirmaciones.
class SupabaseOnboardingRepository implements OnboardingRepository {
  SupabaseOnboardingRepository({this.client});

  final sb.SupabaseClient? client;

  @override
  Future<ConsentPolicy> fetchConsentPolicy() async {
    return const ConsentPolicy(
      version: 'v0.1-pendiente-aprobacion',
      title: 'Tratamiento de datos personales — UTS POWER ZONE',
      summary: 'Contenido pendiente de aprobación institucional. La aceptación legal definitiva requiere la versión aprobada y el registro en backend.',
      purposes: <String>[
        'Gestión de acceso institucional y control de aforo del gimnasio UTS.',
        'Identificación básica del usuario y rol autorizado.',
        'Registro de encuesta inicial no clínica para orientación de entrenamiento.',
      ],
      isOfficialApproved: false,
    );
  }

  @override
  Future<void> acceptConsent({
    required String userId,
    required String policyVersion,
  }) async {
    final ConsentPolicy policy = await fetchConsentPolicy();
    if (!policy.isOfficialApproved) {
      throw const OnboardingFailure(
        isPendingBackend: true,
        message: 'La política institucional de datos aún está pendiente de aprobación oficial para registrarse en producción.',
      );
    }

    final sb.SupabaseClient? sbClient = client;
    if (sbClient == null) {
      throw const OnboardingFailure(
        isPendingBackend: true,
        message: 'La conexión con Supabase aún no está configurada.',
      );
    }

    try {
      await sbClient
          .from('profiles')
          .update(<String, dynamic>{
            'data_consent_version': policyVersion,
            'data_consent_accepted_at': DateTime.now()
                .toUtc()
                .toIso8601String(),
          })
          .eq('id', userId);
    } on sb.PostgrestException {
      throw const OnboardingFailure(
        message: 'No pudimos registrar tu aceptación de tratamiento de datos.',
      );
    }
  }

  @override
  Future<AuthUser> updatePhone({
    required String userId,
    required String phone,
  }) async {
    final sb.SupabaseClient? sbClient = client;
    if (sbClient == null) {
      throw const OnboardingFailure(
        isPendingBackend: true,
        message: 'La conexión con Supabase aún no está configurada.',
      );
    }

    try {
      final Map<String, dynamic> updated = await sbClient
          .from('profiles')
          .update(<String, dynamic>{'phone': phone})
          .eq('id', userId)
          .select()
          .single();
      return SupabaseProfileMapper.fromMap(updated);
    } on sb.PostgrestException {
      throw const OnboardingFailure(
        message: 'No pudimos actualizar tu teléfono de contacto.',
      );
    }
  }

  @override
  Future<List<TrainingGoalOption>> fetchTrainingGoals() async {
    final sb.SupabaseClient? sbClient = client;
    if (sbClient == null) {
      throw const OnboardingFailure(
        isPendingBackend: true,
        message: 'La consulta de objetivos requiere conexión verificada con Supabase.',
      );
    }

    try {
      final List<dynamic> rows = await sbClient
          .from('training_goals')
          .select('id, name, description, is_active')
          .eq('is_active', true);

      return rows
          .whereType<Map<String, dynamic>>()
          .map(
            (Map<String, dynamic> row) => TrainingGoalOption(
              id: row['id'].toString(),
              label: (row['name'] ?? '').toString(),
              description: (row['description'] ?? '').toString(),
              isActive: row['is_active'] as bool? ?? true,
            ),
          )
          .where((TrainingGoalOption opt) => opt.label.isNotEmpty)
          .toList(growable: false);
    } on sb.PostgrestException {
      throw const OnboardingFailure(
        isPendingBackend: true,
        message:
            'No pudimos consultar el catálogo `training_goals` en el backend.',
      );
    }
  }

  @override
  Future<int> fetchMaxWeeklySchedules() async {
    final sb.SupabaseClient? sbClient = client;
    if (sbClient == null) return InitialSurveyDraft.defaultMaxWeeklyDays;

    try {
      final Map<String, dynamic>? row = await sbClient
          .from('gym_settings')
          .select('max_weekly_schedules')
          .maybeSingle();
      final int? limit = row?['max_weekly_schedules'] as int?;
      if (limit == null || limit < 1) {
        return InitialSurveyDraft.defaultMaxWeeklyDays;
      }
      return limit.clamp(1, InitialSurveyDraft.defaultMaxWeeklyDays);
    } catch (_) {
      return InitialSurveyDraft.defaultMaxWeeklyDays;
    }
  }

  @override
  Future<void> submitInitialSurvey({
    required String userId,
    required InitialSurveyDraft draft,
  }) async {
    final sb.SupabaseClient? sbClient = client;
    if (sbClient == null) {
      throw const OnboardingFailure(
        isPendingBackend: true,
        message: 'La conexión con Supabase aún no está configurada.',
      );
    }
    if (!draft.isAllComplete) {
      throw const OnboardingFailure(
        message: 'Completa las cinco preguntas antes de enviar la encuesta.',
      );
    }

    try {
      await sbClient.rpc<dynamic>(
        'submit_initial_survey',
        params: <String, dynamic>{
          'p_profile_id': userId,
          'p_training_goal_id': draft.selectedGoal!.id,
          'p_current_fitness_level': draft.fitnessLevel!.name,
          'p_training_type_preference': draft.trainingType!.name,
          'p_weight': draft.weightKg,
          'p_height': draft.heightMeters,
          'p_weekly_days_available': draft.weeklyDaysAvailable,
        },
      );
    } on sb.PostgrestException {
      throw const OnboardingFailure(
        isPendingBackend: true,
        message: 'No pudimos confirmar el registro de tu encuesta inicial en el backend.',
      );
    }
  }
}
