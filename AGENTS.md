# AGENTS.md — Memoria Técnica Permanente · UTS POWER ZONE (Frontend)

Este archivo constituye la memoria técnica permanente y las reglas operativas obligatorias para cualquier agente de desarrollo o colaborador que trabaje sobre el repositorio `powerzoneuts/frontend`.

---

## 1. Contexto y propósito del proyecto

- **Producto:** UTS POWER ZONE — aplicación móvil y futura plataforma administrativa para modernizar la gestión del gimnasio institucional de las **Unidades Tecnológicas de Santander (UTS)**.
- **Código de propuesta:** `65-2026-255`.
- **Roles previstos:** Estudiante, Entrenador y Administrador.
- **Estado actual:** **Fase 01 — Design System & Liquid Glass** (biblioteca completa de componentes `Pz*`, variantes Liquid Glass, animaciones accesibles, persistencia local de apariencia, catálogo interactivo *PowerZone Design System* restringido en `PROD` y correcciones menores heredadas de Fase 00).

---

## 2. Fuentes oficiales del proyecto

1. **Identidad visual y UX/UI (solo lectura):**
   - Hatchable: `https://uts-power-zone-uxui.hatchable.site/` (`proj_i9Rh6GBBA83J`, versión de referencia 15).
   - **Prohibido modificar el proyecto Hatchable.**
2. **Gestión oficial (solo consulta):**
   - Tablero Trello: `https://trello.com/b/yHPZxD88/powerzoneuts`.
   - Tarjetas cerradas: `ARQ-07`, `DEV-01`.
   - Tarjeta activa en Fase 01: `UX-05` (`https://trello.com/c/D2UUg3vm`).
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

- **Estilo:** *Fresh Apple Liquid Glass* adaptado a Flutter Android, fiel al prototipo Hatchable (sin reproducir tecnología propietaria de Apple ni simular controles del sistema operativo iOS).
- **Paleta oficial del prototipo (no certificada como manual institucional):**
  - `Forest` `#173F35`, `ForestSecondary` `#24584A`, `Wine` `#6B2438`, `Cream` `#F1E7D2`, `Night` `#0D2230`, `DigitalBlue` `#4EA6D8`, `SmokeWhite` `#F7F8F4`, `Success` `#23845D`, `Error` `#B54736`, `Ink` `#152720`, `Muted` `#66756E`, `Border` `#DCE4DC`.
- **Tipografía:** `Manrope` (títulos e identidad) y `DM Sans` (cuerpo, formularios y metadatos), empaquetadas localmente en `assets/fonts/` con sus licencias SIL OFL.
- **Liquid Glass:** Tres intensidades (`light`, `regular`, `elevated`) con `ClipRRect` + `BackdropFilter` + `ImageFilter.blur` moderado, soporte para alto contraste y transparencia reducida. **Nunca colocar vidrio o desenfoque sobre códigos QR reales ni información crítica; evitar desenfoques globales permanentes o anidados innecesarios.**
- **Persistencia local de apariencia:** Solo `ThemeMode` y preferencia de transparencia reducida mediante `shared_preferences` (`AppearancePreferencesRepository`). Nunca almacenar datos personales ni credenciales.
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
- Las pantallas `A02`, `A03` y `A04` de Hatchable deberán adaptarse en la Fase 02 conservando la identidad visual pero sustituyendo los flujos de autenticación incompatibles.
- El catálogo interno `/design-preview` debe permanecer deshabilitado en `PROD` (`enableDesignPreview: false`).

---

## 6. Hoja de ruta y control de alcance

Fases oficiales: `00 Fundamentos Flutter`, `01 Design System & Liquid Glass`, `02 Autenticación y onboarding`, `03 Inicio y navegación principal`, `04 Acceso QR y geolocalización`, `05 Horarios y reservas`, `06 Rutinas y progreso físico`, `07 Notificaciones y perfil`, `08 Dashboard web`, `09 QA y optimización final`.

- **Regla estricta:** Implementar exclusivamente la fase autorizada. **Prohibido adelantar funcionalidades de fases posteriores.**
- El identificador Android actual (`co.edu.uts.powerzone.app` / `.dev`) continúa siendo **provisional** hasta confirmación institucional.

---

## 7. Política de Git y pruebas

- Preservar historial, `.git`, configuración remota `origin` y archivos ajenos.
- Prohibido usar `git reset --hard`, `git clean -fd`, `git push` o `git merge` sin autorización explícita.
- No incluir APK, builds ni credenciales en el repositorio.
- Toda modificación debe validarse antes de reportar entrega con `dart format lib test`, `flutter analyze`, `flutter test -r expanded` y compilación de flavors afectados (`dev` y `prod`).
- Nunca reportar como aprobada una prueba o compilación que no haya sido ejecutada tras el último cambio.
