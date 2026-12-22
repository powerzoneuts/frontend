# AGENTS.md — Memoria Técnica Permanente · UTS POWER ZONE (Frontend)

Este archivo constituye la memoria técnica permanente y las reglas operativas obligatorias para cualquier agente de desarrollo o colaborador que trabaje sobre el repositorio `powerzoneuts/frontend`.

---

## 1. Contexto y propósito del proyecto

- **Producto:** UTS POWER ZONE — aplicación móvil y futura plataforma administrativa para modernizar la gestión del gimnasio institucional de las **Unidades Tecnológicas de Santander (UTS)**.
- **Código de propuesta:** `65-2026-255`.
- **Roles previstos:** Estudiante, Entrenador y Administrador.
- **Estado actual:** **Monorepo frontend consolidado (`https://github.com/powerzoneuts/frontend.git`): App móvil (`F00`–`F07-A`) en raíz + Dashboard web (`F08-A`) en `dashboard-web/`.** Sobre Fases 00, 01 (`5ce3811`), 02 Bloque 02-A y 03: **Login (`LoginScreen`) aprobado visualmente**; **Dashboard móvil `S01` aprobado provisionalmente** como base evolutiva; **Bloque 02-A, Fase 03 y `F04-A`–`F08-A` implementadas** en frontend (con `pubspec.yaml`, dependencias, pruebas y builds independientes entre móvil y web); **Bloque 02-B y `F04-B`–`F08-B` bloqueados** por credenciales institucionales, verificación BD/RLS, RPCs, Realtime y proveedor push real (ver [ACCESS_CONTRACTS.md](docs/ACCESS_CONTRACTS.md), [RESERVATION_CONTRACTS.md](docs/RESERVATION_CONTRACTS.md), [TRAINING_PROGRESS_CONTRACTS.md](docs/TRAINING_PROGRESS_CONTRACTS.md), [NOTIFICATION_PROFILE_CONTRACTS.md](docs/NOTIFICATION_PROFILE_CONTRACTS.md) y [dashboard-web/docs/DASHBOARD_CONTRACTS.md](dashboard-web/docs/DASHBOARD_CONTRACTS.md)); **Fase 09 no iniciada**.

---

## 2. Fuentes oficiales del proyecto

1. **Identidad visual y UX/UI (solo lectura):**
   - Hatchable: `https://uts-power-zone-uxui.hatchable.site/` (`proj_i9Rh6GBBA83J`, versión de referencia 15).
   - **Prohibido modificar el proyecto Hatchable.**
2. **Gestión oficial (solo consulta):**
   - Tablero Trello: `https://trello.com/b/yHPZxD88/powerzoneuts`.
   - Tarjetas cerradas: `ARQ-07`, `DEV-01`, `UX-05`.
   - Tarjetas activas en Fase 02: `RF-01` (`https://trello.com/c/2OckGoPz`), `RF-02` (`https://trello.com/c/dbUYhirb`), `RF-04` (`https://trello.com/c/Vsy2nO8y`), `RF-05` (`https://trello.com/c/LoGYGAUk`) y `RF-03` pendiente de conciliación (`https://trello.com/c/CGIvCHwN`, recuperación administrada exclusivamente por Microsoft).
   - **Prohibido crear, editar, eliminar, cerrar o mover tarjetas de Trello.** La actualización corresponde exclusivamente al supervisor técnico.
3. **Código fuente oficial:**
   - GitHub: `https://github.com/powerzoneuts/frontend.git`.
   - **Prohibido realizar `push`, `merge` o alterar el repositorio remoto sin autorización explícita.**
4. **Backend futuro:**
   - Supabase + Microsoft Entra ID (definidos para fases posteriores).
   - **Prohibido modificar Supabase, ejecutar SQL, crear migraciones o alterar políticas RLS sin autorización explícita de la fase correspondiente.**

---

## 3. Arquitectura y convenciones obligatorias

- **Patrón:** Clean Architecture + Feature-First + MVVM + Riverpod (`Notifier` / `NotifierProvider`) + GoRouter.
- **Estructura en `lib/`:**
  - `lib/app/`: arranque común (`bootstrap.dart`), widget raíz (`app.dart`) y enrutamiento (`router/`).
  - `lib/core/`: configuración de ambientes (`config/`), constantes (`constants/`), modelos de error (`errors/`), persistencia local no sensible (`storage/`) y tokens/temas/movimiento (`theme/`).
  - `lib/shared/widgets/`: biblioteca centralizada del Design System (`design_system.dart`) organizada por responsabilidad (`buttons/`, `inputs/`, `surfaces/`, `navigation/`, `feedback/`, `overlays/`), conservando compatibilidad con las rutas directas de Fase 00.
  - `lib/features/<feature>/presentation/`: vistas y ViewModels por funcionalidad. Las capas `domain/` y `data/` se añadirán únicamente cuando una funcionalidad real las necesite.
  - `lib/l10n/`: archivos `.arb` y localizaciones generadas (`es_CO` / `es`).
  - `lib/main_dev.dart` y `lib/main_prod.dart`: puntos de entrada de los flavors `dev` y `prod`.
- **Reglas de código:**
  1. Los widgets no contienen lógica de negocio compleja ni dependen de modelos del gimnasio.
  2. La presentación está desacoplada mediante ViewModels / Providers.
  3. Usar tipado fuerte, null safety, `prefer_single_quotes` y reglas de `analysis_options.yaml`.
  4. Prohibido duplicar lógica o introducir valores mágicos de colores, espaciados o radios en los widgets.
  5. Nombres técnicos del código en inglés cuando favorezcan la mantenibilidad; textos visibles de interfaz en español de Colombia (`es_CO`) centralizados en `lib/l10n/` o en español claro dentro de componentes genéricos.

---

## 4. Identidad visual, Liquid Glass y accesibilidad

- **Directiva permanente de diseño (`Premium Fitness Liquid Glass v1.0`):** Toda nueva pantalla, flujo o ajuste debe regirse por el estándar aprobado en [docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md) y su referencia normativa en Hatchable (`https://uts-power-zone-uxui.hatchable.site/design-v1/index.html`). El `LoginScreen` aprobado conserva su composición; el Dashboard `S01` es una base evolutiva aprobada provisionalmente.
- **Estilo:** *Fresh Apple Liquid Glass* adaptado a Flutter Android, fiel al prototipo Hatchable (sin reproducir tecnología propietaria de Apple ni simular controles del sistema operativo iOS).
- **Paleta oficial del prototipo (no certificada como manual institucional):**
  - `Forest` `#173F35`, `ForestSecondary` `#24584A`, `Wine` `#6B2438`, `Cream` `#F1E7D2`, `Night` `#0D2230`, `DigitalBlue` `#4EA6D8`, `SmokeWhite` `#F7F8F4`, `Success` `#23845D`, `Error` `#B54736`, `Ink` `#152720`, `Muted` `#66756E`, `Border` `#DCE4DC`.
- **Tipografía:** `Manrope` (títulos e identidad) y `DM Sans` (cuerpo, formularios y metadatos), empaquetadas localmente en `assets/fonts/` con sus licencias SIL OFL.
- **Liquid Glass:** Tres intensidades (`light`, `regular`, `elevated`) con `ClipRRect` + `BackdropFilter` + `ImageFilter.blur` moderado, soporte para alto contraste y transparencia reducida. **Nunca colocar vidrio o desenfoque sobre códigos QR reales ni información crítica; evitar desenfoques globales permanentes o anidados innecesarios.**
- **Persistencia local:**
  - Apariencia (`ThemeMode` y transparencia reducida): `shared_preferences` (`AppearancePreferencesRepository`), sin datos personales ni credenciales.
  - Sesión Supabase y verificadores PKCE: `flutter_secure_storage` (`SecureSupabaseLocalStorage` y `SecureGotrueAsyncStorage` bajo `AndroidOptions(resetOnError: true)`), separados por ambiente (`dev`/`prod`). Prohibido guardar tokens en `SharedPreferences`.
  - Datos corporales de encuesta inicial: solo en memoria durante el flujo activo; se limpian al cerrar sesión.
- **Accesibilidad (objetivo de referencia WCAG AA):**
  - Área táctil mínima `48 × 48 dp`; altura estándar de botón primario `52 dp`.
  - Respetar `textScaler` del sistema Android y textos largos en español.
  - Respetar `MediaQuery.disableAnimationsOf(context)` (movimiento reducido) mediante `AppMotion`.
  - Nunca depender únicamente del color para comunicar estados (combinar texto, icono y contraste).

---

## 5. Seguridad y autenticación institucional futura (decisión obligatoria)

- **Proveedor exclusivo:** El registro e inicio de sesión de UTS POWER ZONE se realizarán **exclusivamente mediante Microsoft Entra ID y Supabase Auth**.
- **Dominios institucionales previstos:**
  - Estudiantes: `@correo.uts.edu.co`.
  - Personal: `@uts.edu.co`.
- El dominio por sí solo **no** constituye autorización suficiente: la autenticación futura deberá verificar el **tenant institucional** y las reglas autorizadas del backend.
- **Prohibiciones explícitas:**
  - No implementar registro independiente por contraseña, recuperación propia de contraseñas ni formularios que soliciten la contraseña institucional.
  - No asignar roles desde Flutter ni utilizar `user_metadata` como fuente de autorización.
  - Los roles reales deberán obtenerse desde `public.user_roles`, relacionados con `public.profiles` y `public.roles`.
  - Las credenciales y configuración institucional de Microsoft Entra ID están pendientes de verificación con Sistemas UTS.
- **Flujo obligatorio de inicio y apariencia (Directiva Permanente):**
  - Sin sesión válida, la aplicación abre **directamente en `LoginScreen` (`/auth/login`)** sin bienvenida intermedia, sin cinta `DEBUG` y sin controles de apariencia en autenticación.
  - En primer ingreso: `Login → Consentimiento → Perfil inicial → Encuesta (5 preguntas) → Onboarding completado → Dashboard (/home)`.
  - En ingresos posteriores o sesión restaurada: verificación y acceso directo al **Dashboard `/home`**.
  - El Dashboard `S01` incluye un icono compacto de sol/luna para alternar claro/oscuro; `Perfil` (`/profile`) aloja las opciones completas de apariencia (`ThemeMode` y transparencia reducida).
  - La navegación inferior permanente comparte los 5 destinos oficiales (`Inicio`, `Acceso`, `Horarios`, `Avisos`, `Perfil`); futuras fases evolucionan cada destino sin crear barras ni dashboards paralelos.
- Las pantallas `A02`, `A03` y `A04` han sido consolidadas en `LoginScreen` (con identidad A01/A02 y privacidad), `FirstAccessInfoScreen` y `AccessHelpScreen`.
- En el flavor `PROD`: `/design-preview` (`enableDesignPreview: false`), `demoMode` y las simulaciones DEV (`enableDevAuthSimulation: false`) permanecen completamente deshabilitados e inalcanzables, incluso ante parámetros `dart-define` o navegación directa.
- **Separación producto vs. herramientas internas:** El recorrido normal (`main_dev.dart`, `main_prod.dart`) jamás muestra códigos HEX, nombres de fases, catálogos de componentes, botones de prueba, paneles técnicos ni selectores artificiales de roles. Para demostración o inspección de componentes en `DEV` existen puntos de entrada/parámetros separados (`main_demo.dart` / `PZ_DEMO_MODE=true` y `main_design_system.dart` / `PZ_DESIGN_CATALOG=true`).
- Auditoría backend Bloque 02-B: la existencia y políticas RLS reales de `public.profiles`, `public.roles`, `public.user_roles`, `public.training_goals`, `public.student_surveys`, `public.physical_records` y RPCs permanecen documentadas pero no verificadas desde este frontend. Ver [AUTH_ARCHITECTURE.md](docs/AUTH_ARCHITECTURE.md), [MICROSOFT_ENTRA_SETUP.md](docs/MICROSOFT_ENTRA_SETUP.md), [SUPABASE_INTEGRATION.md](docs/SUPABASE_INTEGRATION.md) y [SECURITY_AUTH.md](docs/SECURITY_AUTH.md).

---

## 6. Hoja de ruta y control de alcance

Fases oficiales: `00 Fundamentos Flutter`, `01 Design System & Liquid Glass`, `02 Autenticación y onboarding`, `03 Inicio y navegación principal`, `04 Acceso QR y geolocalización`, `05 Horarios y reservas`, `06 Rutinas y progreso físico`, `07 Notificaciones y perfil`, `08 Dashboard web`, `09 QA y optimización final`.

- **Regla estricta:** Implementar exclusivamente la fase autorizada. **Prohibido adelantar funcionalidades de fases posteriores.**
- **Regla permanente incremental para futuras fases:** UTS POWER ZONE se construye como una única aplicación orientada al usuario final. Cada fase debe inspeccionar las interfaces ya existentes, evolucionarlas o sustituir placeholders, reutilizar el Design System aprobado, evitar duplicaciones, retirar accesos técnicos innecesarios, mantener mocks/repositorios simulados aislados fuera del producto y de `PROD`, integrar contratos reales cuando estén autorizados y verificar todo el recorrido completo de extremo a extremo.
- El identificador Android actual (`co.edu.uts.powerzone.app` / `.dev`) continúa siendo **provisional** hasta confirmación institucional.

---

## 7. Política de Git y pruebas

- Preservar historial, `.git`, configuración remota `origin` y archivos ajenos.
- Prohibido usar `git reset --hard`, `git clean -fd`, `git push` o `git merge` sin autorización explícita.
- No incluir APK, builds ni credenciales en el repositorio.
- Toda modificación debe validarse antes de reportar entrega con `dart format lib test`, `flutter analyze`, `flutter test -r expanded` y compilación de flavors afectados (`dev` y `prod`).
- Nunca reportar como aprobada una prueba o compilación que no haya sido ejecutada tras el último cambio.
