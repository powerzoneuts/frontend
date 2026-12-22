# Arquitectura del Frontend — UTS POWER ZONE

## 1. Principios rectores

El proyecto conserva intacta la arquitectura aprobada en las Fases 00 y 01 y la expande en Fase 02 con capas completas `domain/` y `data/` para los módulos con contratos reales (`auth` y `onboarding`):

- **Feature-First:** organización por funcionalidades bajo `lib/features/<feature>/`.
- **Clean Architecture:** separación estricta entre `domain/` (entidades, contratos y casos de uso puros), `data/` (DTOs, datasources, repositorios oficiales y simulador `DEV`) y `presentation/` (providers, ViewModels Riverpod y pantallas).
- **MVVM + Riverpod 3:** `AuthController`, `OnboardingController`, `ThemeModeNotifier`, `ReduceTransparencyNotifier`, `WelcomeViewModel` y `DesignPreviewViewModel`.
- **GoRouter con guardas reactivas:** enrutamiento declarativo conectado a `AuthState` mediante `resolveAppRedirect`, conservando la exclusión de `/design-preview` y simulaciones en `PROD`.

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
│   │   ├── app_config.dart           # PROD deshabilita enableDesignPreview y enableDevAuthSimulation
│   │   ├── app_config_provider.dart
│   │   ├── app_environment.dart
│   │   └── supabase_config.dart      # Configuracion externa via --dart-define
│   ├── constants/
│   │   └── app_constants.dart
│   ├── errors/
│   │   └── app_failure.dart
│   ├── security/
│   │   ├── input_sanitizers.dart     # Validacion de decimales es_CO, rangos corporales y telefono
│   │   ├── secure_storage_service.dart
│   │   └── supabase_secure_storage.dart
│   ├── storage/
│   │   └── appearance_preferences_repository.dart # Solo preferencia visual local
│   ├── utils/
│   │   └── spanish_date_formatter.dart # Formato es_CO unificado (Inicio, Horarios, Acceso)
│   └── theme/
│       ├── app_colors.dart           # AppPalette + PzColorTheme (incluye warning/disabled)
│       ├── app_glass_tokens.dart     # PzGlassTheme + PzGlassVariant (light/regular/elevated)
│       ├── app_motion.dart           # AppMotion + PzAnimatedVisibility + PzAnimatedStateSwitcher
│       ├── app_spacing.dart          # Base 4dp, dimensiones y radios
│       ├── app_theme.dart            # ThemeData.light() / ThemeData.dark()
│       ├── app_typography.dart       # Manrope + DM Sans locales
│       └── theme_mode_provider.dart  # ThemeModeNotifier y ReduceTransparencyNotifier
├── features/
│   ├── access/
│   │   ├── data/                     # DevDemoAccessRepository, SupabaseAccessRepository, geolocator/camera
│   │   ├── domain/                   # Entidades Access*, AccessFailure, AccessRepository, servicios y casos de uso
│   │   └── presentation/             # AccessController, ScannerController, AccessTabScreen, AccessScannerScreen, QrPassCard
│   ├── auth/
│   │   ├── data/                     # DTOs, SupabaseAuthDatasource, repositorios Supabase y DEV
│   │   ├── domain/                   # Entidades, AuthState, AuthRepository y casos de uso
│   │   └── presentation/             # AuthController, providers y pantallas A02-A04 + AuthStatus
│   ├── home/
│   │   ├── data/                     # DevDemoHomeDashboardRepository y SupabaseHomeDashboardRepository
│   │   ├── domain/                   # StudentDashboardSummary y contrato HomeDashboardRepository
│   │   └── presentation/             # Shell 5 pestanas Liquid Glass, Dashboard S01 y subvistas
│   ├── notifications/
│   │   ├── data/                     # DevDemo/Supabase NotificationsRepository y permission_handler
│   │   ├── domain/                   # Entidades NoticeItem, NoticeTargetRoute, preferencias y contratos
│   │   └── presentation/             # NoticesController, NotificationPreferencesController y pantallas
│   ├── onboarding/
│   │   ├── data/                     # Repositorios Supabase (pendiente backend) y simulado DEV
│   │   ├── domain/                   # ConsentPolicy, InitialSurveyDraft y contrato OnboardingRepository
│   │   └── presentation/             # OnboardingController, Consent, Profile, Survey 5p y Complete
│   ├── schedules/
│   │   ├── data/                     # DevDemoSchedulesRepository y SupabaseSchedulesRepository
│   │   ├── domain/                   # Entidades Schedule*/Reservation*, ScheduleFailure, SchedulesRepository
│   │   └── presentation/             # SchedulesController, providers y SchedulesTabScreen (S05-S07)
│   ├── training/
│   │   ├── data/                     # DevDemo/Supabase para Routines y Progress
│   │   ├── domain/                   # Entidades DailyRoutinePlan, PhysicalProgressRecord, repositorios
│   │   └── presentation/             # RoutinesScreen, ProgressScreen, WeightEvolutionChart y ViewModels
│   └── design_preview/presentation/  # Catalogo interno solo DEV (main_design_system.dart)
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
├── main_demo.dart                    # Demostracion DEV aislada con estudiante ficticio
├── main_design_system.dart           # Catalogo interno Design System solo DEV
└── main_prod.dart
```

## 3. Decisiones clave y Directiva Permanente (Fases 01–03)

1. **Compatibilidad total y guía oficial de diseño:** todos los componentes `Pz*` y `design_system.dart` se rigen por el estándar aprobado **Premium Fitness Liquid Glass v1.0** ([DESIGN_SYSTEM.md](DESIGN_SYSTEM.md)) y se reutilizan en login, onboarding, dashboard `S01`, los cinco destinos principales y nuevos módulos sin duplicación de estilos.
2. **Entrada directa al Login y apariencia desacoplada:** sin sesión activa la app inicia directamente en `LoginScreen` (`/auth/login`) sin bienvenida intermedia ni cinta `DEBUG`. El Dashboard `S01` ofrece un icono compacto de sol/luna y `Perfil` concentra las opciones completas de apariencia (`ThemeMode` y transparencia reducida).
3. **Navegación inferior permanente en Shell único:** `StatefulShellRoute.indexedStack` implementa los cinco destinos oficiales (`Inicio`, `Acceso`, `Horarios`, `Avisos`, `Perfil`) compartiendo `PzFloatingBottomNav`. Las fases 04–07 evolucionan estas mismas vistas sin crear dashboards independientes.
4. **Persistencia segregada por sensibilidad:** `SharedPreferences` persiste únicamente apariencia visual (`ThemeMode` y transparencia reducida); sesiones OAuth y verificadores PKCE utilizan exclusivamente `FlutterSecureStorage`.
5. **Aislamiento de ambientes (`PROD` vs `DEV`):** `AppConfig.prod()` deshabilita `enableDesignPreview`, `demoMode` y `enableDevAuthSimulation` (incluso ante `dart-define` o navegación directa). `main_demo.dart` y `main_design_system.dart` son exclusivos de `DEV`.
6. **Control de acceso fail-closed:** un error al consultar roles o un perfil inactivo siempre deniega rutas operativas; nunca se infiere el rol desde el dominio del correo.
