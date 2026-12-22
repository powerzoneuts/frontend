# UTS POWER ZONE — Dashboard Web (`F08-A`)

Panel operativo en **Flutter Web** para **entrenadores** y **administradores** del gimnasio institucional de las Unidades Tecnológicas de Santander (UTS).

> **Estado:** **`F08-A` frontend implementado** en `feature/phase-08-web-dashboard` con demostración aislada (`main_demo.dart`). La integración real con Supabase, Microsoft Entra ID, RLS, Realtime, mapa oficial de geocerca y pruebas E2E móvil ↔ panel corresponde a **`F08-B` (pendiente)**.

---

## Requisitos

- Flutter `3.50.3` / Dart `3.14.3`
- Navegador Chrome o Edge para ejecución local

## Comandos principales

```powershell
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test -r expanded --concurrency=1

# Compilaciones web
flutter build web -t lib/main_dev.dart
flutter build web -t lib/main_demo.dart --dart-define=PZ_DEMO_MODE=true --dart-define=PZ_DEMO_ROLE=admin
flutter build web -t lib/main_prod.dart

# Ejecución local en Chrome
flutter run -d chrome -t lib/main_demo.dart --dart-define=PZ_DEMO_ROLE=admin
flutter run -d chrome -t lib/main_demo.dart --dart-define=PZ_DEMO_ROLE=trainer
flutter run -d chrome -t lib/main_prod.dart
```

## Rutas principales

`/login`, `/forbidden`, `/home`, `/attendance`, `/schedules`, `/bookings`, `/users` *(solo admin)*, `/students`, `/exercises`, `/routines`, `/progress` *(solo entrenador asignado)*, `/notices`, `/reports`, `/settings`.

## Documentación

- [ADR-ARQ02-FLUTTER-WEB.md](docs/adr/ADR-ARQ02-FLUTTER-WEB.md)
- [DASHBOARD_CONTRACTS.md](docs/DASHBOARD_CONTRACTS.md)
- [AGENTS.md](AGENTS.md)
