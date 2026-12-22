import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/training/domain/entities/progress_models.dart';
import 'package:uts_powerzone/features/training/domain/entities/training_failure.dart';
import 'package:uts_powerzone/features/training/domain/repositories/progress_repository.dart';
import 'package:uts_powerzone/features/training/presentation/providers/training_providers.dart';

/// Borrador en memoria del formulario de nuevo registro (se limpia al salir).
@immutable
class ProgressFormDraft {
  const ProgressFormDraft({
    this.weightText = '',
    this.waistText = '',
    this.noteText = '',
  });

  final String weightText;
  final String waistText;
  final String noteText;
}

/// Estado completo de la pantalla `Mi progreso` (`RF-35` / `RF-36`).
@immutable
class ProgressUiState {
  const ProgressUiState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.overview,
    this.failure,
    this.submitFailure,
    this.successMessage,
    this.periodFilter = ProgressPeriodFilter.all,
    this.draft = const ProgressFormDraft(),
  });

  final bool isLoading;
  final bool isSubmitting;
  final ProgressOverviewSnapshot? overview;
  final TrainingFailure? failure;
  final TrainingFailure? submitFailure;
  final String? successMessage;
  final ProgressPeriodFilter periodFilter;
  final ProgressFormDraft draft;

  bool get isBackendPending {
    final TrainingFailure? f = failure;
    if (f is TrainingServiceUnavailableFailure && f.isBackendPending) {
      return true;
    }
    return overview?.isBackendPending ?? false;
  }

  ProgressUiState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    ProgressOverviewSnapshot? overview,
    TrainingFailure? failure,
    bool clearFailure = false,
    TrainingFailure? submitFailure,
    bool clearSubmitFailure = false,
    String? successMessage,
    bool clearSuccessMessage = false,
    ProgressPeriodFilter? periodFilter,
    ProgressFormDraft? draft,
  }) {
    return ProgressUiState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      overview: overview ?? this.overview,
      failure: clearFailure ? null : (failure ?? this.failure),
      submitFailure: clearSubmitFailure
          ? null
          : (submitFailure ?? this.submitFailure),
      successMessage: clearSuccessMessage
          ? null
          : (successMessage ?? this.successMessage),
      periodFilter: periodFilter ?? this.periodFilter,
      draft: draft ?? this.draft,
    );
  }
}

/// Controlador MVVM de `Mi progreso` con borrador en sesion y prevencion de
/// doble envio.
class ProgressController extends Notifier<ProgressUiState> {
  String? _loadedForUserId;
  bool _isDisposed = false;

  @override
  ProgressUiState build() {
    _isDisposed = false;
    final AuthState authState = ref.watch(authControllerProvider);
    ref.watch(progressRepositoryProvider);

    ref.onDispose(() {
      _isDisposed = true;
    });

    final String userId = authState.user?.id ?? authState.session?.userId ?? '';
    if (!authState.hasVerifiedAccess || userId.isEmpty) {
      _loadedForUserId = null;
      return const ProgressUiState();
    }

    if (_loadedForUserId != userId) {
      _loadedForUserId = userId;
      Future<void>.microtask(() {
        if (!_isDisposed) {
          refresh();
        }
      });
    }

    return const ProgressUiState();
  }

  void setPeriodFilter(ProgressPeriodFilter filter) {
    state = state.copyWith(periodFilter: filter);
  }

  void updateDraft({String? weightText, String? waistText, String? noteText}) {
    state = state.copyWith(
      draft: ProgressFormDraft(
        weightText: weightText ?? state.draft.weightText,
        waistText: waistText ?? state.draft.waistText,
        noteText: noteText ?? state.draft.noteText,
      ),
    );
  }

  void clearFeedback() {
    state = state.copyWith(clearSubmitFailure: true, clearSuccessMessage: true);
  }

  Future<void> refresh() async {
    final AuthState auth = ref.read(authControllerProvider);
    final String userId = auth.user?.id ?? auth.session?.userId ?? '';
    if (userId.isEmpty) return;

    state = state.copyWith(isLoading: true, clearFailure: true);
    final ProgressRepository repo = ref.read(progressRepositoryProvider);
    try {
      final ProgressOverviewSnapshot snapshot = await repo
          .fetchProgressOverview(userId: userId);
      if (_isDisposed) return;
      state = state.copyWith(
        isLoading: false,
        overview: snapshot,
        clearFailure: true,
      );
    } on TrainingFailure catch (failure) {
      if (_isDisposed) return;
      state = state.copyWith(isLoading: false, failure: failure);
    } catch (_) {
      if (_isDisposed) return;
      state = state.copyWith(
        isLoading: false,
        failure: const TrainingNetworkFailure(
          message: 'No pudimos consultar tu progreso físico en este momento.',
        ),
      );
    }
  }

  Future<bool> submitRecord(NewProgressRecordInput input) async {
    if (state.isSubmitting) return false;
    final AuthState auth = ref.read(authControllerProvider);
    final String userId = auth.user?.id ?? auth.session?.userId ?? '';
    if (userId.isEmpty) return false;

    state = state.copyWith(
      isSubmitting: true,
      clearSubmitFailure: true,
      clearSuccessMessage: true,
    );
    final ProgressRepository repo = ref.read(progressRepositoryProvider);
    try {
      await repo.createProgressRecord(userId: userId, input: input);
      if (_isDisposed) return false;
      state = state.copyWith(
        isSubmitting: false,
        draft: const ProgressFormDraft(),
        successMessage: 'Registro guardado correctamente.',
        clearSubmitFailure: true,
      );
      await refresh();
      return true;
    } on TrainingFailure catch (failure) {
      if (_isDisposed) return false;
      state = state.copyWith(isSubmitting: false, submitFailure: failure);
      return false;
    } catch (_) {
      if (_isDisposed) return false;
      state = state.copyWith(
        isSubmitting: false,
        submitFailure: const TrainingNetworkFailure(
          message: 'No pudimos guardar el registro. Tus datos permanecen en el borrador para reintentar.',
        ),
      );
      return false;
    }
  }
}

final NotifierProvider<ProgressController, ProgressUiState>
progressControllerProvider =
    NotifierProvider<ProgressController, ProgressUiState>(
      ProgressController.new,
    );
