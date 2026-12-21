import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_failure.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_models.dart';
import 'package:uts_powerzone/features/access/domain/repositories/access_repository.dart';
import 'package:uts_powerzone/features/access/domain/services/device_access_services.dart';
import 'package:uts_powerzone/features/access/domain/usecases/access_usecases.dart';
import 'package:uts_powerzone/features/access/presentation/providers/access_providers.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/schedules/presentation/providers/schedules_providers.dart';

/// Estado completo de la vista de Acceso QR y geolocalizacion del estudiante.
@immutable
class AccessUiState {
  const AccessUiState({
    this.isLoadingOverview = false,
    this.isRequestingPass = false,
    this.isClosingSession = false,
    this.awaitingLocationRationale = false,
    this.overview,
    this.overviewFailure,
    this.locationStatus = LocationReadinessStatus.notRequested,
    this.locationMessage,
    this.activePass,
    this.isPassExpired = false,
    this.passRemaining = Duration.zero,
    this.requestFailure,
    this.isLoadingHistory = false,
    this.isLoadingMoreHistory = false,
    this.historyItems = const <AttendanceHistoryRecord>[],
    this.historyPage = 0,
    this.historyHasMore = false,
    this.historyFailure,
    this.sessionElapsed = Duration.zero,
    this.feedbackMessage,
  });

  final bool isLoadingOverview;
  final bool isRequestingPass;
  final bool isClosingSession;
  final bool awaitingLocationRationale;
  final AccessOverviewSnapshot? overview;
  final AccessFailure? overviewFailure;
  final LocationReadinessStatus locationStatus;
  final String? locationMessage;
  final AccessQrPass? activePass;
  final bool isPassExpired;
  final Duration passRemaining;
  final AccessFailure? requestFailure;
  final bool isLoadingHistory;
  final bool isLoadingMoreHistory;
  final List<AttendanceHistoryRecord> historyItems;
  final int historyPage;
  final bool historyHasMore;
  final AccessFailure? historyFailure;
  final Duration sessionElapsed;
  final String? feedbackMessage;

  bool get hasValidVisiblePass => activePass != null && !isPassExpired;

  AccessUiState copyWith({
    bool? isLoadingOverview,
    bool? isRequestingPass,
    bool? isClosingSession,
    bool? awaitingLocationRationale,
    AccessOverviewSnapshot? overview,
    AccessFailure? overviewFailure,
    bool clearOverviewFailure = false,
    LocationReadinessStatus? locationStatus,
    String? locationMessage,
    bool clearLocationMessage = false,
    AccessQrPass? activePass,
    bool clearActivePass = false,
    bool? isPassExpired,
    Duration? passRemaining,
    AccessFailure? requestFailure,
    bool clearRequestFailure = false,
    bool? isLoadingHistory,
    bool? isLoadingMoreHistory,
    List<AttendanceHistoryRecord>? historyItems,
    int? historyPage,
    bool? historyHasMore,
    AccessFailure? historyFailure,
    bool clearHistoryFailure = false,
    Duration? sessionElapsed,
    String? feedbackMessage,
    bool clearFeedbackMessage = false,
  }) {
    return AccessUiState(
      isLoadingOverview: isLoadingOverview ?? this.isLoadingOverview,
      isRequestingPass: isRequestingPass ?? this.isRequestingPass,
      isClosingSession: isClosingSession ?? this.isClosingSession,
      awaitingLocationRationale:
          awaitingLocationRationale ?? this.awaitingLocationRationale,
      overview: overview ?? this.overview,
      overviewFailure: clearOverviewFailure
          ? null
          : (overviewFailure ?? this.overviewFailure),
      locationStatus: locationStatus ?? this.locationStatus,
      locationMessage: clearLocationMessage
          ? null
          : (locationMessage ?? this.locationMessage),
      activePass: clearActivePass ? null : (activePass ?? this.activePass),
      isPassExpired: isPassExpired ?? this.isPassExpired,
      passRemaining: passRemaining ?? this.passRemaining,
      requestFailure: clearRequestFailure
          ? null
          : (requestFailure ?? this.requestFailure),
      isLoadingHistory: isLoadingHistory ?? this.isLoadingHistory,
      isLoadingMoreHistory: isLoadingMoreHistory ?? this.isLoadingMoreHistory,
      historyItems: historyItems ?? this.historyItems,
      historyPage: historyPage ?? this.historyPage,
      historyHasMore: historyHasMore ?? this.historyHasMore,
      historyFailure: clearHistoryFailure
          ? null
          : (historyFailure ?? this.historyFailure),
      sessionElapsed: sessionElapsed ?? this.sessionElapsed,
      feedbackMessage: clearFeedbackMessage
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
    );
  }
}

/// Controlador MVVM del flujo de Acceso QR, ubicacion bajo demanda e historial.
class AccessController extends Notifier<AccessUiState> {
  static const int _historyPageSize = 5;

  Timer? _ticker;
  String? _loadedForUserId;
  bool _isDisposed = false;

  @override
  AccessUiState build() {
    _isDisposed = false;
    final AuthState authState = ref.watch(authControllerProvider);
    ref.watch(accessRepositoryProvider);

    ref.listen<int>(demoSchedulesRevisionProvider, (int? prev, int next) {
      if (prev != null && prev != next && !_isDisposed) {
        _stopTicker();
        state = state.copyWith(clearActivePass: true, isPassExpired: false);
        Future<void>.microtask(() {
          if (!_isDisposed) {
            refreshOverview();
          }
        });
      }
    });

    ref.onDispose(() {
      _isDisposed = true;
      _stopTicker();
    });

    final String userId = authState.user?.id ?? authState.session?.userId ?? '';
    if (!authState.hasVerifiedAccess || userId.isEmpty) {
      _loadedForUserId = null;
      _stopTicker();
      return const AccessUiState();
    }

    if (_loadedForUserId != userId) {
      _loadedForUserId = userId;
      Future<void>.microtask(() {
        if (!_isDisposed) {
          loadInitial();
        }
      });
    }

    return const AccessUiState(isLoadingOverview: true, isLoadingHistory: true);
  }

  AccessRepository get _repository => ref.read(accessRepositoryProvider);
  LocationAccessService get _locationService =>
      ref.read(locationAccessServiceProvider);
  DateTime Function() get _clock => ref.read(accessClockProvider);

  String get _userId {
    final AuthState authState = ref.read(authControllerProvider);
    return authState.user?.id ?? authState.session?.userId ?? '';
  }

  Future<void> loadInitial() async {
    await Future.wait<void>(<Future<void>>[
      refreshOverview(),
      loadHistory(reset: true),
    ]);
  }

  Future<void> refreshOverview() async {
    final String userId = _userId;
    if (userId.isEmpty) return;

    state = state.copyWith(isLoadingOverview: true, clearOverviewFailure: true);

    try {
      final AccessOverviewSnapshot overview = await FetchAccessOverviewUseCase(
        _repository,
      )(userId: userId);
      if (_isDisposed) return;

      final DateTime now = _clock();
      final Duration sessionElapsed =
          overview.activeSession?.elapsedAt(now) ?? Duration.zero;

      state = state.copyWith(
        isLoadingOverview: false,
        overview: overview,
        sessionElapsed: sessionElapsed,
        clearOverviewFailure: true,
      );
      _syncTicker();
    } on AccessFailure catch (failure) {
      if (_isDisposed) return;
      state = state.copyWith(
        isLoadingOverview: false,
        overviewFailure: failure,
      );
    } catch (_) {
      if (_isDisposed) return;
      state = state.copyWith(
        isLoadingOverview: false,
        overviewFailure: const AccessNetworkFailure(),
      );
    }
  }

  /// Inicia la verificacion de acceso bajo demanda.
  ///
  /// Explica el uso de ubicacion antes de solicitar el permiso al SO cuando
  /// aun no fue concedido; evita solicitudes automaticas o en el login.
  Future<void> beginAccessVerification() async {
    if (state.isRequestingPass ||
        state.locationStatus == LocationReadinessStatus.checking) {
      return;
    }

    final AccessOverviewSnapshot? overview = state.overview;
    if (overview != null && overview.isBackendPending) {
      state = state.copyWith(
        requestFailure: const AccessServiceUnavailableFailure(),
        awaitingLocationRationale: false,
      );
      return;
    }

    state = state.copyWith(
      clearRequestFailure: true,
      clearLocationMessage: true,
      clearFeedbackMessage: true,
      locationStatus: LocationReadinessStatus.checking,
    );

    final LocationReadinessStatus readiness = await _locationService
        .checkReadiness();
    if (_isDisposed) return;

    if (readiness == LocationReadinessStatus.ready) {
      await _captureLocationAndRequestQr();
      return;
    }

    if (readiness == LocationReadinessStatus.denied) {
      state = state.copyWith(
        locationStatus: LocationReadinessStatus.denied,
        awaitingLocationRationale: true,
        locationMessage: 'Solicitamos tu ubicación únicamente en este momento para validar con el servidor que estás en la sede del gimnasio UTS.',
      );
      return;
    }

    state = state.copyWith(
      locationStatus: readiness,
      awaitingLocationRationale: false,
      locationMessage: switch (readiness) {
        LocationReadinessStatus.serviceDisabled => 'Activa los servicios de ubicación del teléfono para comprobar tu cercanía al gimnasio.',
        LocationReadinessStatus.deniedForever => 'El permiso de ubicación está bloqueado. Ábrelo desde los ajustes del sistema para generar tu ingreso.',
        LocationReadinessStatus.unavailableOrInsufficient => 'La ubicación no está disponible en este momento. Intenta nuevamente.',
        _ => null,
      },
    );
  }

  /// Confirma el aviso previo de ubicacion y solicita permiso + lectura GPS.
  Future<void> confirmLocationAndRequestQr() async {
    if (state.isRequestingPass) return;
    state = state.copyWith(awaitingLocationRationale: false);
    await _captureLocationAndRequestQr();
  }

  void dismissLocationRationale() {
    state = state.copyWith(
      awaitingLocationRationale: false,
      locationStatus: LocationReadinessStatus.notRequested,
      clearLocationMessage: true,
    );
  }

  Future<void> _captureLocationAndRequestQr() async {
    final String userId = _userId;
    if (userId.isEmpty || state.isRequestingPass) return;

    state = state.copyWith(
      isRequestingPass: true,
      locationStatus: LocationReadinessStatus.checking,
      clearRequestFailure: true,
      clearLocationMessage: true,
    );

    final LocationCheckResult locationResult = await _locationService
        .requestPermissionAndCaptureFix();
    if (_isDisposed) return;

    if (locationResult.status != LocationReadinessStatus.ready ||
        locationResult.fix == null) {
      state = state.copyWith(
        isRequestingPass: false,
        locationStatus: locationResult.status,
        locationMessage: locationResult.message,
      );
      return;
    }

    try {
      final AccessQrPass pass = await RequestAccessQrUseCase(_repository)(
        userId: userId,
        locationFix: locationResult.fix!,
        reservationId: state.overview?.activeReservation?.reservationId,
      );
      if (_isDisposed) return;

      final DateTime now = _clock();
      final bool expired = pass.isExpiredAt(now);
      state = state.copyWith(
        isRequestingPass: false,
        locationStatus: LocationReadinessStatus.ready,
        activePass: pass,
        isPassExpired: expired,
        passRemaining: pass.remainingAt(now),
        clearRequestFailure: true,
      );
      _syncTicker();
    } on AccessFailure catch (failure) {
      if (_isDisposed) return;
      state = state.copyWith(
        isRequestingPass: false,
        locationStatus: LocationReadinessStatus.ready,
        requestFailure: failure,
      );
    } catch (_) {
      if (_isDisposed) return;
      state = state.copyWith(
        isRequestingPass: false,
        locationStatus: LocationReadinessStatus.ready,
        requestFailure: const AccessNetworkFailure(),
      );
    }
  }

  /// Renueva un pase vencido o solicita uno actualizado bajo demanda.
  Future<void> renewQrPass() async {
    if (state.isRequestingPass) return;
    state = state.copyWith(
      clearActivePass: true,
      isPassExpired: false,
      passRemaining: Duration.zero,
    );
    await beginAccessVerification();
  }

  Future<void> openSystemAppSettings() => _locationService.openAppSettings();

  Future<void> openSystemLocationSettings() =>
      _locationService.openLocationSettings();

  Future<void> loadHistory({bool reset = false}) async {
    final String userId = _userId;
    if (userId.isEmpty) return;
    if (!reset && (state.isLoadingMoreHistory || !state.historyHasMore)) {
      return;
    }

    final int nextPage = reset ? 0 : state.historyPage + 1;
    state = state.copyWith(
      isLoadingHistory: reset,
      isLoadingMoreHistory: !reset,
      clearHistoryFailure: true,
    );

    try {
      final AttendanceHistoryPage page = await FetchAttendanceHistoryUseCase(
        _repository,
      )(userId: userId, page: nextPage, pageSize: _historyPageSize);
      if (_isDisposed) return;

      final List<AttendanceHistoryRecord> merged = reset
          ? page.items
          : <AttendanceHistoryRecord>[...state.historyItems, ...page.items];

      state = state.copyWith(
        isLoadingHistory: false,
        isLoadingMoreHistory: false,
        historyItems: merged,
        historyPage: page.page,
        historyHasMore: page.hasMore,
        clearHistoryFailure: true,
      );
    } on AccessFailure catch (failure) {
      if (_isDisposed) return;
      state = state.copyWith(
        isLoadingHistory: false,
        isLoadingMoreHistory: false,
        historyFailure: failure,
      );
    } catch (_) {
      if (_isDisposed) return;
      state = state.copyWith(
        isLoadingHistory: false,
        isLoadingMoreHistory: false,
        historyFailure: const AccessNetworkFailure(),
      );
    }
  }

  /// Registra salida confirmada unicamente cuando el origen autorizado lo soporta.
  Future<void> registerConfirmedExit() async {
    final String userId = _userId;
    final ActiveAttendanceSession? active = state.overview?.activeSession;
    if (userId.isEmpty || active == null || state.isClosingSession) return;

    state = state.copyWith(
      isClosingSession: true,
      clearRequestFailure: true,
      clearFeedbackMessage: true,
    );

    try {
      await RegisterConfirmedExitUseCase(_repository)(
        userId: userId,
        sessionId: active.sessionId,
      );
      if (_isDisposed) return;

      state = state.copyWith(
        isClosingSession: false,
        clearActivePass: true,
        isPassExpired: false,
        passRemaining: Duration.zero,
        sessionElapsed: Duration.zero,
        feedbackMessage: 'Salida registrada correctamente.',
      );
      await loadInitial();
    } on AccessFailure catch (failure) {
      if (_isDisposed) return;
      state = state.copyWith(isClosingSession: false, requestFailure: failure);
    } catch (_) {
      if (_isDisposed) return;
      state = state.copyWith(
        isClosingSession: false,
        requestFailure: const AccessNetworkFailure(),
      );
    }
  }

  /// Reevalua expiracion del pase QR, permisos de ubicacion y estado al volver
  /// desde ajustes del sistema o segundo plano.
  Future<void> onAppResumed() async {
    if (_isDisposed || _userId.isEmpty) return;

    final DateTime now = _clock();
    final AccessQrPass? pass = state.activePass;
    if (pass != null) {
      final bool expired = pass.isExpiredAt(now);
      state = state.copyWith(
        isPassExpired: expired,
        passRemaining: pass.remainingAt(now),
      );
    }

    if (state.locationStatus != LocationReadinessStatus.notRequested) {
      final LocationReadinessStatus readiness = await _locationService
          .checkReadiness();
      if (_isDisposed) return;
      state = state.copyWith(
        locationStatus: readiness,
        clearLocationMessage: readiness == LocationReadinessStatus.ready,
      );
    }

    await refreshOverview();
  }

  void _syncTicker() {
    final bool needsTick =
        (state.activePass != null && !state.isPassExpired) ||
        state.overview?.activeSession != null;

    if (!needsTick) {
      _stopTicker();
      return;
    }

    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (_isDisposed) {
        _stopTicker();
        return;
      }
      _onTick();
    });
  }

  void _onTick() {
    final DateTime now = _clock();
    final AccessQrPass? pass = state.activePass;
    final ActiveAttendanceSession? session = state.overview?.activeSession;

    bool passExpired = state.isPassExpired;
    Duration passRemaining = Duration.zero;
    if (pass != null) {
      passExpired = pass.isExpiredAt(now);
      passRemaining = pass.remainingAt(now);
    }

    final Duration sessionElapsed = session?.elapsedAt(now) ?? Duration.zero;

    state = state.copyWith(
      isPassExpired: passExpired,
      passRemaining: passRemaining,
      sessionElapsed: sessionElapsed,
    );

    if ((pass == null || passExpired) && session == null) {
      _stopTicker();
    }
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  void reset() {
    _loadedForUserId = null;
    _stopTicker();
    state = const AccessUiState();
  }
}

final NotifierProvider<AccessController, AccessUiState>
accessControllerProvider = NotifierProvider<AccessController, AccessUiState>(
  AccessController.new,
);
