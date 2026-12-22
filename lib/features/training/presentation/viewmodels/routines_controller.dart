import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/training/domain/entities/routine_models.dart';
import 'package:uts_powerzone/features/training/domain/entities/training_failure.dart';
import 'package:uts_powerzone/features/training/domain/repositories/routines_repository.dart';
import 'package:uts_powerzone/features/training/presentation/providers/training_providers.dart';

/// Estado de la pantalla `Mi rutina` (`RF-34`).
@immutable
class RoutinesUiState {
  const RoutinesUiState({this.isLoading = false, this.plan, this.failure});

  final bool isLoading;
  final DailyRoutinePlan? plan;
  final TrainingFailure? failure;

  bool get isBackendPending {
    final TrainingFailure? f = failure;
    if (f is TrainingServiceUnavailableFailure && f.isBackendPending) {
      return true;
    }
    return plan?.isBackendPending ?? false;
  }

  RoutinesUiState copyWith({
    bool? isLoading,
    DailyRoutinePlan? plan,
    TrainingFailure? failure,
    bool clearFailure = false,
  }) {
    return RoutinesUiState(
      isLoading: isLoading ?? this.isLoading,
      plan: plan ?? this.plan,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}

/// Controlador MVVM de `Mi rutina` con limpieza de estado al cerrar sesion.
class RoutinesController extends Notifier<RoutinesUiState> {
  String? _loadedForUserId;
  bool _isDisposed = false;

  @override
  RoutinesUiState build() {
    _isDisposed = false;
    final AuthState authState = ref.watch(authControllerProvider);
    ref.watch(routinesRepositoryProvider);

    ref.onDispose(() {
      _isDisposed = true;
    });

    final String userId = authState.user?.id ?? authState.session?.userId ?? '';
    if (!authState.hasVerifiedAccess || userId.isEmpty) {
      _loadedForUserId = null;
      return const RoutinesUiState();
    }

    if (_loadedForUserId != userId) {
      _loadedForUserId = userId;
      Future<void>.microtask(() {
        if (!_isDisposed) {
          refresh();
        }
      });
    }

    return const RoutinesUiState();
  }

  Future<void> refresh() async {
    final AuthState auth = ref.read(authControllerProvider);
    final String userId = auth.user?.id ?? auth.session?.userId ?? '';
    if (userId.isEmpty) return;

    state = state.copyWith(isLoading: true, clearFailure: true);
    final RoutinesRepository repo = ref.read(routinesRepositoryProvider);
    try {
      final DailyRoutinePlan plan = await repo.fetchDailyRoutine(
        userId: userId,
      );
      if (_isDisposed) return;
      state = state.copyWith(isLoading: false, plan: plan, clearFailure: true);
    } on TrainingFailure catch (failure) {
      if (_isDisposed) return;
      state = state.copyWith(isLoading: false, failure: failure);
    } catch (_) {
      if (_isDisposed) return;
      state = state.copyWith(
        isLoading: false,
        failure: const TrainingNetworkFailure(
          message: 'No pudimos consultar tu rutina en este momento.',
        ),
      );
    }
  }
}

final NotifierProvider<RoutinesController, RoutinesUiState>
routinesControllerProvider =
    NotifierProvider<RoutinesController, RoutinesUiState>(
      RoutinesController.new,
    );
