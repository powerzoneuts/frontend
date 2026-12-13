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
  group('Arranque, navegacion, temas y responsividad de PowerZoneApp', () {
    testWidgets('arranca en bienvenida DEV, navega al catalogo y regresa', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_buildTestApp(config: AppConfig.dev()));
      await tester.pumpAndSettle();

      expect(find.text('POWER ZONE'), findsOneWidget);
      expect(find.text('Tu espacio para entrenar mejor'), findsOneWidget);
      expect(find.text('Ambiente de desarrollo · Fase 00'), findsOneWidget);

      await tester.ensureVisible(find.text('Explorar demostración visual'));
      await tester.tap(find.text('Explorar demostración visual'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('PowerZone Design System'), findsOneWidget);
      expect(find.text('Paleta cromática del prototipo'), findsOneWidget);
      expect(find.text('#173F35'), findsOneWidget);

      await tester.ensureVisible(find.text('Volver a bienvenida'));
      await tester.tap(find.text('Volver a bienvenida'));
      await tester.pumpAndSettle();

      expect(find.text('Tu espacio para entrenar mejor'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'PROD oculta el banner DEV y bloquea el acceso directo al catalogo',
      (WidgetTester tester) async {
        await tester.pumpWidget(_buildTestApp(config: AppConfig.prod()));
        await tester.pumpAndSettle();

        expect(find.text('Tu espacio para entrenar mejor'), findsOneWidget);
        expect(find.text('Ambiente de desarrollo · Fase 00'), findsNothing);
        expect(find.text('Explorar demostración visual'), findsNothing);

        final ProviderContainer container = ProviderScope.containerOf(
          tester.element(find.byType(PowerZoneApp)),
        );
        container.read(appRouterProvider).go('/design-preview');
        await tester.pumpAndSettle();

        expect(find.text('Ruta no encontrada'), findsNWidgets(2));
        expect(find.text('PowerZone Design System'), findsNothing);
      },
    );

    testWidgets('cambia entre modo claro y oscuro en tiempo de ejecucion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_buildTestApp(config: AppConfig.dev()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Oscuro'));
      await tester.tap(find.text('Oscuro'));
      await tester.pumpAndSettle();

      final BuildContext darkContext = tester.element(
        find.text('Tu espacio para entrenar mejor'),
      );
      expect(Theme.of(darkContext).brightness, Brightness.dark);
      expect(
        Theme.of(darkContext).scaffoldBackgroundColor,
        AppPalette.darkBackground,
      );

      await tester.ensureVisible(find.text('Claro'));
      await tester.tap(find.text('Claro'));
      await tester.pumpAndSettle();

      final BuildContext lightContext = tester.element(
        find.text('Tu espacio para entrenar mejor'),
      );
      expect(Theme.of(lightContext).brightness, Brightness.light);
      expect(
        Theme.of(lightContext).scaffoldBackgroundColor,
        AppPalette.smokeWhite,
      );
    });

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

      expect(find.text('Tu espacio para entrenar mejor'), findsOneWidget);
    });

    testWidgets(
      'renderiza sin desbordamientos en pantalla compacta, escalado 1.6x y movimiento reducido',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _buildTestApp(
            config: AppConfig.dev(),
            textScale: 1.6,
            surfaceSize: const Size(360, 640),
            disableAnimations: true,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.ensureVisible(find.text('Explorar demostración visual'));
        await tester.tap(find.text('Explorar demostración visual'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.text('PowerZone Design System'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
