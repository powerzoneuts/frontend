# UTS POWER ZONE — Frontend

Aplicación móvil institucional para la gestión del gimnasio de las **Unidades Tecnológicas de Santander (UTS)** (Propuesta `65-2026-255`).

> **Estado actual:** **Monorepo frontend consolidado (`https://github.com/powerzoneuts/frontend.git`).** Contiene la **app móvil del estudiante** (`F00`–`F07-A`) en la raíz y el **dashboard web de entrenadores y administradores** (`F08-A`) en `dashboard-web/`, ambos bajo el estándar **Premium Fitness Liquid Glass v1.0** ([docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md)) y con `pubspec.yaml`, dependencias, pruebas y builds independientes. **Bloque `02-B` y `F04-B`–`F08-B` bloqueados** por integración backend real; **Fase 09 no iniciada**.

## Estructura del monorepo

- `./` — **App móvil del estudiante** (Flutter Android: `lib/`, `test/`, `android/`, `pubspec.yaml`).
- `./dashboard-web/` — **Dashboard web operativo** (Flutter Web: `lib/`, `test/`, `web/`, `pubspec.yaml`, `docs/adr/ADR-ARQ02-FLUTTER-WEB.md`).

### Comandos oficiales

```powershell
# App móvil (desde la raíz D:\power_zone_frontend\frontend)
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test -r expanded --concurrency=1
flutter build apk --debug --flavor dev -t lib/main_dev.dart
flutter build apk --debug --flavor prod -t lib/main_prod.dart

# Dashboard web (desde D:\power_zone_frontend\frontend\dashboard-web)
cd dashboard-web
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test -r expanded --concurrency=1
flutter build web -t lib/main_dev.dart
flutter build web -t lib/main_demo.dart --dart-define=PZ_DEMO_MODE=true --dart-define=PZ_DEMO_ROLE=admin
flutter build web -t lib/main_prod.dart
```

---

## Requisitos técnicos

- **Flutter:** `3.50.3` (canal `stable`)
- **Dart:** `3.14.3`
- **Android SDK:** `36.1.0` (compatibilidad mínima **Android 8.0 / API 26**)
- **Java:** OpenJDK `21.0.10`

---

## Instalación

```cmd
flutter pub get
flutter gen-l10n
```

---

## Dependencias

| Paquete | Versión | Propósito |
|---|---|---|
| `flutter_riverpod` | `^3.5.0` | Gestión de estado MVVM e inyección de dependencias |
| `go_router` | `^18.2.0` | Enrutamiento declarativo y protección de rutas |
| `flutter_localizations` | SDK | Soporte regional `es_CO` / `es` |
| `intl` | `^0.20.3` | Soporte de internacionalización |
| `material_ui` | `^1.13.0` | API Material en Flutter `3.50.3` |
| `shared_preferences` | `^2.5.6` | Persistencia local ligera de apariencia (`ThemeMode` y transparencia reducida) |
| `supabase_flutter` | `^2.18.5` | Adaptador oficial de Supabase Auth (`OAuthProvider.azure` PKCE) y PostgREST |
| `flutter_secure_storage` | `^11.2.0` | Almacenamiento cifrado de sesión y verificadores PKCE (sustituye `SharedPreferences`) |
| `flutter_lints` | `^6.0.0` | Reglas de análisis estático |
| `flutter_test` | SDK | Pruebas unitarias y de widgets |

---

## Configuración de ambientes (Flavors Android)

- **`dev`** (`lib/main_dev.dart`):
  - `applicationId` provisional: `co.edu.uts.powerzone.app.dev`
  - Nombre visible: `UTS POWER ZONE` (`UTS POWER ZONE (Demo)` solo en modo demostración)
  - Recorrido normal limpio orientado al usuario final (sin banners de fases, paneles técnicos ni accesos visibles al catálogo).
- **`prod`** (`lib/main_prod.dart`):
  - `applicationId` provisional: `co.edu.uts.powerzone.app`
  - Nombre visible: `UTS POWER ZONE`
  - Rechaza estrictamente simulaciones (`enableDevAuthSimulation: false`, `demoMode: false`) y el catálogo interno (`enableDesignPreview: false`), incluso si se pasan parámetros `dart-define` o se intenta navegar directo a `/design-preview`.

## Comandos oficiales de ejecución (Bloque 02-A)

- **Aplicación normal (DEV sin simulaciones):**
```cmd
flutter run --flavor dev -t lib/main_dev.dart
```
- **Aplicación normal (PROD):**
```cmd
flutter run --flavor prod -t lib/main_prod.dart
```
- **Aplicación DEV con demostración integrada (estudiante ficticio recorriendo todo el flujo real):**
```cmd
flutter run --flavor dev -t lib/main_demo.dart
```
*(Alternativa equivalente por parámetro: `flutter run --flavor dev -t lib/main_dev.dart --dart-define=PZ_DEMO_MODE=true`; opcionalmente `--dart-define=PZ_DEMO_SCENARIO=existing` para usuario con onboarding previo).*
- **Herramienta interna aislada del Design System (solo DEV):**
```cmd
flutter run --flavor dev -t lib/main_design_system.dart
```
*(Alternativa equivalente: `flutter run --flavor dev -t lib/main_dev.dart --dart-define=PZ_DESIGN_CATALOG=true`).*

Verificación con parámetros externos de Supabase (opcional, ver `.env.example`):

```cmd
flutter run --flavor dev -t lib/main_dev.dart --dart-define=SUPABASE_URL=https://tu-proyecto.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=tu-publishable-key
```

> **Aviso:** El identificador `co.edu.uts.powerzone.app` continúa siendo **provisional** y requiere validación institucional antes de publicación.

---

## Ejecución, pruebas y compilación

```cmd
dart format lib test
flutter analyze
flutter test -r expanded
flutter build apk --debug --flavor dev -t lib/main_dev.dart
flutter build apk --debug --flavor prod -t lib/main_prod.dart
```

---

## Autenticación institucional y limitaciones (Fase 02)

- La autenticación se diseña exclusivamente para **Microsoft Entra ID + Supabase Auth** (`@correo.uts.edu.co` y `@uts.edu.co`), con roles desde `public.user_roles` (`public.profiles` + `public.roles`) y estrategia *fail-closed*.
- El **Bloque 02-B** (credenciales reales de Supabase, tenant Microsoft Entra ID, políticas RLS y pruebas con cuentas UTS) permanece pendiente de provisión institucional y no se dio por completado con simulaciones DEV.
- En Fase 02 no existen QR dinámico, geolocalización, reservas reales, rutinas operativas ni notificaciones push.
