import 'package:flutter/foundation.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/onboarding/domain/entities/consent_policy.dart';
import 'package:uts_powerzone/features/onboarding/domain/entities/initial_survey.dart';

/// Error tipado del proceso de onboarding inicial.
@immutable
class OnboardingFailure {
  const OnboardingFailure({
    required this.message,
    this.isPendingBackend = false,
  });

  final String message;
  final bool isPendingBackend;
}

/// Contrato de repositorio para consentimiento, perfil inicial y encuesta.
abstract interface class OnboardingRepository {
  Future<ConsentPolicy> fetchConsentPolicy();

  Future<void> acceptConsent({
    required String userId,
    required String policyVersion,
  });

  /// Solo permite actualizar el telefono dentro del perfil inicial.
  Future<AuthUser> updatePhone({required String userId, required String phone});

  Future<List<TrainingGoalOption>> fetchTrainingGoals();

  Future<int> fetchMaxWeeklySchedules();

  Future<void> submitInitialSurvey({
    required String userId,
    required InitialSurveyDraft draft,
  });
}
