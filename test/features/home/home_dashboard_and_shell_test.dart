import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/app.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';
import 'package:uts_powerzone/core/theme/theme_mode_provider.dart';
import 'package:uts_powerzone/features/home/data/repositories/supabase_home_dashboard_repository.dart';
import 'package:uts_powerzone/features/home/domain/entities/student_dashboard_summary.dart';
import 'package:uts_powerzone/shared/widgets/pz_glass_surface.dart';

void main() {
  group('Dashboard principal S01, navegacion permanente y repositorio', () {
    test('SupabaseHomeDashboardRepository reporta estado honesto sin simular reservas ni avisos', () async {
      const SupabaseHomeDashboardRepository repo =
          SupabaseHomeDashboardRepository(client: null);

      final StudentDashboardSummary summary = await repo.fetchDashboardSummary(
        userId: 'u-1',
      );

      expect(summary.isDemoData, isFalse);
      expect(summary.isBackendPending, isTrue);
      expect(summary.nextReservation, isNull);
      expect(summary.notices, isEmpty);
      expect(summary.unreadNoticesCount, 0);
    });

    testWidgets(
      'recorre las 5 pestanas Liquid Glass, subrutas de S01, preferencias de Perfil y cierre de sesion',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(
                AppConfig.devDemo(demoScenarioCode: 'existing_student'),
              ),
            ],
            child: const PowerZoneApp(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Continuar con Microsoft'));
        await tester.pumpAndSettle();

        // Dashboard S01 completo.
        expect(find.text('Hola, Camila'), findsOneWidget);
        expect(find.text('Acceso al gimnasio'), findsOneWidget);
        expect(find.text('Próxima reserva'), findsOneWidget);
        expect(find.text('Rutinas'), findsOneWidget);
        expect(find.text('Progreso'), findsOneWidget);
        expect(find.text('Novedades institucionales'), findsOneWidget);

        // Subruta Rutinas y regreso.
        await tester.ensureVisible(find.text('Rutinas'));
        await tester.tap(find.text('Rutinas'));
        await tester.pumpAndSettle();
        expect(
          find.text('Rutinas de entrenamiento en preparación'),
          findsOneWidget,
        );
        await tester.tap(find.text('Volver al inicio'));
        await tester.pumpAndSettle();

        // Navegacion por las 5 pestanas permanentes.
        await tester.tap(find.text('Acceso'));
        await tester.pumpAndSettle();
        expect(find.text('Pase personal de ingreso'), findsOneWidget);
        expect(find.text('Generar código de ingreso'), findsOneWidget);

        await tester.tap(find.text('Horarios'));
        await tester.pumpAndSettle();
        expect(find.text('Horarios y reservas en integración'), findsOneWidget);

        await tester.tap(find.text('Avisos'));
        await tester.pumpAndSettle();
        expect(find.text('Todos'), findsOneWidget);
        expect(find.text('No leídos'), findsOneWidget);
        await tester.tap(find.text('No leídos'));
        await tester.pumpAndSettle();
        expect(
          find.text('Recordatorio de carné institucional y toalla personal'),
          findsOneWidget,
        );

        await tester.tap(find.text('Perfil'));
        await tester.pumpAndSettle();
        expect(find.text('Camila Torres'), findsOneWidget);
        expect(find.text('Apariencia de la aplicación'), findsOneWidget);
        expect(find.text('Reducir transparencia'), findsOneWidget);

        // Cierre de sesion desde Perfil con confirmacion.
        await tester.ensureVisible(find.text('Cerrar sesión'));
        await tester.tap(find.text('Cerrar sesión'));
        await tester.pumpAndSettle();
        expect(find.text('¿Cerrar sesión?'), findsOneWidget);

        await tester.tap(find.text('Cerrar sesión').last);
        await tester.pumpAndSettle();
        expect(find.text('Continuar con Microsoft'), findsOneWidget);
      },
    );

    testWidgets(
      'etiqueta INGRESO AL GIMNASIO conserva alto contraste en modo claro y con transparencia reducida',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(
                AppConfig.devDemo(demoScenarioCode: 'existing_student'),
              ),
            ],
            child: const PowerZoneApp(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Continuar con Microsoft'));
        await tester.pumpAndSettle();

        final Finder pillFinder = find.ancestor(
          of: find.text('INGRESO AL GIMNASIO'),
          matching: find.byType(PzGlassSurface),
        );
        expect(pillFinder, findsOneWidget);
        final PzGlassSurface pill = tester.widget<PzGlassSurface>(pillFinder);
        expect(pill.solidFillColorOverride, AppPalette.forest);
        expect(pill.fillStartOverride, isNotNull);
        expect(pill.fillStartOverride!.a, lessThan(0.9));

        final ProviderContainer container = ProviderScope.containerOf(
          tester.element(find.byType(PowerZoneApp)),
        );
        await container
            .read(themeModeProvider.notifier)
            .setThemeMode(ThemeMode.light);
        await container
            .read(reduceTransparencyProvider.notifier)
            .setReducedTransparency(true);
        await tester.pumpAndSettle();

        final PzGlassSurface solidPill = tester.widget<PzGlassSurface>(
          pillFinder,
        );
        expect(solidPill.reduceTransparency, isTrue);
        expect(solidPill.solidFillColorOverride, AppPalette.forest);
      },
    );
  });
}
