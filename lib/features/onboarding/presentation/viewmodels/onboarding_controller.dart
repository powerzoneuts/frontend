import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/security/input_sanitizers.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/presentation/providers/auth_providers.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/onboarding/domain/entities/consent_policy.dart';
import 'package:uts_powerzone/features/onboarding/domain/entities/initial_survey.dart';
import 'package:uts_powerzone/features/onboarding/domain/repositories/onboarding_repository.dart';

/// Estado de presentacion para el flujo guiado de onboarding (consentimiento,
/// perfil inicial y encuesta de hasta cinco preguntas).
@immutable
class OnboardingState {
  const OnboardingState({
    this.policy,
    this.consentChecked = false,
    this.trainingGoals = const <TrainingGoalOption>[],
    this.maxWeeklySchedules = InitialSurveyDraft.defaultMaxWeeklyDays,
    this.currentQuestionIndex = 0,
    this.draft = const InitialSurveyDraft(),
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.isPendingBackend = false,
    this.surveySubmitted = false,
  });

  final ConsentPolicy? policy;
  final bool consentChecked;
  final List<TrainingGoalOption> trainingGoals;
  final int maxWeeklySchedules;
  final int currentQuestionIndex;
  final InitialSurveyDraft draft;
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final bool isPendingBackend;
  final bool surveySubmitted;

  OnboardingState copyWith({
    ConsentPolicy? policy,
    bool? consentChecked,
    List<TrainingGoalOption>? trainingGoals,
    int? maxWeeklySchedules,
    int? currentQuestionIndex,
    InitialSurveyDraft? draft,
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    bool? isPendingBackend,
    bool? surveySubmitted,
  }) {
    return OnboardingState(
      policy: policy ?? this.policy,
      consentChecked: consentChecked ?? this.consentChecked,
      trainingGoals: trainingGoals ?? this.trainingGoals,
      maxWeeklySchedules: maxWeeklySchedules ?? this.maxWeeklySchedules,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      draft: draft ?? this.draft,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isPendingBackend: isPendingBackend ?? this.isPendingBackend,
      surveySubmitted: surveySubmitted ?? this.surveySubmitted,
    );
  }
}

class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() {
    ref.watch(onboardingRepositoryProvider);
    return const OnboardingState();
  }

  OnboardingRepository get _repo => ref.read(onboardingRepositoryProvider);

  Future<void> loadConsentPolicy() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final ConsentPolicy policy = await _repo.fetchConsentPolicy();
      state = state.copyWith(policy: policy, isLoading: false);
    } on OnboardingFailure catch (failure) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
        isPendingBackend: failure.isPendingBackend,
      );
    }
  }

  void setConsentChecked(bool checked) {
    state = state.copyWith(consentChecked: checked, clearError: true);
  }

  Future<bool> submitConsent() async {
    if (state.isSubmitting) return false;
    final AuthState authState = ref.read(authControllerProvider);
    final String? userId = authState.session?.userId;
    final ConsentPolicy? policy = state.policy;
    if (userId == null || policy == null) return false;

    if (!state.consentChecked) {
      state = state.copyWith(
        errorMessage: 'Debes aceptar expresamente el tratamiento de datos para continuar.',
      );
      return false;
    }

    state = state.copyWith(
      isSubmitting: true,
      clearError: true,
      isPendingBackend: false,
    );
    try {
      await _repo.acceptConsent(userId: userId, policyVersion: policy.version);
      await ref.read(authControllerProvider.notifier).verifyCurrentSession();
      state = state.copyWith(isSubmitting: false);
      return true;
    } on OnboardingFailure catch (failure) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: failure.message,
        isPendingBackend: failure.isPendingBackend,
      );
      return false;
    }
  }

  Future<bool> saveInitialPhone(String rawPhone) async {
    if (state.isSubmitting) return false;
    final String? validationError = InputSanitizers.validatePhone(rawPhone);
    if (validationError != null) {
      state = state.copyWith(errorMessage: validationError);
      return false;
    }

    final String? userId = ref.read(authControllerProvider).session?.userId;
    if (userId == null) return false;

    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final AuthUser updated = await _repo.updatePhone(
        userId: userId,
        phone: rawPhone.trim(),
      );
      ref
          .read(authControllerProvider.notifier)
          .updateAuthenticatedProfile(updated);
      state = state.copyWith(isSubmitting: false);
      return true;
    } on OnboardingFailure catch (failure) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: failure.message,
        isPendingBackend: failure.isPendingBackend,
      );
      return false;
    }
  }

  Future<void> loadSurveyCatalog() async {
    if (state.trainingGoals.isNotEmpty && !state.isLoading) return;
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      isPendingBackend: false,
    );
    try {
      final List<TrainingGoalOption> goals = await _repo.fetchTrainingGoals();
      final int maxDays = await _repo.fetchMaxWeeklySchedules();
      state = state.copyWith(
        trainingGoals: goals
            .where((TrainingGoalOption g) => g.isActive)
            .toList(),
        maxWeeklySchedules: maxDays,
        isLoading: false,
      );
    } on OnboardingFailure catch (failure) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
        isPendingBackend: failure.isPendingBackend,
      );
    }
  }

  void selectGoal(TrainingGoalOption goal) {
    state = state.copyWith(
      draft: state.draft.copyWith(selectedGoal: goal),
      clearError: true,
    );
  }

  void selectFitnessLevel(FitnessLevel level) {
    state = state.copyWith(
      draft: state.draft.copyWith(fitnessLevel: level),
      clearError: true,
    );
  }

  void selectTrainingType(TrainingTypePreference type) {
    state = state.copyWith(
      draft: state.draft.copyWith(trainingType: type),
      clearError: true,
    );
  }

  bool updateBodyMeasures({
    required String rawWeight,
    required String rawHeightCm,
  }) {
    final String? weightErr = InputSanitizers.validateWeightKg(rawWeight);
    if (weightErr != null) {
      state = state.copyWith(errorMessage: weightErr);
      return false;
    }
    final String? heightErr = InputSanitizers.validateHeightCm(rawHeightCm);
    if (heightErr != null) {
      state = state.copyWith(errorMessage: heightErr);
      return false;
    }
    final double weight = InputSanitizers.parseColombianDecimal(rawWeight)!;
    final double heightCm = InputSanitizers.parseColombianDecimal(rawHeightCm)!;
    state = state.copyWith(
      draft: state.draft.copyWith(weightKg: weight, heightCm: heightCm),
      clearError: true,
    );
    return true;
  }

  void selectWeeklyDays(int days) {
    state = state.copyWith(
      draft: state.draft.copyWith(weeklyDaysAvailable: days),
      clearError: true,
    );
  }

  void nextQuestion() {
    if (!state.draft.isStepComplete(state.currentQuestionIndex)) {
      state = state.copyWith(
        errorMessage: 'Selecciona o completa una respuesta para continuar.',
      );
      return;
    }
    if (state.currentQuestionIndex < InitialSurveyDraft.maxQuestions - 1) {
      state = state.copyWith(
        currentQuestionIndex: state.currentQuestionIndex + 1,
        clearError: true,
      );
    }
  }

  void previousQuestion() {
    if (state.currentQuestionIndex > 0) {
      state = state.copyWith(
        currentQuestionIndex: state.currentQuestionIndex - 1,
        clearError: true,
      );
    }
  }

  Future<bool> submitSurvey() async {
    if (state.isSubmitting || state.surveySubmitted) return false;
    final String? userId = ref.read(authControllerProvider).session?.userId;
    if (userId == null) return false;

    if (!state.draft.isAllComplete) {
      state = state.copyWith(
        errorMessage: 'Completa todas las preguntas antes de enviar.',
      );
      return false;
    }

    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      await _repo.submitInitialSurvey(userId: userId, draft: state.draft);
      state = state.copyWith(isSubmitting: false, surveySubmitted: true);
      await ref.read(authControllerProvider.notifier).verifyCurrentSession();
      return true;
    } on OnboardingFailure catch (failure) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: failure.message,
        isPendingBackend: failure.isPendingBackend,
      );
      return false;
    }
  }

  void resetSessionDraft() {
    state = const OnboardingState();
  }
}

final NotifierProvider<OnboardingController, OnboardingState>
onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(
      OnboardingController.new,
    );
