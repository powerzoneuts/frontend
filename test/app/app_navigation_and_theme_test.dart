import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/app.dart';
import 'package:uts_powerzone/app/router/app_router.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';

Widget _buildTestApp({
  required AppConfig config,
  double textScale = 1.0,
  Size surfaceSize = const Size(412, 915),
  bool disableAnimations = false,
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: surfaceSize,
      textScaler: TextScaler.linear(textScale),
      disableAnimations: disableAnimations,
    ),
    child: ProviderScope(
      overrides: [appConfigProvider.overrideWithValue(config)],
      child: const PowerZoneApp(),
    ),
  );
}

void main() {
  group('Arranque directo en login, herramientas aisladas, temas y responsividad', () {
    testWidgets(
      'abre directamente en login institucional sin bienvenida previa, cinta DEBUG ni selector de tema',
      (WidgetTester tester) async {
        await tester.pumpWidget(_buildTestApp(config: AppConfig.dev()));
        await tester.pumpAndSettle();

        expect(find.text('POWER ZONE'), findsOneWidget);
        expect(find.text('Tu espacio para entrenar mejor'), findsOneWidget);
        expect(
          find.text('Accede con tu cuenta institucional UTS.'),
          findsOneWidget,
        );
        expect(find.text('Continuar con Microsoft'), findsOneWidget);
        expect(find.text('Ayuda para ingresar'), findsOneWidget);
        expect(find.text('Privacidad'), findsOneWidget);
        expect(find.byType(Image), findsOneWidget);
        expect(find.byType(BackdropFilter), findsAtLeastNWidgets(1));

        // Sin selectores de apariencia en login, sin cinta DEBUG ni textos redundantes/tecnicos.
        expect(find.text('GIMNASIO INSTITUCIONAL UTS'), findsNothing);
        expect(find.text('Acceso institucional'), findsNothing);
        expect(find.text('Sistema'), findsNothing);
        expect(find.text('Claro'), findsNothing);
        expect(find.text('Oscuro'), findsNothing);
        expect(find.text('Explorar demostración visual'), findsNothing);
        expect(find.textContaining('65-2026-255'), findsNothing);

        final MaterialApp app = tester.widget<MaterialApp>(
          find.byType(MaterialApp),
        );
        expect(app.debugShowCheckedModeBanner, isFalse);

        // Abre hoja Liquid Glass de Ayuda para ingresar y verifica sus tres opciones.
        await tester.ensureVisible(find.text('Ayuda para ingresar'));
        await tester.tap(find.text('Ayuda para ingresar'));
        await tester.pumpAndSettle();
        expect(find.text('Primer acceso a PowerZone'), findsOneWidget);
        expect(
          find.text('Problemas con la cuenta institucional'),
          findsOneWidget,
        );
        expect(find.text('Información de soporte'), findsOneWidget);
        await tester.tap(find.byTooltip('Cerrar panel'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Privacidad'));
        await tester.tap(find.text('Privacidad'));
        await tester.pumpAndSettle();
        expect(find.text('Privacidad y acceso institucional'), findsOneWidget);
        await tester.tap(find.text('Entendido'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'herramienta aislada Design System abre catalogo en DEV y PROD bloquea su acceso',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _buildTestApp(config: AppConfig.devDesignCatalog()),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.text('PowerZone Design System'), findsOneWidget);
        expect(find.text('Paleta cromática del prototipo'), findsOneWidget);
        expect(find.text('#173F35'), findsOneWidget);

        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey<String>('prod-isolated-scope'),
            overrides: [appConfigProvider.overrideWithValue(AppConfig.prod())],
            child: const PowerZoneApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Continuar con Microsoft'), findsOneWidget);

        final ProviderContainer container = ProviderScope.containerOf(
          tester.element(find.byType(PowerZoneApp)),
        );
        container.read(appRouterProvider).go('/design-preview');
        await tester.pumpAndSettle();

        expect(find.text('Ruta no encontrada'), findsNWidgets(2));
        expect(find.text('PowerZone Design System'), findsNothing);
      },
    );

    testWidgets(
      'cambia entre modo claro y oscuro desde el icono sol/luna del dashboard',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _buildTestApp(
            config: AppConfig.devDemo(demoScenarioCode: 'existing_student'),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Continuar con Microsoft'));
        await tester.pumpAndSettle();

        expect(find.text('Hola, Camila'), findsOneWidget);

        await tester.tap(find.byTooltip('Cambiar a modo oscuro'));
        await tester.pumpAndSettle();

        final BuildContext darkContext = tester.element(
          find.text('Hola, Camila'),
        );
        expect(Theme.of(darkContext).brightness, Brightness.dark);
        expect(
          Theme.of(darkContext).scaffoldBackgroundColor,
          AppPalette.darkBackground,
        );

        await tester.tap(find.byTooltip('Cambiar a modo claro'));
        await tester.pumpAndSettle();

        final BuildContext lightContext = tester.element(
          find.text('Hola, Camila'),
        );
        expect(Theme.of(lightContext).brightness, Brightness.light);
        expect(
          Theme.of(lightContext).scaffoldBackgroundColor,
          AppPalette.smokeWhite,
        );
      },
    );

    testWidgets('maneja rutas desconocidas y permite volver al inicio', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_buildTestApp(config: AppConfig.dev()));
      await tester.pumpAndSettle();

      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byType(PowerZoneApp)),
      );
      final GoRouter router = container.read(appRouterProvider);
      router.go('/ruta-inexistente');
      await tester.pumpAndSettle();

      expect(find.text('Ruta no encontrada'), findsNWidgets(2));
      expect(find.text('/ruta-inexistente'), findsOneWidget);

      await tester.tap(find.text('Volver al inicio'));
      await tester.pumpAndSettle();

      expect(find.text('Continuar con Microsoft'), findsOneWidget);
    });

    testWidgets(
      'renderiza dashboard y login sin desbordamientos en pantalla compacta, escalado 1.6x y movimiento reducido',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _buildTestApp(
            config: AppConfig.devDemo(demoScenarioCode: 'existing_student'),
            textScale: 1.6,
            surfaceSize: const Size(360, 640),
            disableAnimations: true,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.ensureVisible(find.text('Continuar con Microsoft'));
        await tester.tap(find.text('Continuar con Microsoft'));
        await tester.pumpAndSettle();

        expect(find.text('Hola, Camila'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
