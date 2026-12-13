# Arquitectura del Frontend — UTS POWER ZONE

## 1. Principios rectores

El proyecto conserva intacta la arquitectura aprobada en la Fase 00:

- **Feature-First:** organización por funcionalidades bajo `lib/features/<feature>/`.
- **Clean Architecture progresiva:** separación clara entre presentación (`presentation/`), núcleo transversal (`core/`) y componentes compartidos (`shared/`), incorporando `domain/` y `data/` únicamente cuando exista lógica o fuente de datos real.
- **MVVM + Riverpod 3:** estado inmutable expuesto por `Notifier` / `NotifierProvider` (`ThemeModeNotifier`, `ReduceTransparencyNotifier`, `WelcomeViewModel`, `DesignPreviewViewModel`).
- **GoRouter:** enrutamiento declarativo con protección de ambiente en `PROD` (`enableDesignPreview: false` excluye la ruta `/design-preview` incluso ante navegación directa por URL).

## 2. Estructura de carpetas (`lib/`)

```text
lib/
├── app/
│   ├── app.dart
│   ├── bootstrap.dart                # Inicializa SharedPreferences y ProviderScope
│   └── router/
│       ├── app_router.dart
│       ├── app_routes.dart
│       └── unknown_route_screen.dart
├── core/
│   ├── config/
│   │   ├── app_config.dart           # PROD deshabilita enableDesignPreview
│   │   ├── app_config_provider.dart
│   │   └── app_environment.dart
│   ├── constants/
│   │   └── app_constants.dart
│   ├── errors/
│   │   └── app_failure.dart
│   ├── storage/
│   │   └── appearance_preferences_repository.dart # Persistencia visual local
│   └── theme/
│       ├── app_colors.dart           # AppPalette + PzColorTheme (incluye warning/disabled)
│       ├── app_glass_tokens.dart     # PzGlassTheme + PzGlassVariant (light/regular/elevated)
│       ├── app_motion.dart           # AppMotion + PzAnimatedVisibility + PzAnimatedStateSwitcher
│       ├── app_spacing.dart          # Base 4dp, dimensiones y radios
│       ├── app_theme.dart            # ThemeData.light() / ThemeData.dark()
│       ├── app_typography.dart       # Manrope + DM Sans locales
│       └── theme_mode_provider.dart  # ThemeModeNotifier y ReduceTransparencyNotifier
├── features/
│   ├── welcome/presentation/
│   └── design_preview/presentation/
│       ├── widgets/                  # Secciones modulares del catalogo
│       ├── design_preview_screen.dart
│       └── design_preview_view_model.dart
├── l10n/
├── shared/widgets/
│   ├── buttons/pz_buttons.dart       # Terciario, destructivo, icono, FAB, vidrio, auth externo
│   ├── feedback/pz_feedback.dart     # Skeleton, PzStatusView, PzBanner, SnackBar, Badge, Progreso
│   ├── inputs/pz_inputs.dart         # Texto, numerico, busqueda, dropdown, segmentado, checks, fecha, slider
│   ├── navigation/pz_navigation.dart # PzTopBar, PzFloatingBottomNav
│   ├── overlays/pz_overlays.dart     # PzDialog, PzBottomSheet, PzContextMenuButton, PzOverlayBanner
│   ├── surfaces/pz_cards.dart        # Tarjetas, lista, seccion, badges, chips, avatar, divisor
│   ├── design_system.dart            # Barrel central del sistema de diseno
│   └── pz_*.dart                     # Widgets base de Fase 00 preservados por compatibilidad
├── main_dev.dart
└── main_prod.dart
```

## 3. Decisiones clave de Fase 01

1. **Compatibilidad total con Fase 00:** todos los imports directos `lib/shared/widgets/pz_*.dart` continúan vigentes y se añade `design_system.dart` como punto único recomendado para nuevas pantallas.
2. **Persistencia desacoplada:** `AppearancePreferencesRepository` separa la interfaz de almacenamiento de `SharedPreferences`, permitiendo pruebas deterministas con `InMemoryAppearancePreferencesRepository` y `SharedPreferences.setMockInitialValues`.
3. **Restricción del catálogo en PROD:** en `AppConfig.prod()`, `enableDesignPreview` es `false`; el enrutador omite `/design-preview` y `WelcomeScreen` oculta el acceso al catálogo interno.
4. **Cero acoplamiento a dominio del gimnasio:** ningún widget en `lib/shared/widgets/` depende de modelos de reservas, QR, rutinas o Supabase.
