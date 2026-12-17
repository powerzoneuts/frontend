import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/app.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/core/security/input_sanitizers.dart';
import 'package:uts_powerzone/features/onboarding/data/repositories/supabase_onboarding_repository.dart';
import 'package:uts_powerzone/features/onboarding/domain/repositories/onboarding_repository.dart';

void main() {
  group('Sanitizadores y validaciones de encuesta y perfil', () {
    test(
      'normaliza decimales con coma o punto y valida maximo 2 decimales',
      () {
        expect(InputSanitizers.parseColombianDecimal('70,5'), 70.5);
        expect(InputSanitizers.parseColombianDecimal('70.25'), 70.25);
        expect(InputSanitizers.parseColombianDecimal('70,255'), isNull);
        expect(InputSanitizers.parseColombianDecimal('abc'), isNull);
      },
    );

    test('valida rangos de peso (35-250 kg) y estatura (120-230 cm)', () {
      expect(InputSanitizers.validateWeightKg('34.9'), isNotNull);
      expect(InputSanitizers.validateWeightKg('250.1'), isNotNull);
      expect(InputSanitizers.validateWeightKg('70,5'), isNull);

      expect(InputSanitizers.validateHeightCm('119'), isNotNull);
      expect(InputSanitizers.validateHeightCm('231'), isNotNull);
      expect(InputSanitizers.validateHeightCm('174,5'), isNull);
      expect(InputSanitizers.heightCmToMeters(175), closeTo(1.75, 0.0001));
    });

    test('calcula IMC orientativo y valida telefono opcional', () {
      final double bmi = InputSanitizers.calculateBmiPreview(
        weightKg: 70,
        heightCm: 175,
      );
      expect(bmi, closeTo(22.86, 0.01));

      expect(InputSanitizers.validatePhone(''), isNotNull);
      expect(InputSanitizers.validatePhone('123'), isNotNull);
      expect(InputSanitizers.validatePhone('3001234567'), isNull);
    });

    test('SupabaseOnboardingRepository bloquea persistencia real sin backend verificado', () async {
      final SupabaseOnboardingRepository repo = SupabaseOnboardingRepository(
        client: null,
      );
      expect(
        () => repo.acceptConsent(userId: 'u-1', policyVersion: '1.0'),
        throwsA(isA<OnboardingFailure>()),
      );
    });
  });

  group('Flujo completo DEV: consentimiento -> perfil -> encuesta 5 preguntas -> inicio protegido', () {
    testWidgets(
      'recorre todo el onboarding de estudiante nuevo sin permitir saltar pasos',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(AppConfig.devDemo()),
            ],
            child: const PowerZoneApp(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Continuar con Microsoft'));
        await tester.pumpAndSettle();

        // Paso 1: Consentimiento no premarcado, sin desbordamientos.
        expect(find.text('Tratamiento de datos'), findsOneWidget);
        expect(tester.takeException(), isNull);
        final Checkbox checkbox = tester.widget<Checkbox>(
          find.byType(Checkbox),
        );
        expect(checkbox.value, isFalse);

        await tester.ensureVisible(find.text('Aceptar y continuar'));
        await tester.tap(find.text('Aceptar y continuar'));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Debes aceptar expresamente el tratamiento de datos para continuar.',
          ),
          findsOneWidget,
        );

        await tester.ensureVisible(
          find.text(
            'He leído y acepto el tratamiento de mis datos personales e información física para los fines descritos.',
          ),
        );
        await tester.tap(
          find.text(
            'He leído y acepto el tratamiento de mis datos personales e información física para los fines descritos.',
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Aceptar y continuar'));
        await tester.tap(find.text('Aceptar y continuar'));
        await tester.pumpAndSettle();

        // Paso 2: Perfil inicial (un solo TextField editable: telefono, sin duplicar nombre).
        expect(find.text('Tu perfil institucional'), findsOneWidget);
        expect(find.text('Camila Torres'), findsOneWidget);
        expect(find.byType(TextField), findsOneWidget);

        await tester.enterText(find.byType(TextField), '3115557788');
        await tester.ensureVisible(find.text('Guardar y continuar'));
        await tester.tap(find.text('Guardar y continuar'));
        await tester.pumpAndSettle();

        // Paso 3: Encuesta de 5 preguntas.
        expect(find.text('Pregunta 1 de 5'), findsOneWidget);
        await tester.tap(find.text('Hipertrofia'));
        await tester.ensureVisible(find.text('Siguiente pregunta'));
        await tester.tap(find.text('Siguiente pregunta'));
        await tester.pumpAndSettle();

        expect(find.text('Pregunta 2 de 5'), findsOneWidget);
        await tester.tap(find.text('Moderado / Intermedio'));
        await tester.ensureVisible(find.text('Siguiente pregunta'));
        await tester.tap(find.text('Siguiente pregunta'));
        await tester.pumpAndSettle();

        // Retroceder conserva seleccion.
        expect(find.text('Pregunta 3 de 5'), findsOneWidget);
        await tester.ensureVisible(find.text('Pregunta anterior'));
        await tester.tap(find.text('Pregunta anterior'));
        await tester.pumpAndSettle();
        expect(find.text('Pregunta 2 de 5'), findsOneWidget);

        await tester.ensureVisible(find.text('Siguiente pregunta'));
        await tester.tap(find.text('Siguiente pregunta'));
        await tester.pumpAndSettle();

        expect(find.text('Pregunta 3 de 5'), findsOneWidget);
        await tester.tap(find.text('Musculación y fuerza'));
        await tester.ensureVisible(find.text('Siguiente pregunta'));
        await tester.tap(find.text('Siguiente pregunta'));
        await tester.pumpAndSettle();

        // Pregunta 4: ajuste por botones +/- y entrada directa con coma decimal e IMC.
        expect(find.text('Pregunta 4 de 5'), findsOneWidget);
        await tester.tap(find.byTooltip('Aumentar Peso actual (kg)'));
        await tester.pumpAndSettle();
        expect(find.text('70,5'), findsOneWidget);

        final Finder fields = find.byType(TextField);
        await tester.enterText(fields.at(0), '70,5');
        await tester.enterText(fields.at(1), '174');
        await tester.pumpAndSettle();
        expect(find.textContaining('Referencia IMC estimada:'), findsOneWidget);

        await tester.ensureVisible(find.text('Siguiente pregunta'));
        await tester.tap(find.text('Siguiente pregunta'));
        await tester.pumpAndSettle();

        // Pregunta 5: disponibilidad semanal.
        expect(find.text('Pregunta 5 de 5'), findsOneWidget);
        await tester.tap(find.text('3 días'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Finalizar encuesta'));
        await tester.tap(find.text('Finalizar encuesta'));
        await tester.pumpAndSettle();

        expect(find.text('Onboarding completado'), findsOneWidget);
        await tester.tap(find.text('Ir al inicio'));
        await tester.pumpAndSettle();

        expect(find.text('Hola, Camila'), findsOneWidget);
        expect(find.text('Acceso al gimnasio'), findsOneWidget);
        expect(find.text('Próxima reserva'), findsOneWidget);
        expect(find.text('Inicio'), findsOneWidget);
        expect(find.text('Perfil'), findsOneWidget);
      },
    );
  });
}
