import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/core/constants/app_constants.dart';
import 'package:uts_powerzone/core/theme/app_theme.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

Widget _wrapWidget(Widget child, {ThemeData? theme}) {
  return ProviderScope(
    overrides: [appConfigProvider.overrideWithValue(AppConfig.dev())],
    child: MaterialApp(
      theme: theme ?? AppTheme.light(),
      locale: AppConstants.defaultLocale,
      supportedLocales: AppConstants.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  group('Comportamiento de componentes compartidos', () {
    testWidgets(
      'PzPrimaryButton ejecuta callback, respeta deshabilitado y carga',
      (WidgetTester tester) async {
        int taps = 0;

        await tester.pumpWidget(
          _wrapWidget(
            PzPrimaryButton(label: 'Continuar', onPressed: () => taps++),
          ),
        );

        await tester.tap(find.text('Continuar'));
        await tester.pump();
        expect(taps, 1);

        await tester.pumpWidget(
          _wrapWidget(
            PzPrimaryButton(
              label: 'Cargando',
              isLoading: true,
              onPressed: () => taps++,
            ),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.tap(find.byType(ElevatedButton));
        await tester.pump();
        expect(taps, 1);

        await tester.pumpWidget(
          _wrapWidget(
            const PzPrimaryButton(label: 'Inactivo', onPressed: null),
          ),
        );
        await tester.tap(find.text('Inactivo'));
        await tester.pump();
        expect(taps, 1);
      },
    );

    testWidgets('PzSecondaryButton y PzErrorState ejecutan acciones', (
      WidgetTester tester,
    ) async {
      int secondaryTaps = 0;
      int retryTaps = 0;

      await tester.pumpWidget(
        _wrapWidget(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              PzSecondaryButton(
                label: 'Secundario',
                onPressed: () => secondaryTaps++,
              ),
              PzErrorState(
                title: 'Error de prueba',
                message: 'Detalle del error',
                onRetry: () => retryTaps++,
              ),
              const PzLoadingIndicator(message: 'Cargando datos…'),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Secundario'));
      await tester.tap(find.text('Reintentar'));
      await tester.pump();

      expect(secondaryTaps, 1);
      expect(retryTaps, 1);
      expect(find.text('Cargando datos…'), findsOneWidget);
    });

    testWidgets(
      'PzThemeSelector notifica cambio entre Sistema, Claro y Oscuro',
      (WidgetTester tester) async {
        ThemeMode current = ThemeMode.system;

        await tester.pumpWidget(
          _wrapWidget(
            StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return PzThemeSelector(
                  selectedMode: current,
                  onChanged: (ThemeMode mode) => setState(() => current = mode),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Oscuro'));
        await tester.pumpAndSettle();
        expect(current, ThemeMode.dark);

        await tester.tap(find.text('Claro'));
        await tester.pumpAndSettle();
        expect(current, ThemeMode.light);
      },
    );

    testWidgets(
      'PzGlassSurface omite BackdropFilter cuando enableBlur es false',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _wrapWidget(
            const PzGlassSurface(enableBlur: false, child: Text('Contenido')),
          ),
        );

        expect(find.byType(BackdropFilter), findsNothing);
        expect(find.text('Contenido'), findsOneWidget);

        await tester.pumpWidget(
          _wrapWidget(
            const PzGlassSurface(enableBlur: true, child: Text('Contenido')),
          ),
        );

        expect(find.byType(BackdropFilter), findsOneWidget);
      },
    );

    testWidgets('variantes de botones responden a interaccion y estados', (
      WidgetTester tester,
    ) async {
      int glassTaps = 0;
      int tertiaryTaps = 0;
      int destructiveTaps = 0;
      int iconTaps = 0;

      await tester.pumpWidget(
        _wrapWidget(
          Column(
            children: <Widget>[
              PzGlassButton(label: 'Vidrio', onPressed: () => glassTaps++),
              PzTertiaryButton(
                label: 'Terciario',
                onPressed: () => tertiaryTaps++,
              ),
              PzDestructiveButton(
                label: 'Eliminar',
                onPressed: () => destructiveTaps++,
              ),
              PzIconButton(
                icon: Icons.add_rounded,
                tooltip: 'Agregar',
                onPressed: () => iconTaps++,
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Vidrio'));
      await tester.tap(find.text('Terciario'));
      await tester.tap(find.text('Eliminar'));
      await tester.tap(find.byTooltip('Agregar'));
      await tester.pump();

      expect(glassTaps, 1);
      expect(tertiaryTaps, 1);
      expect(destructiveTaps, 1);
      expect(iconTaps, 1);
    });

    testWidgets(
      'formularios muestran etiqueta, error visual y actualizan controles',
      (WidgetTester tester) async {
        bool switchState = false;
        String segment = 'a';
        String enteredText = '';

        await tester.pumpWidget(
          _wrapWidget(
            StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return Column(
                  children: <Widget>[
                    PzTextField(
                      label: 'Nombre visible',
                      errorText: 'Campo requerido',
                      onChanged: (String v) => enteredText = v,
                    ),
                    PzSwitchTile(
                      label: 'Preferencia visual',
                      value: switchState,
                      onChanged: (bool next) =>
                          setState(() => switchState = next),
                    ),
                    PzSegmentedControl<String>(
                      selectedValue: segment,
                      options: const <PzSegmentOption<String>>[
                        PzSegmentOption<String>(value: 'a', label: 'Uno'),
                        PzSegmentOption<String>(value: 'b', label: 'Dos'),
                      ],
                      onChanged: (String next) =>
                          setState(() => segment = next),
                    ),
                  ],
                );
              },
            ),
          ),
        );

        expect(find.text('Nombre visible'), findsOneWidget);
        expect(find.text('Campo requerido'), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'Prueba');
        await tester.tap(find.text('Preferencia visual'));
        await tester.tap(find.text('Dos'));
        await tester.pumpAndSettle();

        expect(enteredText, 'Prueba');
        expect(switchState, isTrue);
        expect(segment, 'b');
      },
    );

    testWidgets('PzFloatingBottomNav renderiza 5 destinos y cambia seleccion', (
      WidgetTester tester,
    ) async {
      int selected = 0;

      await tester.pumpWidget(
        _wrapWidget(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return PzFloatingBottomNav(
                destinations: PzFloatingBottomNav.studentDestinations(
                  noticesBadge: 4,
                ),
                selectedIndex: selected,
                onDestinationSelected: (int i) => setState(() => selected = i),
              );
            },
          ),
        ),
      );

      expect(find.text('Inicio'), findsOneWidget);
      expect(find.text('Acceso'), findsOneWidget);
      expect(find.text('Horarios'), findsOneWidget);
      expect(find.text('Avisos'), findsOneWidget);
      expect(find.text('Perfil'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);

      await tester.tap(find.text('Horarios'));
      await tester.pumpAndSettle();
      expect(selected, 2);
    });

    testWidgets('dialogo y bottom sheet abren y cierran correctamente', (
      WidgetTester tester,
    ) async {
      bool? confirmed;

      await tester.pumpWidget(
        _wrapWidget(
          Builder(
            builder: (BuildContext context) {
              return Column(
                children: <Widget>[
                  PzPrimaryButton(
                    label: 'Abrir confirmación',
                    onPressed: () async {
                      confirmed = await showPzConfirmDialog(
                        context: context,
                        title: 'Título confirmación',
                        message: 'Mensaje de prueba',
                        confirmLabel: 'Sí, continuar',
                      );
                    },
                  ),
                  PzSecondaryButton(
                    label: 'Abrir hoja',
                    onPressed: () {
                      showPzBottomSheet<void>(
                        context: context,
                        title: 'Hoja de prueba',
                        builder: (BuildContext sheetContext) =>
                            const Text('Contenido hoja'),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Abrir confirmación'));
      await tester.pumpAndSettle();
      expect(find.text('Título confirmación'), findsOneWidget);

      await tester.tap(find.text('Sí, continuar'));
      await tester.pumpAndSettle();
      expect(confirmed, isTrue);

      await tester.tap(find.text('Abrir hoja'));
      await tester.pumpAndSettle();
      expect(find.text('Hoja de prueba'), findsOneWidget);
      expect(find.text('Contenido hoja'), findsOneWidget);
    });

    testWidgets('PzStatusView y PzSkeletonCard muestran estados accesibles', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrapWidget(
          const Column(
            children: <Widget>[
              PzSkeletonCard(),
              PzStatusView(
                kind: PzStatusKind.offline,
                title: 'Sin conexión',
                message: 'La validación no se ha confirmado.',
              ),
            ],
          ),
        ),
      );

      expect(find.byType(PzSkeletonCard), findsOneWidget);
      expect(find.text('Sin conexión'), findsOneWidget);
      expect(find.text('La validación no se ha confirmado.'), findsOneWidget);
    });

    testWidgets('variantes de botones responden a interaccion y estados', (
      WidgetTester tester,
    ) async {
      int glassTaps = 0;
      int tertiaryTaps = 0;
      int destructiveTaps = 0;
      int iconTaps = 0;

      await tester.pumpWidget(
        _wrapWidget(
          Column(
            children: <Widget>[
              PzGlassButton(label: 'Vidrio', onPressed: () => glassTaps++),
              PzTertiaryButton(
                label: 'Terciario',
                onPressed: () => tertiaryTaps++,
              ),
              PzDestructiveButton(
                label: 'Eliminar',
                onPressed: () => destructiveTaps++,
              ),
              PzIconButton(
                icon: Icons.add_rounded,
                tooltip: 'Agregar',
                onPressed: () => iconTaps++,
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Vidrio'));
      await tester.tap(find.text('Terciario'));
      await tester.tap(find.text('Eliminar'));
      await tester.tap(find.byTooltip('Agregar'));
      await tester.pump();

      expect(glassTaps, 1);
      expect(tertiaryTaps, 1);
      expect(destructiveTaps, 1);
      expect(iconTaps, 1);
    });

    testWidgets(
      'formularios muestran etiqueta, error visual y actualizan controles',
      (WidgetTester tester) async {
        bool switchState = false;
        String segment = 'a';
        String enteredText = '';

        await tester.pumpWidget(
          _wrapWidget(
            StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return Column(
                  children: <Widget>[
                    PzTextField(
                      label: 'Nombre visible',
                      errorText: 'Campo requerido',
                      onChanged: (String v) => enteredText = v,
                    ),
                    PzSwitchTile(
                      label: 'Preferencia visual',
                      value: switchState,
                      onChanged: (bool next) =>
                          setState(() => switchState = next),
                    ),
                    PzSegmentedControl<String>(
                      selectedValue: segment,
                      options: const <PzSegmentOption<String>>[
                        PzSegmentOption<String>(value: 'a', label: 'Uno'),
                        PzSegmentOption<String>(value: 'b', label: 'Dos'),
                      ],
                      onChanged: (String next) =>
                          setState(() => segment = next),
                    ),
                  ],
                );
              },
            ),
          ),
        );

        expect(find.text('Nombre visible'), findsOneWidget);
        expect(find.text('Campo requerido'), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'Prueba');
        await tester.tap(find.text('Preferencia visual'));
        await tester.tap(find.text('Dos'));
        await tester.pumpAndSettle();

        expect(enteredText, 'Prueba');
        expect(switchState, isTrue);
        expect(segment, 'b');
      },
    );

    testWidgets('PzFloatingBottomNav renderiza 5 destinos y cambia seleccion', (
      WidgetTester tester,
    ) async {
      int selected = 0;

      await tester.pumpWidget(
        _wrapWidget(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return PzFloatingBottomNav(
                destinations: PzFloatingBottomNav.studentDestinations(
                  noticesBadge: 4,
                ),
                selectedIndex: selected,
                onDestinationSelected: (int i) => setState(() => selected = i),
              );
            },
          ),
        ),
      );

      expect(find.text('Inicio'), findsOneWidget);
      expect(find.text('Acceso'), findsOneWidget);
      expect(find.text('Horarios'), findsOneWidget);
      expect(find.text('Avisos'), findsOneWidget);
      expect(find.text('Perfil'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);

      await tester.tap(find.text('Horarios'));
      await tester.pumpAndSettle();
      expect(selected, 2);
    });

    testWidgets('dialogo y bottom sheet abren y cierran correctamente', (
      WidgetTester tester,
    ) async {
      bool? confirmed;

      await tester.pumpWidget(
        _wrapWidget(
          Builder(
            builder: (BuildContext context) {
              return Column(
                children: <Widget>[
                  PzPrimaryButton(
                    label: 'Abrir confirmación',
                    onPressed: () async {
                      confirmed = await showPzConfirmDialog(
                        context: context,
                        title: 'Título confirmación',
                        message: 'Mensaje de prueba',
                        confirmLabel: 'Sí, continuar',
                      );
                    },
                  ),
                  PzSecondaryButton(
                    label: 'Abrir hoja',
                    onPressed: () {
                      showPzBottomSheet<void>(
                        context: context,
                        title: 'Hoja de prueba',
                        builder: (BuildContext sheetContext) =>
                            const Text('Contenido hoja'),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Abrir confirmación'));
      await tester.pumpAndSettle();
      expect(find.text('Título confirmación'), findsOneWidget);

      await tester.tap(find.text('Sí, continuar'));
      await tester.pumpAndSettle();
      expect(confirmed, isTrue);

      await tester.tap(find.text('Abrir hoja'));
      await tester.pumpAndSettle();
      expect(find.text('Hoja de prueba'), findsOneWidget);
      expect(find.text('Contenido hoja'), findsOneWidget);
    });

    testWidgets('PzStatusView y PzSkeletonCard muestran estados accesibles', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrapWidget(
          const Column(
            children: <Widget>[
              PzSkeletonCard(),
              PzStatusView(
                kind: PzStatusKind.offline,
                title: 'Sin conexión',
                message: 'La validación no se ha confirmado.',
              ),
            ],
          ),
        ),
      );

      expect(find.byType(PzSkeletonCard), findsOneWidget);
      expect(find.text('Sin conexión'), findsOneWidget);
      expect(find.text('La validación no se ha confirmado.'), findsOneWidget);
    });
  });
}
