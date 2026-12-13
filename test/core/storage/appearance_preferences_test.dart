import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uts_powerzone/core/storage/appearance_preferences_repository.dart';
import 'package:uts_powerzone/core/theme/theme_mode_provider.dart';

void main() {
  group('Persistencia local de preferencias de apariencia', () {
    test(
      'guarda y restaura ThemeMode y transparencia reducida entre reinicios',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final SharedPreferencesAppearanceRepository repo1 =
            SharedPreferencesAppearanceRepository(prefs);

        final ProviderContainer container1 = ProviderContainer(
          overrides: [
            appearancePreferencesRepositoryProvider.overrideWithValue(repo1),
          ],
        );

        expect(container1.read(themeModeProvider), ThemeMode.system);
        expect(container1.read(reduceTransparencyProvider), isFalse);

        await container1
            .read(themeModeProvider.notifier)
            .setThemeMode(ThemeMode.dark);
        await container1
            .read(reduceTransparencyProvider.notifier)
            .setReducedTransparency(true);
        container1.dispose();

        // Simula un nuevo arranque leyendo desde el mismo almacenamiento local.
        final SharedPreferences prefs2 = await SharedPreferences.getInstance();
        final SharedPreferencesAppearanceRepository repo2 =
            SharedPreferencesAppearanceRepository(prefs2);
        final ProviderContainer container2 = ProviderContainer(
          overrides: [
            appearancePreferencesRepositoryProvider.overrideWithValue(repo2),
          ],
        );

        expect(container2.read(themeModeProvider), ThemeMode.dark);
        expect(container2.read(reduceTransparencyProvider), isTrue);
        container2.dispose();
      },
    );
  });
}
