import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:uts_powerzone/app/app.dart';
import 'package:uts_powerzone/app/router/app_router.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/core/theme/theme_mode_provider.dart';
import 'package:uts_powerzone/features/access/data/repositories/supabase_access_repository.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_failure.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_models.dart';
import 'package:uts_powerzone/features/access/domain/services/device_access_services.dart';
import 'package:uts_powerzone/features/access/presentation/providers/access_providers.dart';
import 'package:uts_powerzone/features/access/presentation/screens/access_scanner_screen.dart';
import 'package:uts_powerzone/features/access/presentation/viewmodels/access_controller.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_session.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/domain/entities/user_role.dart';

class _FakeLocationService implements LocationAccessService {
  LocationReadinessStatus readiness = LocationReadinessStatus.denied;
  LocationCheckResult nextCaptureResult = LocationCheckResult(
    status: LocationReadinessStatus.ready,
    fix: AccessLocationFix(
      latitude: 7.1392,
      longitude: -73.1211,
      accuracyMeters: 12,
      capturedAt: DateTime(2026, 12, 20, 16, 0),
    ),
  );
  Completer<LocationCheckResult>? pendingCapture;
  int checkCount = 0;
  int requestCount = 0;
  int openedAppSettingsCount = 0;
  int openedLocationSettingsCount = 0;

  @override
  Future<LocationReadinessStatus> checkReadiness() async {
    checkCount += 1;
    return readiness;
  }

  @override
  Future<LocationCheckResult> requestPermissionAndCaptureFix() async {
    requestCount += 1;
    if (pendingCapture != null) {
      final LocationCheckResult result = await pendingCapture!.future;
      readiness = result.status;
      return result;
    }
    readiness = nextCaptureResult.status;
    return nextCaptureResult;
  }

  @override
  Future<bool> openAppSettings() async {
    openedAppSettingsCount += 1;
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    openedLocationSettingsCount += 1;
    return true;
  }
}

class _FakeCameraService implements CameraPermissionService {
  CameraReadinessStatus status = CameraReadinessStatus.denied;
  CameraReadinessStatus requestResult = CameraReadinessStatus.ready;
  int requestCount = 0;
  int openSettingsCount = 0;

  @override
  Future<CameraReadinessStatus> checkStatus() async => status;

  @override
  Future<CameraReadinessStatus> requestPermission() async {
    requestCount += 1;
    status = requestResult;
    return requestResult;
  }

  @override
  Future<bool> openAppSettings() async {
    openSettingsCount += 1;
    return true;
  }
}

void main() {
  group('Fase 04-A: Contratos reales, guardas y aislamiento PROD', () {
    test('SupabaseAccessRepository reporta indisponibilidad sin fabricar QR ni decisiones', () async {
      const SupabaseAccessRepository repo = SupabaseAccessRepository(
        client: null,
      );

      final AccessOverviewSnapshot overview = await repo.fetchAccessOverview(
        userId: 'u-1',
      );
      expect(overview.isBackendPending, isTrue);
      expect(overview.isDemoData, isFalse);
      expect(
        overview.availabilityStatus,
        GymAvailabilityStatus.pendingIntegration,
      );

      await expectLater(
        repo.requestAccessQrPass(
          userId: 'u-1',
          locationFix: AccessLocationFix(
            latitude: 7.1,
            longitude: -73.1,
            accuracyMeters: 10,
            capturedAt: DateTime(2026, 12, 20, 16),
          ),
        ),
        throwsA(isA<AccessServiceUnavailableFailure>()),
      );

      await expectLater(
        repo.validateScannedQr(
          trainerUserId: 't-1',
          rawQrPayload: 'ANY-PAYLOAD',
        ),
        throwsA(isA<AccessServiceUnavailableFailure>()),
      );
    });

    test(
      'resolveAppRedirect protege /access/scanner exclusivamente por rol',
      () {
        final AuthSession session = AuthSession(
          userId: 'u-1',
          email: 'user@correo.uts.edu.co',
          expiresAt: DateTime.now().add(const Duration(hours: 2)),
        );
        const AuthUser user = AuthUser(
          id: 'u-1',
          email: 'user@correo.uts.edu.co',
          fullName: 'Camila Torres',
          isActive: true,
        );

        final AuthState studentAuth = AuthState(
          status: AuthStatus.authorized,
          session: session,
          user: user,
          roles: const <UserRole>[UserRole.student],
          activeRole: UserRole.student,
          consentAccepted: true,
          surveyCompleted: true,
        );
        final AuthState trainerAuth = AuthState(
          status: AuthStatus.authorized,
          session: session,
          user: user,
          roles: const <UserRole>[UserRole.trainer],
          activeRole: UserRole.trainer,
          consentAccepted: true,
          surveyCompleted: true,
        );

        expect(
          resolveAppRedirect(
            authState: const AuthState(status: AuthStatus.unauthenticated),
            path: AppRoutes.accessScanner,
            enableDesignPreview: false,
          ),
          AppRoutes.login,
        );
        expect(
          resolveAppRedirect(
            authState: studentAuth,
            path: AppRoutes.accessScanner,
            enableDesignPreview: false,
          ),
          AppRoutes.access,
        );
        expect(
          resolveAppRedirect(
            authState: trainerAuth,
            path: AppRoutes.accessScanner,
            enableDesignPreview: false,
          ),
          isNull,
        );
      },
    );
  });

  group('Fase 04-A: Flujo estudiante, permisos, vigencia QR e historial', () {
    testWidgets(
      'login no solicita ubicacion; flujo completo solicita explicacion, genera QR demo, expira al reanudar y renueva',
      (WidgetTester tester) async {
        DateTime fakeNow = DateTime(2026, 12, 20, 16, 0, 0);
        final _FakeLocationService fakeLocation = _FakeLocationService();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(
                AppConfig.devDemo(demoScenarioCode: 'existing_student'),
              ),
              accessClockProvider.overrideWithValue(() => fakeNow),
              locationAccessServiceProvider.overrideWithValue(fakeLocation),
            ],
            child: const PowerZoneApp(),
          ),
        );
        await tester.pumpAndSettle();

        // En LoginScreen nunca se pide permiso de ubicacion.
        expect(fakeLocation.checkCount, 0);
        expect(fakeLocation.requestCount, 0);

        await tester.tap(find.text('Continuar con Microsoft'));
        await tester.pumpAndSettle();

        // Inicio muestra estado real vinculado sin mensaje tecnico de proximo modulo.
        expect(find.textContaining('próximo módulo'), findsNothing);
        await tester.tap(find.text('Abrir acceso'));
        await tester.pumpAndSettle();

        expect(find.text('Pase personal de ingreso'), findsOneWidget);
        expect(
          find.textContaining('4:00 p. m. — 5:00 p. m.'),
          findsAtLeastNWidgets(1),
        );
        expect(find.text('Cargar más asistencias'), findsOneWidget);

        // Paginacion del historial: pasa de 5 a 6 registros.
        await tester.ensureVisible(find.text('Cargar más asistencias'));
        await tester.tap(find.text('Cargar más asistencias'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('9:00 a. m. — 10:00 a. m.'),
          findsAtLeastNWidgets(1),
        );

        // Al pedir acceso con permiso denegado inicialmente, muestra explicacion previa.
        await tester.ensureVisible(find.text('Generar código de ingreso'));
        await tester.tap(find.text('Generar código de ingreso'));
        await tester.pumpAndSettle();
        expect(find.text('Comprobación de ubicación en sede'), findsOneWidget);
        expect(fakeLocation.requestCount, 0);

        // Confirmar explicacion solicita ubicacion y genera QR demo no valido.
        await tester.tap(find.text('Permitir ubicación y continuar'));
        await tester.pumpAndSettle();
        expect(fakeLocation.requestCount, 1);
        expect(find.byType(QrImageView), findsOneWidget);
        expect(
          find.text('Demostración · No válido para ingreso'),
          findsOneWidget,
        );

        // Simular paso del tiempo hasta expiracion y regreso de segundo plano.
        fakeNow = fakeNow.add(const Duration(seconds: 40));
        final ProviderContainer container = ProviderScope.containerOf(
          tester.element(find.byType(PowerZoneApp)),
        );
        await container.read(accessControllerProvider.notifier).onAppResumed();
        await tester.pumpAndSettle();

        expect(find.byType(QrImageView), findsNothing);
        expect(find.text('Tu código QR expiró'), findsOneWidget);
        expect(find.text('Renovar código QR'), findsOneWidget);

        // Renovacion genera un nuevo pase valido.
        await tester.tap(find.text('Renovar código QR'));
        await tester.pumpAndSettle();
        expect(find.byType(QrImageView), findsOneWidget);

        // Cierre de sesion limpia timers y estado sin fugas.
        await tester.tap(find.text('Perfil'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Cerrar sesión'));
        await tester.tap(find.text('Cerrar sesión'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cerrar sesión').last);
        await tester.pumpAndSettle();
        expect(find.text('Continuar con Microsoft'), findsOneWidget);
      },
    );

    testWidgets(
      'maneja servicio desactivado, denegacion permanente y bloquea reintentos superpuestos',
      (WidgetTester tester) async {
        final _FakeLocationService fakeLocation = _FakeLocationService()
          ..readiness = LocationReadinessStatus.serviceDisabled;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(
                AppConfig.devDemo(demoScenarioCode: 'existing_student'),
              ),
              locationAccessServiceProvider.overrideWithValue(fakeLocation),
            ],
            child: const PowerZoneApp(),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continuar con Microsoft'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Abrir acceso'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Generar código de ingreso'));
        await tester.pumpAndSettle();
        expect(find.text('Ubicación del teléfono desactivada'), findsOneWidget);
        await tester.ensureVisible(find.text('Activar ubicación'));
        await tester.tap(find.text('Activar ubicación'));
        expect(fakeLocation.openedLocationSettingsCount, 1);

        // Simular regreso de ajustes con permiso bloqueado permanentemente.
        fakeLocation.readiness = LocationReadinessStatus.deniedForever;
        final ProviderContainer container = ProviderScope.containerOf(
          tester.element(find.byType(PowerZoneApp)),
        );
        await container.read(accessControllerProvider.notifier).onAppResumed();
        await tester.pumpAndSettle();
        expect(find.text('Permiso de ubicación bloqueado'), findsOneWidget);
        await tester.ensureVisible(find.text('Abrir ajustes'));
        await tester.tap(find.text('Abrir ajustes'));
        expect(fakeLocation.openedAppSettingsCount, 1);

        // Permiso listo pero con lectura lenta: dos llamadas simultaneas solo ejecutan una.
        final Completer<LocationCheckResult> completer =
            Completer<LocationCheckResult>();
        fakeLocation
          ..readiness = LocationReadinessStatus.ready
          ..pendingCapture = completer;
        final AccessController controller = container.read(
          accessControllerProvider.notifier,
        );
        final Future<void> first = controller.beginAccessVerification();
        final Future<void> second = controller.beginAccessVerification();
        await tester.pump();
        completer.complete(fakeLocation.nextCaptureResult);
        await Future.wait<void>(<Future<void>>[first, second]);
        await tester.pump();
        expect(fakeLocation.requestCount, 1);
      },
    );

    testWidgets(
      'escenarios de rechazo y sesion activa funcionan con fixtures separados',
      (WidgetTester tester) async {
        final _FakeLocationService fakeLocation = _FakeLocationService()
          ..readiness = LocationReadinessStatus.ready;

        // 1. Sin reserva vigente
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(
                AppConfig.devDemo(
                  demoScenarioCode: 'existing_student',
                  demoAccessScenarioCode: 'no_reservation',
                ),
              ),
              locationAccessServiceProvider.overrideWithValue(fakeLocation),
            ],
            child: const PowerZoneApp(),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continuar con Microsoft'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Abrir acceso'));
        await tester.pumpAndSettle();

        expect(find.text('Sin reserva vigente'), findsOneWidget);
        await tester.tap(find.text('Generar código de ingreso'));
        await tester.pumpAndSettle();
        expect(
          find.text('Sin reserva activa para esta franja'),
          findsOneWidget,
        );
        expect(find.text('Ir a horarios'), findsOneWidget);

        // 2. Asistencia activa y salida confirmada en fixture
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey<String>('active-session-scope'),
            overrides: [
              appConfigProvider.overrideWithValue(
                AppConfig.devDemo(
                  demoScenarioCode: 'existing_student',
                  demoAccessScenarioCode: 'active_session',
                ),
              ),
              locationAccessServiceProvider.overrideWithValue(fakeLocation),
            ],
            child: const PowerZoneApp(),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continuar con Microsoft'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ver asistencia'));
        await tester.pumpAndSettle();

        expect(find.text('Asistencia activa'), findsOneWidget);
        expect(find.textContaining('Duración en sala:'), findsOneWidget);
        await tester.tap(find.text('Registrar salida'));
        await tester.pumpAndSettle();
        expect(find.text('Salida registrada correctamente.'), findsOneWidget);
        expect(find.text('Asistencia activa'), findsNothing);
      },
    );
  });

  group(
    'Fase 04-A: Escaner autorizado por rol, accesibilidad y responsividad',
    () {
      testWidgets(
        'entrenador abre escaner, solicita camara bajo demanda, previene doble lectura y distingue permitido vs rechazado',
        (WidgetTester tester) async {
          final _FakeCameraService fakeCamera = _FakeCameraService();
          ValueChanged<String>? capturedDetector;

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                appConfigProvider.overrideWithValue(
                  AppConfig.devDemo(demoScenarioCode: 'trainer'),
                ),
                cameraPermissionServiceProvider.overrideWithValue(fakeCamera),
                scannerPreviewBuilderProvider.overrideWithValue((
                  BuildContext context,
                  bool torchEnabled,
                  ValueChanged<String> onCodeDetected,
                ) {
                  capturedDetector = onCodeDetected;
                  return const Center(child: Text('Vista de cámara simulada'));
                }),
              ],
              child: const PowerZoneApp(),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Continuar con Microsoft'));
          await tester.pumpAndSettle();

          expect(find.text('Escáner de acceso'), findsOneWidget);
          await tester.tap(find.text('Abrir escáner'));
          await tester.pumpAndSettle();

          expect(find.text('Escáner de portería'), findsOneWidget);
          expect(find.text('Activar cámara'), findsOneWidget);
          await tester.tap(find.text('Activar cámara'));
          await tester.pumpAndSettle();
          expect(find.text('Permitir cámara'), findsOneWidget);

          await tester.tap(find.text('Permitir cámara'));
          await tester.pumpAndSettle();
          expect(find.text('Vista de cámara simulada'), findsOneWidget);
          expect(capturedDetector, isNotNull);

          // Detectar entrada valida + verificar bloqueo de doble lectura inmediata.
          capturedDetector!('DEMO-ENTRY');
          capturedDetector!('DEMO-ENTRY');
          await tester.pumpAndSettle();
          expect(find.text('Ingreso permitido'), findsOneWidget);
          expect(find.text('Camila Torres'), findsOneWidget);

          // Segundo intento mientras el resultado esta visible no lo reemplaza.
          capturedDetector!('DEMO-EXPIRED');
          await tester.pumpAndSettle();
          expect(find.text('Ingreso permitido'), findsOneWidget);

          // Escanear siguiente codigo rechazado.
          await tester.ensureVisible(find.text('Escanear siguiente'));
          await tester.tap(find.text('Escanear siguiente'));
          await tester.pumpAndSettle();
          capturedDetector!('DEMO-EXPIRED');
          await tester.pumpAndSettle();
          expect(find.text('Acceso rechazado'), findsOneWidget);
        },
      );

      testWidgets(
        'renderiza /access sin desbordamientos en 360x640, escala 1.6x, modo oscuro y transparencia reducida',
        (WidgetTester tester) async {
          tester.view.physicalSize = const Size(360, 640);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final _FakeLocationService fakeLocation = _FakeLocationService()
            ..readiness = LocationReadinessStatus.ready;

          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(
                size: Size(360, 640),
                textScaler: TextScaler.linear(1.6),
                disableAnimations: true,
              ),
              child: ProviderScope(
                overrides: [
                  appConfigProvider.overrideWithValue(
                    AppConfig.devDemo(demoScenarioCode: 'existing_student'),
                  ),
                  locationAccessServiceProvider.overrideWithValue(fakeLocation),
                ],
                child: const PowerZoneApp(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final ProviderContainer container = ProviderScope.containerOf(
            tester.element(find.byType(PowerZoneApp)),
          );
          await container
              .read(themeModeProvider.notifier)
              .setThemeMode(ThemeMode.dark);
          await container
              .read(reduceTransparencyProvider.notifier)
              .setReducedTransparency(true);

          await tester.ensureVisible(find.text('Continuar con Microsoft'));
          await tester.tap(find.text('Continuar con Microsoft'));
          await tester.pumpAndSettle();

          await tester.ensureVisible(find.text('Abrir acceso'));
          await tester.tap(find.text('Abrir acceso'));
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('Generar código de ingreso'));
          await tester.tap(find.text('Generar código de ingreso'));
          await tester.pumpAndSettle();

          expect(find.byType(QrImageView), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets('PROD sin backend no concede acceso ni muestra QR simulado', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [appConfigProvider.overrideWithValue(AppConfig.prod())],
            child: const PowerZoneApp(),
          ),
        );
        await tester.pumpAndSettle();

        final GoRouter router = ProviderScope.containerOf(
          tester.element(find.byType(PowerZoneApp)),
        ).read(appRouterProvider);
        router.go(AppRoutes.access);
        await tester.pumpAndSettle();

        // Guardia mantiene en login al no existir sesion verificada en PROD.
        expect(find.text('Continuar con Microsoft'), findsOneWidget);
        expect(find.byType(QrImageView), findsNothing);
      });
    },
  );
}
