import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';
import 'package:uts_powerzone/core/theme/app_glass_tokens.dart';
import 'package:uts_powerzone/core/theme/app_motion.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';
import 'package:uts_powerzone/core/theme/app_theme.dart';
import 'package:uts_powerzone/core/theme/app_typography.dart';

void main() {
  group('Integridad de tokens cromaticos y temas', () {
    test('contiene los 12 tokens hex exactos de Hatchable', () {
      expect(AppPalette.forest, const Color(0xFF173F35));
      expect(AppPalette.forestSecondary, const Color(0xFF24584A));
      expect(AppPalette.wine, const Color(0xFF6B2438));
      expect(AppPalette.cream, const Color(0xFFF1E7D2));
      expect(AppPalette.night, const Color(0xFF0D2230));
      expect(AppPalette.digitalBlue, const Color(0xFF4EA6D8));
      expect(AppPalette.smokeWhite, const Color(0xFFF7F8F4));
      expect(AppPalette.success, const Color(0xFF23845D));
      expect(AppPalette.error, const Color(0xFFB54736));
      expect(AppPalette.ink, const Color(0xFF152720));
      expect(AppPalette.muted, const Color(0xFF66756E));
      expect(AppPalette.border, const Color(0xFFDCE4DC));
    });

    test('tema claro y oscuro registran extensiones semanticas y glass', () {
      final ThemeData light = AppTheme.light();
      final ThemeData dark = AppTheme.dark();

      expect(light.brightness, Brightness.light);
      expect(dark.brightness, Brightness.dark);
      expect(light.scaffoldBackgroundColor, AppPalette.smokeWhite);
      expect(dark.scaffoldBackgroundColor, AppPalette.darkBackground);

      expect(light.extension<PzColorTheme>(), PzColorTheme.light);
      expect(dark.extension<PzColorTheme>(), PzColorTheme.dark);
      expect(light.extension<PzGlassTheme>(), PzGlassTheme.light);
      expect(dark.extension<PzGlassTheme>(), PzGlassTheme.dark);
    });

    test(
      'tipografia y dimensiones respetan escala y minimo tactil de 48 dp',
      () {
        final TextTheme textTheme = AppTypography.buildTextTheme(
          primaryText: AppPalette.ink,
          secondaryText: AppPalette.muted,
        );

        expect(textTheme.displaySmall?.fontFamily, 'Manrope');
        expect(textTheme.bodyLarge?.fontFamily, 'DM Sans');
        expect(AppSpacing.primaryButtonHeight, 52);
        expect(AppSpacing.minTouchTarget, 48);
        expect(AppSpacing.base, 4);
      },
    );

    test('PzGlassTheme resuelve variantes, alto contraste y transparencia reducida', () {
      final PzGlassStyle lightStyle = PzGlassTheme.light.resolve(
        PzGlassVariant.light,
      );
      final PzGlassStyle elevatedStyle = PzGlassTheme.light.resolve(
        PzGlassVariant.elevated,
      );
      final PzGlassStyle reducedStyle = PzGlassTheme.dark.resolve(
        PzGlassVariant.regular,
        reduceTransparency: true,
      );
      final PzGlassStyle highContrastStyle = PzGlassTheme.light.resolve(
        PzGlassVariant.regular,
        highContrast: true,
      );

      expect(elevatedStyle.blurSigma, greaterThan(lightStyle.blurSigma));
      expect(reducedStyle.blurSigma, 0);
      expect(reducedStyle.fillStart, AppPalette.darkSurfaceElevated);
      expect(
        highContrastStyle.borderWidth,
        greaterThan(lightStyle.borderWidth),
      );
    });

    testWidgets('AppMotion respeta preferencia de movimiento reducido', (
      WidgetTester tester,
    ) async {
      Duration normalDuration = Duration.zero;
      Duration reducedDuration = AppMotion.medium;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: false),
          child: Builder(
            builder: (BuildContext context) {
              normalDuration = AppMotion.durationOf(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (BuildContext context) {
              reducedDuration = AppMotion.durationOf(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(normalDuration, AppMotion.medium);
      expect(reducedDuration, Duration.zero);
    });
  });
}
