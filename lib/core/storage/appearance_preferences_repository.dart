import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Abstraccion para persistencia local de preferencias de apariencia.
///
/// Solo almacena preferencias visuales no sensibles (`ThemeMode` y
/// reduccion de transparencia); nunca datos personales ni credenciales.
abstract interface class AppearancePreferencesRepository {
  ThemeMode loadThemeMode();
  Future<void> saveThemeMode(ThemeMode mode);

  bool loadReduceTransparency();
  Future<void> saveReduceTransparency(bool value);
}

/// Implementacion respaldada por [SharedPreferences].
class SharedPreferencesAppearanceRepository
    implements AppearancePreferencesRepository {
  SharedPreferencesAppearanceRepository(this._prefs);

  static const String _themeModeKey = 'pz_appearance_theme_mode';
  static const String _reduceTransparencyKey = 'pz_appearance_reduce_transp';

  final SharedPreferences _prefs;

  @override
  ThemeMode loadThemeMode() {
    final String? stored = _prefs.getString(_themeModeKey);
    return switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) {
    final String value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    return _prefs.setString(_themeModeKey, value);
  }

  @override
  bool loadReduceTransparency() {
    return _prefs.getBool(_reduceTransparencyKey) ?? false;
  }

  @override
  Future<void> saveReduceTransparency(bool value) {
    return _prefs.setBool(_reduceTransparencyKey, value);
  }
}

/// Repositorio en memoria para pruebas unitarias y de widgets.
class InMemoryAppearancePreferencesRepository
    implements AppearancePreferencesRepository {
  InMemoryAppearancePreferencesRepository({
    ThemeMode initialThemeMode = ThemeMode.system,
    bool initialReduceTransparency = false,
  }) : _themeMode = initialThemeMode,
       _reduceTransparency = initialReduceTransparency;

  ThemeMode _themeMode;
  bool _reduceTransparency;

  @override
  ThemeMode loadThemeMode() => _themeMode;

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    _themeMode = mode;
  }

  @override
  bool loadReduceTransparency() => _reduceTransparency;

  @override
  Future<void> saveReduceTransparency(bool value) async {
    _reduceTransparency = value;
  }
}

/// Proveedor del repositorio de preferencias de apariencia.
///
/// En tiempo de ejecucion real se sobrescribe en [bootstrap] con
/// [SharedPreferencesAppearanceRepository].
final Provider<AppearancePreferencesRepository>
appearancePreferencesRepositoryProvider =
    Provider<AppearancePreferencesRepository>(
      (Ref ref) => InMemoryAppearancePreferencesRepository(),
    );
