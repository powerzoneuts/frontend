# UTS POWER ZONE — Frontend

Aplicación móvil institucional para la gestión del gimnasio de las **Unidades Tecnológicas de Santander (UTS)** (Propuesta `65-2026-255`).

> **Estado actual:** **Fase 01 — Design System & Liquid Glass**. Incorpora la biblioteca centralizada de componentes `Pz*`, material *Fresh Apple Liquid Glass*, persistencia local de apariencia, navegación flotante de demostración y el catálogo interactivo **PowerZone Design System** (restringido en `PROD`). No incluye autenticación real, Supabase ni funcionalidades operativas del gimnasio.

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
| `flutter_lints` | `^6.0.0` | Reglas de análisis estático |
| `flutter_test` | SDK | Pruebas unitarias y de widgets |

---

## Configuración de ambientes (Flavors Android)

- **`dev`** (`lib/main_dev.dart`):
  - `applicationId` provisional: `co.edu.uts.powerzone.app.dev`
  - Nombre visible: `UTS POWER ZONE (DEV)`
  - Habilita franja `DEV`, banner `DEBUG` y el catálogo `/design-preview` (*PowerZone Design System*).
- **`prod`** (`lib/main_prod.dart`):
  - `applicationId` provisional: `co.edu.uts.powerzone.app`
  - Nombre visible: `UTS POWER ZONE`
  - Deshabilita indicadores de desarrollo y restringe `/design-preview` (`enableDesignPreview: false`).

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

## Autenticación institucional futura y limitaciones

- La futura autenticación será exclusivamente mediante **Microsoft Entra ID + Supabase Auth** (`@correo.uts.edu.co` y `@uts.edu.co`), con roles obtenidos desde `public.user_roles` (`public.profiles` + `public.roles`).
- En Fase 01 no existen flujos reales de autenticación, QR, geolocalización, reservas, rutinas ni notificaciones push.
