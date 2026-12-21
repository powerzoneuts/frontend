import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_failure.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_models.dart';
import 'package:uts_powerzone/features/access/domain/repositories/access_repository.dart';
import 'package:uts_powerzone/features/access/domain/services/device_access_services.dart';
import 'package:uts_powerzone/features/access/domain/usecases/access_usecases.dart';
import 'package:uts_powerzone/features/access/presentation/providers/access_providers.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/domain/entities/user_role.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';

/// Estado del escaner de porteria reservado exclusivamente para rol autorizado.
@immutable
class ScannerUiState {
  const ScannerUiState({
    this.cameraStatus = CameraReadinessStatus.notRequested,
    this.awaitingCameraRationale = false,
    this.isProcessing = false,
    this.torchEnabled = false,
    this.decision,
    this.failure,
    this.lastProcessedPayload,
  });

  final CameraReadinessStatus cameraStatus;
  final bool awaitingCameraRationale;
  final bool isProcessing;
  final bool torchEnabled;
  final QrValidationDecision? decision;
  final AccessFailure? failure;
  final String? lastProcessedPayload;

  bool get canReadFrames =>
      cameraStatus == CameraReadinessStatus.ready &&
      !isProcessing &&
      decision == null &&
      failure == null;

  ScannerUiState copyWith({
    CameraReadinessStatus? cameraStatus,
    bool? awaitingCameraRationale,
    bool? isProcessing,
    bool? torchEnabled,
    QrValidationDecision? decision,
    bool clearDecision = false,
    AccessFailure? failure,
    bool clearFailure = false,
    String? lastProcessedPayload,
    bool clearLastPayload = false,
  }) {
    return ScannerUiState(
      cameraStatus: cameraStatus ?? this.cameraStatus,
      awaitingCameraRationale:
          awaitingCameraRationale ?? this.awaitingCameraRationale,
      isProcessing: isProcessing ?? this.isProcessing,
      torchEnabled: torchEnabled ?? this.torchEnabled,
      decision: clearDecision ? null : (decision ?? this.decision),
      failure: clearFailure ? null : (failure ?? this.failure),
      lastProcessedPayload: clearLastPayload
          ? null
          : (lastProcessedPayload ?? this.lastProcessedPayload),
    );
  }
}

/// Controlador del escaner QR de porteria para entrenador/administrador.
class ScannerController extends Notifier<ScannerUiState> {
  bool _isDisposed = false;

  @override
  ScannerUiState build() {
    _isDisposed = false;
    ref.watch(authControllerProvider);
    ref.watch(accessRepositoryProvider);
    ref.onDispose(() {
      _isDisposed = true;
    });
    return const ScannerUiState();
  }

  CameraPermissionService get _cameraService =>
      ref.read(cameraPermissionServiceProvider);
  AccessRepository get _repository => ref.read(accessRepositoryProvider);

  Future<void> checkCameraReadiness() async {
    final CameraReadinessStatus status = await _cameraService.checkStatus();
    if (_isDisposed) return;
    state = state.copyWith(
      cameraStatus: status,
      awaitingCameraRationale: false,
    );
  }

  Future<void> beginCameraActivation() async {
    final CameraReadinessStatus current = await _cameraService.checkStatus();
    if (_isDisposed) return;
    if (current == CameraReadinessStatus.ready) {
      state = state.copyWith(
        cameraStatus: CameraReadinessStatus.ready,
        awaitingCameraRationale: false,
      );
      return;
    }
    if (current == CameraReadinessStatus.deniedForever ||
        current == CameraReadinessStatus.unavailable) {
      state = state.copyWith(
        cameraStatus: current,
        awaitingCameraRationale: false,
      );
      return;
    }
    state = state.copyWith(
      cameraStatus: current,
      awaitingCameraRationale: true,
    );
  }

  Future<void> confirmCameraPermissionRequest() async {
    state = state.copyWith(
      awaitingCameraRationale: false,
      cameraStatus: CameraReadinessStatus.checking,
    );
    final CameraReadinessStatus result = await _cameraService
        .requestPermission();
    if (_isDisposed) return;
    state = state.copyWith(cameraStatus: result);
  }

  Future<void> openAppSettings() => _cameraService.openAppSettings();

  void toggleTorch() {
    state = state.copyWith(torchEnabled: !state.torchEnabled);
  }

  /// Procesa una lectura QR evitando duplicados simultaneos o repetidos.
  Future<void> onQrDetected(String rawValue) async {
    final String normalized = rawValue.trim();
    if (normalized.isEmpty) return;
    if (state.isProcessing || state.decision != null || state.failure != null) {
      return;
    }
    if (state.lastProcessedPayload == normalized) {
      return;
    }

    final AuthState authState = ref.read(authControllerProvider);
    final UserRole? role = authState.activeRole;
    final String userId = authState.user?.id ?? authState.session?.userId ?? '';

    if (!authState.hasVerifiedAccess ||
        userId.isEmpty ||
        (role != UserRole.trainer && role != UserRole.admin)) {
      state = state.copyWith(
        failure: const AccessRejectedFailure(
          reason: AccessRejectionReason.unauthorizedRole,
          message: 'Tu rol actual no tiene autorización para validar ingresos en portería.',
        ),
      );
      return;
    }

    state = state.copyWith(
      isProcessing: true,
      lastProcessedPayload: normalized,
      clearDecision: true,
      clearFailure: true,
    );

    try {
      final QrValidationDecision decision = await ValidateScannedQrUseCase(
        _repository,
      )(trainerUserId: userId, rawQrPayload: normalized);
      if (_isDisposed) return;
      state = state.copyWith(isProcessing: false, decision: decision);
    } on AccessFailure catch (failure) {
      if (_isDisposed) return;
      state = state.copyWith(isProcessing: false, failure: failure);
    } catch (_) {
      if (_isDisposed) return;
      state = state.copyWith(
        isProcessing: false,
        failure: const AccessNetworkFailure(),
      );
    }
  }

  void prepareNextScan() {
    state = state.copyWith(
      clearDecision: true,
      clearFailure: true,
      clearLastPayload: true,
      isProcessing: false,
    );
  }

  Future<void> onAppResumed() async {
    if (_isDisposed) return;
    await checkCameraReadiness();
  }
}

final NotifierProvider<ScannerController, ScannerUiState>
scannerControllerProvider = NotifierProvider<ScannerController, ScannerUiState>(
  ScannerController.new,
);
