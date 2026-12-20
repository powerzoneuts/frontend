import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/app.dart';
import 'package:uts_powerzone/app/router/app_router.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/core/theme/theme_mode_provider.dart';
import 'package:uts_powerzone/features/auth/data/repositories/dev_simulated_auth_repository.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_session.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/domain/entities/user_role.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

Widget _buildApp(AppConfig config) {
  return ProviderScope(
    overrides: [appConfigProvider.overrideWithValue(config)],
    child: const PowerZoneApp(),
  );
}

void main() {
  final AuthSession validSession = AuthSession(
    userId: 'u-1',
    email: 'camila.torres@correo.uts.edu.co',
    expiresAt: DateTime.now().add(const Duration(hours: 2)),
  );
  const AuthUser activeUser = AuthUser(
    id: 'u-1',
    email: 'camila.torres@correo.uts.edu.co',
    fullName: 'Camila Torres',
    isActive: true,
  );

  group('Proteccion de rutas con resolveAppRedirect', () {
    test(
      'bloquea onboarding y las cinco rutas del shell cuando no hay sesion',
      () {
        const AuthState unauth = AuthState(status: AuthStatus.unauthenticated);

        for (final String privateRoute in <String>[
          AppRoutes.onboardingConsent,
          AppRoutes.home,
          AppRoutes.access,
          AppRoutes.schedules,
          AppRoutes.notices,
          AppRoutes.profile,
          AppRoutes.routines,
          AppRoutes.progress,
        ]) {
          expect(
            resolveAppRedirect(
              authState: unauth,
              path: privateRoute,
              enableDesignPreview: true,
            ),
            AppRoutes.login,
          );
        }

        expect(
          resolveAppRedirect(
            authState: unauth,
            path: AppRoutes.login,
            enableDesignPreview: true,
          ),
          isNull,
        );
      },
    );

    test('obliga consentimiento antes de perfil, encuesta y dashboard', () {
      final AuthState consentPending = AuthState(
        status: AuthStatus.consentPending,
        session: validSession,
        user: activeUser,
        roles: const <UserRole>[UserRole.student],
        activeRole: UserRole.student,
      );

      expect(
        resolveAppRedirect(
          authState: consentPending,
          path: AppRoutes.onboardingProfile,
          enableDesignPreview: false,
        ),
        AppRoutes.onboardingConsent,
      );
      expect(
        resolveAppRedirect(
          authState: consentPending,
          path: AppRoutes.home,
          enableDesignPreview: false,
        ),
        AppRoutes.onboardingConsent,
      );
      expect(
        resolveAppRedirect(
          authState: consentPending,
          path: AppRoutes.onboardingConsent,
          enableDesignPreview: false,
        ),
        isNull,
      );
    });

    test('impide omitir encuesta a estudiantes pero permite entrenador sin encuesta', () {
      final AuthState studentOnboarding = AuthState(
        status: AuthStatus.onboardingPending,
        session: validSession,
        user: activeUser,
        roles: const <UserRole>[UserRole.student],
        activeRole: UserRole.student,
        consentAccepted: true,
        surveyCompleted: false,
      );
      final AuthState trainerOnboarding = AuthState(
        status: AuthStatus.onboardingPending,
        session: validSession,
        user: activeUser,
        roles: const <UserRole>[UserRole.trainer],
        activeRole: UserRole.trainer,
        consentAccepted: true,
        surveyCompleted: false,
      );

      expect(
        resolveAppRedirect(
          authState: studentOnboarding,
          path: AppRoutes.home,
          enableDesignPreview: false,
        ),
        AppRoutes.onboardingProfile,
      );
      expect(
        resolveAppRedirect(
          authState: studentOnboarding,
          path: AppRoutes.onboardingSurvey,
          enableDesignPreview: false,
        ),
        isNull,
      );
      expect(
        resolveAppRedirect(
          authState: trainerOnboarding,
          path: AppRoutes.onboardingSurvey,
          enableDesignPreview: false,
        ),
        AppRoutes.onboardingProfile,
      );
    });

    test('usuario autorizado en login redirige directo al dashboard S01', () {
      final AuthState authorized = AuthState(
        status: AuthStatus.authorized,
        session: validSession,
        user: activeUser,
        roles: const <UserRole>[UserRole.student],
        activeRole: UserRole.student,
        consentAccepted: true,
        surveyCompleted: true,
      );

      expect(
        resolveAppRedirect(
          authState: authorized,
          path: AppRoutes.login,
          enableDesignPreview: false,
        ),
        AppRoutes.home,
      );
      expect(
        resolveAppRedirect(
          authState: authorized,
          path: AppRoutes.home,
          enableDesignPreview: false,
        ),
        isNull,
      );
    });

    test('no asignado y perfil inactivo van a accessPending', () {
      const AuthState noRole = AuthState(status: AuthStatus.noRoleAssigned);
      const AuthState inactive = AuthState(status: AuthStatus.profileInactive);

      expect(
        resolveAppRedirect(
          authState: noRole,
          path: AppRoutes.home,
          enableDesignPreview: true,
        ),
        AppRoutes.accessPending,
      );
      expect(
        resolveAppRedirect(
          authState: inactive,
          path: AppRoutes.login,
          enableDesignPreview: true,
        ),
        AppRoutes.accessPending,
      );
    });
  });

  group('Pantallas A02, A03 y A04 consolidadas', () {
    testWidgets(
      'inicia en A02 Microsoft exclusiva sin campos de contrasena; PROD oculta simulacion DEV',
      (WidgetTester tester) async {
        await tester.pumpWidget(_buildApp(AppConfig.prod()));
        await tester.pumpAndSettle();

        expect(find.text('Tu espacio para entrenar mejor'), findsOneWidget);
        expect(find.text('Continuar con Microsoft'), findsOneWidget);
        expect(
          find.text('Integración institucional pendiente'),
          findsOneWidget,
        );
        expect(find.byType(TextField), findsNothing);
        expect(find.text('SIMULACIÓN DEV'), findsNothing);

        await tester.ensureVisible(find.text('Ayuda para ingresar'));
        await tester.tap(find.text('Ayuda para ingresar'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Primer acceso a PowerZone'));
        await tester.pumpAndSettle();
        expect(find.text('Primer acceso institucional'), findsOneWidget);
        expect(find.byType(TextField), findsNothing);

        final GoRouter router = ProviderScope.containerOf(
          tester.element(find.byType(PowerZoneApp)),
        ).read(appRouterProvider);
        router.go(AppRoutes.authHelp);
        await tester.pumpAndSettle();
        expect(find.text('Ayuda de acceso institucional'), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
      },
    );

    testWidgets(
      'DEV sin demoMode no muestra selector artificial; devDemo autentica primer ingreso o estudiante existente',
      (WidgetTester tester) async {
        await tester.pumpWidget(_buildApp(AppConfig.dev()));
        await tester.pumpAndSettle();

        expect(find.text('Simulación de escenarios · DEV'), findsNothing);
        expect(find.text(DevAuthScenario.noRole.label), findsNothing);
        expect(find.byType(TextField), findsNothing);

        await tester.pumpWidget(
          _buildApp(AppConfig.devDemo(demoScenarioCode: 'existing_student')),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Modo demostración · Sesión de estudiante ficticia'),
          findsOneWidget,
        );

        await tester.tap(find.text('Continuar con Microsoft'));
        await tester.pumpAndSettle();
        // Ingreso posterior va directo al dashboard S01 sin pedir encuesta de nuevo.
        expect(find.text('Hola, Camila'), findsOneWidget);

        final ProviderContainer container = ProviderScope.containerOf(
          tester.element(find.byType(PowerZoneApp)),
        );
        await container
            .read(authControllerProvider.notifier)
            .runDevScenario(DevAuthScenario.noRole);
        await tester.pumpAndSettle();
        expect(find.text('Acceso pendiente de habilitación'), findsOneWidget);

        await tester.tap(find.text('Cerrar sesión'));
        await tester.pumpAndSettle();
        expect(find.text('Continuar con Microsoft'), findsOneWidget);
      },
    );

    testWidgets(
      'login inmersivo incluye emblema Microsoft, alternativa solida y navega a problemas de cuenta',
      (WidgetTester tester) async {
        await tester.pumpWidget(_buildApp(AppConfig.dev()));
        await tester.pumpAndSettle();

        expect(find.byType(PzMicrosoftLogo), findsOneWidget);
        expect(find.byType(BackdropFilter), findsOneWidget);

        final ProviderContainer container = ProviderScope.containerOf(
          tester.element(find.byType(PowerZoneApp)),
        );
        await container
            .read(reduceTransparencyProvider.notifier)
            .setReducedTransparency(true);
        await tester.pumpAndSettle();
        expect(find.byType(BackdropFilter), findsNothing);

        await tester.ensureVisible(find.text('Ayuda para ingresar'));
        await tester.tap(find.text('Ayuda para ingresar'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Problemas con la cuenta institucional'));
        await tester.pumpAndSettle();
        expect(find.text('Ayuda de acceso institucional'), findsOneWidget);
      },
    );
  });
}
