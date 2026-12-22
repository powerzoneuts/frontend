import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone_dashboard/app/config/dash_config.dart';
import 'package:uts_powerzone_dashboard/app/dash_app.dart';
import 'package:uts_powerzone_dashboard/app/providers/dash_providers.dart';
import 'package:uts_powerzone_dashboard/app/router/dash_router.dart';
import 'package:uts_powerzone_dashboard/app/router/dash_routes.dart';
import 'package:uts_powerzone_dashboard/core/data/dash_repository.dart';
import 'package:uts_powerzone_dashboard/core/models/dash_domain_models.dart';
import 'package:uts_powerzone_dashboard/core/utils/csv_sanitizer.dart';
import 'package:uts_powerzone_dashboard/features/auth/domain/dash_auth_models.dart';

void main() {
  final DateTime fixedNow = DateTime(2026, 12, 21, 10, 0);

  group('Config, isolation & role guards', () {
    test('PROD disables demo simulation and fails closed', () async {
      final DashConfig prod = DashConfig.prod();
      expect(prod.enableDevSimulation, isFalse);
      expect(prod.demoMode, isFalse);
      expect(prod.demoRoleCode, isEmpty);

      final ProviderContainer c = ProviderContainer(
        overrides: [dashConfigProvider.overrideWithValue(prod)],
      );
      addTearDown(c.dispose);
      expect(
        c.read(dashRepositoryProvider),
        isA<PendingBackendDashRepository>(),
      );
      await expectLater(
        c
            .read(dashRepositoryProvider)
            .fetchSnapshot(
              actor: const DashUser(
                id: 'a',
                email: 'a@uts.edu.co',
                fullName: 'Admin',
                role: DashRole.admin,
              ),
            ),
        throwsA(isA<DashServiceException>()),
      );
    });

    test('resolveDashRedirect blocks unauthenticated, student and trainer on admin routes', () {
      expect(
        resolveDashRedirect(
          authState: const DashAuthState(
            status: DashAuthStatus.unauthenticated,
          ),
          path: DashRoutes.home,
        ),
        DashRoutes.login,
      );
      expect(
        resolveDashRedirect(
          authState: const DashAuthState(
            status: DashAuthStatus.forbidden,
            message: 'Estudiante bloqueado',
          ),
          path: DashRoutes.home,
        ),
        DashRoutes.forbidden,
      );
      expect(
        resolveDashRedirect(
          authState: const DashAuthState(
            status: DashAuthStatus.authorized,
            user: DashUser(
              id: 't1',
              email: 't1@uts.edu.co',
              fullName: 'Laura Ríos',
              role: DashRole.trainer,
            ),
          ),
          path: DashRoutes.users,
        ),
        DashRoutes.forbidden,
      );
      expect(
        resolveDashRedirect(
          authState: const DashAuthState(
            status: DashAuthStatus.authorized,
            user: DashUser(
              id: 'a1',
              email: 'a1@uts.edu.co',
              fullName: 'Carlos Méndez',
              role: DashRole.admin,
            ),
          ),
          path: DashRoutes.users,
        ),
        isNull,
      );
    });

    test('demo student role sign-in is rejected with forbidden state', () {
      final ProviderContainer c = ProviderContainer(
        overrides: [
          dashConfigProvider.overrideWithValue(
            DashConfig.devDemo(demoRoleCode: 'student'),
          ),
        ],
      );
      addTearDown(c.dispose);
      c.read(dashAuthControllerProvider.notifier).signInWithMicrosoft();
      expect(
        c.read(dashAuthControllerProvider).status,
        DashAuthStatus.forbidden,
      );
    });
  });

  group('DevDemoDashRepository linked operations & security', () {
    const DashUser admin = DashUser(
      id: 'admin-1',
      email: 'carlos.mendez@uts.edu.co',
      fullName: 'Carlos Méndez',
      role: DashRole.admin,
    );
    const DashUser trainer = DashUser(
      id: 'trainer-1',
      email: 'laura.rios@uts.edu.co',
      fullName: 'Laura Ríos',
      role: DashRole.trainer,
    );

    test('blocks self-demotion, unauthorized routine assignment and slot conflicts', () async {
      final DevDemoDashRepository repo = DevDemoDashRepository(
        nowProvider: () => fixedNow,
      );
      await expectLater(
        repo.updateUserRole(
          actor: admin,
          targetUserId: admin.id,
          newRole: DashRole.trainer,
        ),
        throwsA(isA<DashServiceException>()),
      );
      await expectLater(
        repo.assignRoutineToStudent(
          actor: trainer,
          routineId: 'rt-1',
          studentId: 'stu-3', // Assigned to trainer-2
        ),
        throwsA(isA<DashServiceException>()),
      );
      await expectLater(
        repo.createSlot(
          actor: admin,
          date: DateTime(fixedNow.year, fixedNow.month, fixedNow.day),
          startHour: 7,
          endHour: 8,
          capacity: 20,
        ),
        throwsA(isA<DashServiceException>()),
      );
    });

    test(
      'manual attendance and booking cancellation update KPIs coherently',
      () async {
        final DevDemoDashRepository repo = DevDemoDashRepository(
          nowProvider: () => fixedNow,
        );
        final DashboardSnapshot before = await repo.fetchSnapshot(actor: admin);
        expect(before.openAttendanceCount, 1);

        final DashboardSnapshot afterAtt = await repo.registerManualAttendance(
          actor: admin,
          bookingId: 'bk-2',
          reason: 'Validación manual demo',
        );
        expect(afterAtt.openAttendanceCount, 2);

        final DashboardSnapshot afterCancel = await repo.cancelBooking(
          actor: admin,
          bookingId: 'bk-3',
          reason: 'Cancelación operativa demo',
        );
        expect(
          afterCancel.bookings
              .firstWhere((BookingRecord b) => b.id == 'bk-3')
              .state,
          BookingState.cancelled,
        );
      },
    );

    test('CsvSanitizer neutralizes formula injection', () {
      final String csv = CsvSanitizer.buildCsv(
        headers: const <String>['Nombre', 'Nota'],
        rows: const <List<Object?>>[
          <Object?>['=CMD()', '+SUM(1,2)'],
        ],
      );
      expect(csv, contains("\"'=CMD()\""));
      expect(csv, contains("\"'+SUM(1,2)\""));
    });
  });

  group('Widget flow checks', () {
    testWidgets(
      'admin demo logs in and toggles theme without overflow at 1280x720',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              dashConfigProvider.overrideWithValue(
                DashConfig.devDemo(demoRoleCode: 'admin'),
              ),
            ],
            child: const DashApp(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Continuar con Microsoft'), findsOneWidget);

        await tester.tap(find.text('Continuar con Microsoft'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Inicio operativo'), findsOneWidget);
        expect(find.text('Personas presentes'), findsOneWidget);

        await tester.tap(find.byTooltip('Cambiar a modo oscuro'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Navegar a Reportes: tabla legible, KPIs y CSV localizado.
        await tester.ensureVisible(find.text('Reportes'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Reportes'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Detalle operativo por franja'), findsOneWidget);
        expect(find.text('Cupos reservados'), findsWidgets);
        expect(find.text('Descargar CSV'), findsOneWidget);
        expect(find.text('Activa'), findsWidgets);

        await tester.tap(find.text('Ver CSV'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Vista previa de exportación CSV'),
          findsOneWidget,
        );
        expect(find.textContaining('"active"'), findsNothing);

        // Admin no accede a registros fisicos privados de Progreso.
        await tester.ensureVisible(find.text('Progreso'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Progreso'));
        await tester.pumpAndSettle();
        expect(find.text('Acceso restringido por privacidad'), findsOneWidget);
      },
    );

    testWidgets(
      'trainer demo accesses private progress at compact 768x900 without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(768, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              dashConfigProvider.overrideWithValue(
                DashConfig.devDemo(demoRoleCode: 'trainer'),
              ),
            ],
            child: const DashApp(),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continuar con Microsoft'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // En 768px la barra lateral se colapsa en un Drawer accesible.
        await tester.tap(find.byTooltip('Abrir menú'));
        await tester.pumpAndSettle();
        expect(find.text('Usuarios y roles'), findsNothing);
        await tester.ensureVisible(find.text('Progreso'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Progreso'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Camila Torres'), findsWidgets);
      },
    );
  });
}
