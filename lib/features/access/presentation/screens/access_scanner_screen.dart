import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_failure.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_models.dart';
import 'package:uts_powerzone/features/access/presentation/viewmodels/scanner_controller.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

typedef ScannerPreviewWidgetBuilder = Widget Function(
  BuildContext context,
  bool torchEnabled,
  ValueChanged<String> onCodeDetected,
);

/// Permite sustituir la vista nativa de camara en pruebas de widget aisladas.
final Provider<ScannerPreviewWidgetBuilder?> scannerPreviewBuilderProvider =
    Provider<ScannerPreviewWidgetBuilder?>((Ref ref) => null);

/// Pantalla de validacion QR en porteria reservada exclusivamente para
/// entrenadores y administradores autorizados (`RF-14`, `RF-19`).
class AccessScannerScreen extends ConsumerStatefulWidget {
  const AccessScannerScreen({super.key});

  @override
  ConsumerState<AccessScannerScreen> createState() =>
      _AccessScannerScreenState();
}

class _AccessScannerScreenState extends ConsumerState<AccessScannerScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          ref.read(scannerControllerProvider.notifier).checkCameraReadiness(),
        );
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(scannerControllerProvider.notifier).onAppResumed());
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppConfig config = ref.watch(appConfigProvider);
    final ScannerUiState state = ref.watch(scannerControllerProvider);
    final ScannerController controller = ref.read(
      scannerControllerProvider.notifier,
    );
    final ScannerPreviewWidgetBuilder? customPreview = ref.watch(
      scannerPreviewBuilderProvider,
    );
    final bool isDemo = config.demoMode && config.enableDevAuthSimulation;

    return PzScaffold(
      scrollable: true,
      appBar: PzTopBar(
        title: 'Escáner de portería',
        showBackButton: true,
        actions: <Widget>[
          if (state.cameraStatus == CameraReadinessStatus.ready)
            PzIconButton(
              icon: state.torchEnabled
                  ? Icons.flash_on_rounded
                  : Icons.flash_off_rounded,
              tooltip: state.torchEnabled
                  ? 'Apagar linterna'
                  : 'Encender linterna',
              isSelected: state.torchEnabled,
              onPressed: () => controller.toggleTorch(),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (state.awaitingCameraRationale)
            _CameraRationaleView(
              onConfirm: () => controller.confirmCameraPermissionRequest(),
            )
          else if (state.cameraStatus != CameraReadinessStatus.ready)
            _CameraPermissionStateView(
              status: state.cameraStatus,
              onActivate: () => controller.beginCameraActivation(),
              onOpenSettings: () => controller.openAppSettings(),
            )
          else ...<Widget>[
            _CameraViewportFrame(
              canReadFrames: state.canReadFrames,
              torchEnabled: state.torchEnabled,
              customPreview: customPreview,
              onCodeDetected: (String code) => controller.onQrDetected(code),
            ),
            const SizedBox(height: AppSpacing.s16),
            const PzInfoCard(
              title: 'Alinea el código dentro del marco',
              description: 'Cada lectura se valida una sola vez ante el servidor para prevenir registros duplicados.',
              icon: Icons.center_focus_strong_outlined,
            ),
          ],
          if (state.isProcessing) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            const PzSurface(
              child: PzLoadingIndicator(
                message: 'Validando pase en el servidor…',
              ),
            ),
          ] else if (state.decision != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            _ValidationDecisionCard(
              decision: state.decision!,
              onScanNext: () => controller.prepareNextScan(),
            ),
          ] else if (state.failure != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            PzStatusView(
              kind: state.failure is AccessServiceUnavailableFailure
                  ? PzStatusKind.pending
                  : PzStatusKind.error,
              title: state.failure is AccessServiceUnavailableFailure
                  ? 'Validador no disponible'
                  : 'No pudimos validar el código',
              message: state.failure!.message,
              primaryActionLabel: 'Escanear otro código',
              onPrimaryAction: () => controller.prepareNextScan(),
            ),
          ],
          if (isDemo) ...<Widget>[
            const SizedBox(height: AppSpacing.s20),
            _DemoScannerHelperBox(
              onSimulateCode: (String payload) {
                controller.prepareNextScan();
                unawaited(controller.onQrDetected(payload));
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _CameraRationaleView extends StatelessWidget {
  const _CameraRationaleView({required this.onConfirm});

  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return PzStatusView(
      kind: PzStatusKind.info,
      customIcon: Icons.camera_alt_outlined,
      title: 'Acceso a la cámara para portería',
      message: 'Necesitamos usar la cámara únicamente mientras validas códigos QR de estudiantes en el ingreso al gimnasio.',
      primaryActionLabel: 'Permitir cámara',
      onPrimaryAction: onConfirm,
    );
  }
}

class _CameraPermissionStateView extends StatelessWidget {
  const _CameraPermissionStateView({
    required this.status,
    required this.onActivate,
    required this.onOpenSettings,
  });

  final CameraReadinessStatus status;
  final VoidCallback onActivate;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final bool blocked = status == CameraReadinessStatus.deniedForever;
    final bool unavailable = status == CameraReadinessStatus.unavailable;

    return PzStatusView(
      kind: blocked || unavailable ? PzStatusKind.warning : PzStatusKind.info,
      customIcon: Icons.qr_code_scanner_rounded,
      title: blocked
          ? 'Permiso de cámara bloqueado'
          : unavailable
          ? 'Cámara no disponible'
          : 'Activa el lector de portería',
      message: blocked
          ? 'Habilita el permiso de cámara desde los ajustes del sistema para escanear códigos QR.'
          : unavailable
          ? 'No detectamos una cámara operativa en este dispositivo.'
          : 'La cámara se activa únicamente bajo demanda cuando vas a validar un ingreso o salida.',
      primaryActionLabel: blocked ? 'Abrir ajustes' : 'Activar cámara',
      onPrimaryAction: blocked ? onOpenSettings : onActivate,
      secondaryActionLabel: blocked ? 'Comprobar de nuevo' : null,
      onSecondaryAction: blocked ? onActivate : null,
    );
  }
}

class _CameraViewportFrame extends StatelessWidget {
  const _CameraViewportFrame({
    required this.canReadFrames,
    required this.torchEnabled,
    required this.onCodeDetected,
    this.customPreview,
  });

  final bool canReadFrames;
  final bool torchEnabled;
  final ValueChanged<String> onCodeDetected;
  final ScannerPreviewWidgetBuilder? customPreview;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      child: Container(
        height: 300,
        decoration: BoxDecoration(
          color: AppPalette.night,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          border: Border.all(color: colors.border),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (customPreview != null)
              customPreview!(context, torchEnabled, onCodeDetected)
            else
              _LiveMobileScannerView(
                canReadFrames: canReadFrames,
                torchEnabled: torchEnabled,
                onCodeDetected: onCodeDetected,
              ),
            IgnorePointer(
              child: Center(
                child: Container(
                  width: 196,
                  height: 196,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(
                      color: AppPalette.cream.withValues(alpha: 0.9),
                      width: 2.5,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveMobileScannerView extends StatefulWidget {
  const _LiveMobileScannerView({
    required this.canReadFrames,
    required this.torchEnabled,
    required this.onCodeDetected,
  });

  final bool canReadFrames;
  final bool torchEnabled;
  final ValueChanged<String> onCodeDetected;

  @override
  State<_LiveMobileScannerView> createState() => _LiveMobileScannerViewState();
}

class _LiveMobileScannerViewState extends State<_LiveMobileScannerView> {
  late final MobileScannerController _scannerController;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      formats: const <BarcodeFormat>[BarcodeFormat.qrCode],
    );
  }

  @override
  void didUpdateWidget(covariant _LiveMobileScannerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.torchEnabled != widget.torchEnabled) {
      unawaited(_scannerController.toggleTorch());
    }
  }

  @override
  void dispose() {
    unawaited(_scannerController.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MobileScanner(
      controller: _scannerController,
      onDetect: (BarcodeCapture capture) {
        if (!widget.canReadFrames) return;
        for (final Barcode barcode in capture.barcodes) {
          final String? raw = barcode.rawValue;
          if (raw != null && raw.trim().isNotEmpty) {
            widget.onCodeDetected(raw);
            break;
          }
        }
      },
    );
  }
}

class _ValidationDecisionCard extends StatelessWidget {
  const _ValidationDecisionCard({
    required this.decision,
    required this.onScanNext,
  });

  final QrValidationDecision decision;
  final VoidCallback onScanNext;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final bool allowed = decision.allowed;
    final Color bg = allowed ? colors.successContainer : colors.errorContainer;
    final Color fg = allowed
        ? colors.onSuccessContainer
        : colors.onErrorContainer;
    final String headline = switch (decision.actionType) {
      QrValidationActionType.entry => 'Ingreso permitido',
      QrValidationActionType.exit => 'Salida registrada',
      QrValidationActionType.rejected => 'Acceso rechazado',
    };

    return PzSurface(
      backgroundColor: bg,
      borderColor: fg.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: <Widget>[
              PzBadge(
                label: headline,
                tone: allowed ? PzBadgeTone.success : PzBadgeTone.error,
                icon: allowed
                    ? Icons.check_circle_outline_rounded
                    : Icons.block_rounded,
              ),
              if (decision.isDemoData)
                const PzBadge(
                  label: 'Demostración',
                  tone: PzBadgeTone.info,
                  icon: Icons.visibility_outlined,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          if (decision.studentName != null) ...<Widget>[
            PzText(
              decision.studentName!,
              variant: PzTextVariant.headline,
              color: fg,
            ),
            if (decision.studentEmail != null)
              PzText(
                decision.studentEmail!,
                variant: PzTextVariant.metadata,
                color: fg,
              ),
            const SizedBox(height: AppSpacing.s8),
          ],
          PzText(decision.message, variant: PzTextVariant.body, color: fg),
          if (decision.scheduleLabel != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s8),
            PzText(
              'Franja: ${decision.scheduleLabel!}',
              variant: PzTextVariant.metadata,
              color: fg,
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
          PzPrimaryButton(
            label: 'Escanear siguiente',
            icon: Icons.qr_code_scanner_rounded,
            onPressed: onScanNext,
          ),
        ],
      ),
    );
  }
}

class _DemoScannerHelperBox extends StatelessWidget {
  const _DemoScannerHelperBox({required this.onSimulateCode});

  final ValueChanged<String> onSimulateCode;

  @override
  Widget build(BuildContext context) {
    return PzSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const PzBadge(
            label: 'Simulación de lectura (solo DEV Demo)',
            tone: PzBadgeTone.info,
            icon: Icons.visibility_outlined,
          ),
          const SizedBox(height: AppSpacing.s12),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: <Widget>[
              PzFilterChip(
                label: 'Ingreso válido',
                selected: false,
                icon: Icons.check_circle_outline_rounded,
                onSelected: () => onSimulateCode('DEMO-ENTRY'),
              ),
              PzFilterChip(
                label: 'Salida válida',
                selected: false,
                icon: Icons.logout_rounded,
                onSelected: () => onSimulateCode('DEMO-EXIT'),
              ),
              PzFilterChip(
                label: 'QR vencido',
                selected: false,
                icon: Icons.timer_off_outlined,
                onSelected: () => onSimulateCode('DEMO-EXPIRED'),
              ),
              PzFilterChip(
                label: 'Aforo completo',
                selected: false,
                icon: Icons.group_off_outlined,
                onSelected: () => onSimulateCode('DEMO-CAPACITY'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
