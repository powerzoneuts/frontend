import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/features/auth/data/repositories/dev_simulated_auth_repository.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_failure.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_session.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/domain/repositories/auth_repository.dart';
import 'package:uts_powerzone/features/auth/domain/usecases/sign_in_with_microsoft_usecase.dart';
import 'package:uts_powerzone/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:uts_powerzone/features/auth/domain/usecases/verify_session_and_authorization_usecase.dart';
import 'package:uts_powerzone/features/auth/presentation/providers/auth_providers.dart';

/// Controlador MVVM de la maquina de estados de autenticacion institucional.
class AuthController extends Notifier<AuthState> {
  AuthRepository? _listenedRepo;
  StreamSubscription<AuthEvent>? _subscription;
  bool _isVerifying = false;

  @override
  AuthState build() {
    ref.watch(appConfigProvider);
    final AuthRepository repository = ref.read(authRepositoryProvider);
    _attachListener(repository);
    ref.onDispose(() {
      unawaited(_subscription?.cancel());
    });

    if (!repository.isConfigured) {
      return AuthState(
        status: AuthStatus.configurationPending,
        failure: const ConfigMissingFailure(),
        isSimulated: repository.isSimulated,
        simulationLabel: repository.simulationLabel,
      );
    }

    Future<void>.microtask(() => verifyCurrentSession());
    return AuthState(
      status: AuthStatus.initializing,
      isSimulated: repository.isSimulated,
      simulationLabel: repository.simulationLabel,
    );
  }

  AuthRepository get _repository {
    final AuthRepository repo = ref.read(authRepositoryProvider);
    _attachListener(repo);
    return repo;
  }

  void _attachListener(AuthRepository repo) {
    if (identical(_listenedRepo, repo)) return;
    _listenedRepo = repo;
    unawaited(_subscription?.cancel());
    _subscription = repo.watchAuthEvents().listen(_handleAuthEvent);
  }

  void _handleAuthEvent(AuthEvent event) {
    switch (event.kind) {
      case AuthEventKind.signedOut:
        state = state.cleared(nextStatus: AuthStatus.unauthenticated);
      case AuthEventKind.signedIn:
      case AuthEventKind.tokenRefreshed:
      case AuthEventKind.userUpdated:
        if (event.session != null) {
          unawaited(verifyCurrentSession(knownSession: event.session));
        }
      case AuthEventKind.initialSession:
        unawaited(verifyCurrentSession(knownSession: event.session));
      case AuthEventKind.authError:
        state = state.cleared(
          nextStatus: AuthStatus.recoverableError,
          failure: event.failure ?? const InvalidCallbackFailure(),
        );
    }
  }

  /// Verifica sesion -> perfil -> roles -> consentimiento -> onboarding (fail-closed).
  Future<void> verifyCurrentSession({AuthSession? knownSession}) async {
    if (_isVerifying) return;
    _isVerifying = true;
    try {
      final AuthRepository repo = _repository;
      if (!repo.isConfigured) {
        state = AuthState(
          status: AuthStatus.configurationPending,
          failure: const ConfigMissingFailure(),
          isSimulated: repo.isSimulated,
          simulationLabel: repo.simulationLabel,
        );
        return;
      }

      state = state.copyWith(
        status: AuthStatus.verifyingSession,
        clearFailure: true,
      );

      final VerifySessionAndAuthorizationUseCase useCase =
          VerifySessionAndAuthorizationUseCase(repo);
      final AuthState verified = await useCase(knownSession: knownSession);
      state = verified;
    } finally {
      _isVerifying = false;
    }
  }

  /// Inicia el flujo externo Microsoft Entra ID (PKCE).
  Future<void> signInWithMicrosoft() async {
    if (state.isBusy) return;

    final AuthRepository repo = _repository;
    if (!repo.isConfigured) {
      state = state.cleared(
        nextStatus: AuthStatus.configurationPending,
        failure: const ConfigMissingFailure(),
        isSimulated: repo.isSimulated,
        simulationLabel: repo.simulationLabel,
      );
      return;
    }

    state = state.copyWith(
      status: AuthStatus.openingExternalAuth,
      clearFailure: true,
    );

    try {
      await SignInWithMicrosoftUseCase(repo)();
      if (repo.isSimulated) {
        await verifyCurrentSession();
        return;
      }
      if (state.status == AuthStatus.openingExternalAuth) {
        state = state.copyWith(status: AuthStatus.awaitingOAuthCallback);
      }
    } on AuthFailure catch (failure) {
      final AuthStatus nextStatus = switch (failure) {
        ConfigMissingFailure() => AuthStatus.configurationPending,
        _ => AuthStatus.recoverableError,
      };
      state = state.cleared(
        nextStatus: nextStatus,
        failure: failure,
        isSimulated: repo.isSimulated,
        simulationLabel: repo.simulationLabel,
      );
    } catch (_) {
      state = state.cleared(
        nextStatus: AuthStatus.recoverableError,
        failure: const BrowserLaunchFailure(),
        isSimulated: repo.isSimulated,
        simulationLabel: repo.simulationLabel,
      );
    }
  }

  /// Activa un escenario DEV y ejecuta verificacion simulada (ignorado en PROD).
  Future<void> runDevScenario(DevAuthScenario scenario) async {
    final AppConfig config = ref.read(appConfigProvider);
    if (!config.enableDevAuthSimulation) return;

    ref.read(devAuthScenarioProvider.notifier).selectScenario(scenario);
    ref.read(devSimulationActiveProvider.notifier).setActive(true);
    ref.read(devSimulatedAuthRepositoryProvider)?.setScenario(scenario);

    final AuthRepository repo = ref.read(authRepositoryProvider);
    if (!repo.isSimulated) return;

    if (scenario == DevAuthScenario.missingConfig) {
      state = AuthState(
        status: AuthStatus.configurationPending,
        failure: const ConfigMissingFailure(),
        isSimulated: true,
        simulationLabel: repo.simulationLabel,
      );
      return;
    }
    if (scenario == DevAuthScenario.expiredSession) {
      await verifyCurrentSession();
      return;
    }
    state = state.copyWith(
      status: AuthStatus.openingExternalAuth,
      clearFailure: true,
      isSimulated: true,
      simulationLabel: repo.simulationLabel,
    );
    try {
      await SignInWithMicrosoftUseCase(repo)();
      await verifyCurrentSession();
    } on AuthFailure catch (failure) {
      state = state.cleared(
        nextStatus: AuthStatus.recoverableError,
        failure: failure,
        isSimulated: true,
        simulationLabel: repo.simulationLabel,
      );
    }
  }

  void updateAuthenticatedProfile(AuthUser updatedUser) {
    if (state.session == null) return;
    state = state.copyWith(user: updatedUser);
  }

  Future<void> signOut() async {
    if (state.status == AuthStatus.signingOut) return;
    state = state.copyWith(status: AuthStatus.signingOut, clearFailure: true);
    await SignOutUseCase(_repository)();
    ref.read(devSimulationActiveProvider.notifier).setActive(false);
    final AuthRepository nextRepo = _repository;
    if (!nextRepo.isConfigured) {
      state = const AuthState(
        status: AuthStatus.configurationPending,
        failure: ConfigMissingFailure(),
      );
      return;
    }
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final NotifierProvider<AuthController, AuthState> authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
