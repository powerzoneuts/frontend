import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/storage/appearance_preferences_repository.dart';

/// Gestor reactivo y persistente del modo de apariencia (Sistema, Claro, Oscuro).
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final AppearancePreferencesRepository repo = ref.watch(
      appearancePreferencesRepositoryProvider,
    );
    return repo.loadThemeMode();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state == mode) return;
    state = mode;
    await ref.read(appearancePreferencesRepositoryProvider).saveThemeMode(mode);
  }
}

final NotifierProvider<ThemeModeNotifier, ThemeMode> themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

/// Gestor reactivo y persistente de la opcion de transparencia reducida.
class ReduceTransparencyNotifier extends Notifier<bool> {
  @override
  bool build() {
    final AppearancePreferencesRepository repo = ref.watch(
      appearancePreferencesRepositoryProvider,
    );
    return repo.loadReduceTransparency();
  }

  Future<void> setReducedTransparency(bool value) async {
    if (state == value) return;
    state = value;
    await ref
        .read(appearancePreferencesRepositoryProvider)
        .saveReduceTransparency(value);
  }
}

final NotifierProvider<ReduceTransparencyNotifier, bool>
reduceTransparencyProvider = NotifierProvider<ReduceTransparencyNotifier, bool>(
  ReduceTransparencyNotifier.new,
);
