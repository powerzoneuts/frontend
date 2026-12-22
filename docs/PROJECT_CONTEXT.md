# Contexto del Proyecto — UTS POWER ZONE

## 1. Descripción del producto

**UTS POWER ZONE** es una aplicación institucional orientada a modernizar la gestión y experiencia de uso del gimnasio de las **Unidades Tecnológicas de Santander (UTS)**, basada en la propuesta académica código **65-2026-255**.

## 2. Objetivos

- Ofrecer a la comunidad universitaria un punto de acceso digital claro, accesible y moderno para su interacción con el gimnasio UTS.
- Construir un sistema de diseño centralizado en Flutter (Android API 26+) fiel a Hatchable (*Fresh Apple Liquid Glass*), que acelere el desarrollo de todas las pantallas futuras con coherencia visual y accesibilidad.
- Integrar de manera progresiva y segura autenticación institucional, control de ingreso por QR dinámico y geolocalización, reservas, rutinas, comunicados y analítica administrativa.

## 3. Roles previstos del sistema

1. **Estudiante:** consulta disponibilidad, horarios y reservas, genera acceso QR dinámico con validación de ubicación, consulta rutinas y seguimiento físico no clínico, recibe comunicados y gestiona perfil/privacidad.
2. **Entrenador:** accede a su panel autorizado para publicar comunicados y consultar novedades/asistencia según las reglas operativas que se aprueben.
3. **Administrador:** gestiona métricas, aforo y administración general (previsto en la Fase 08 mediante dashboard web).

## 4. Decisión obligatoria de autenticación institucional futura

- El inicio de sesión y registro institucional se realizan **exclusivamente mediante Microsoft Entra ID + Supabase Auth** (adaptador PKCE preparado en Fase 02; Bloque 02-B pendiente de credenciales reales).
- Dominios institucionales previstos: `@correo.uts.edu.co` (estudiantes) y `@uts.edu.co` (personal). El dominio por sí solo no es autorización suficiente; deberá validarse el tenant institucional y las reglas autorizadas del backend.
- El primer acceso mediante Microsoft podrá activar el onboarding correspondiente al rol; los accesos posteriores restaurarán la sesión válida.
- Los roles deberán obtenerse de `public.user_roles` (relacionados con `public.profiles` y `public.roles`), nunca desde `user_metadata` ni selección manual en Flutter.
- No se implementará registro independiente por contraseña, recuperación propia de contraseñas ni captura de contraseñas institucionales en Flutter.
- Las credenciales y configuración institucional de Microsoft Entra ID están pendientes de verificación con Sistemas UTS.

## 5. Estado actual (Consolidación v1.0, F04-A y F05-A en frontend)

Sobre las Fases 00, 01 (`5ce3811`), 02 Bloque 02-A y 03, la interfaz sigue el estándar aprobado **Premium Fitness Liquid Glass v1.0** ([DESIGN_SYSTEM.md](DESIGN_SYSTEM.md)):

- **Login (`LoginScreen` `/auth/login`):** **aprobado visualmente**; entrada directa sin bienvenida intermedia, sin cinta `DEBUG` y sin selectores de apariencia en autenticación.
- **Dashboard `S01` (`/home`):** **aprobado provisionalmente** como base evolutiva y de navegación.
- **Bloque 02-A y Fase 03:** **implementadas** en frontend (onboarding de 5 preguntas en primer ingreso, acceso directo a `/home` en ingresos posteriores, shell Liquid Glass de 5 destinos: `Inicio`, `Acceso`, `Horarios`, `Avisos`, `Perfil`).
- **Bloque 02-B:** **bloqueado** hasta provisión de credenciales reales Supabase/Microsoft Entra ID y verificación BD/RLS.
- **Fase 04 (`F04-A` frontend — Acceso QR y geolocalización):** **implementada en frontend** dentro de `/access` y `/access/scanner` (ver [ACCESS_CONTRACTS.md](ACCESS_CONTRACTS.md)); **`F04-B` bloqueado** hasta completar Bloque 02-B, RPC/Edge Functions, configuración de geocerca/aforo y reservas reales.
- **Fase 05 (`F05-A` frontend — Horarios y reservas):** **implementada en frontend** dentro de `/schedules` con segmentos `Disponibilidad` y `Mis reservas`, sincronización compartida con `Inicio` y `Acceso`, y reloj/formato `es_CO` unificado (`SpanishDateFormatter`) (ver [RESERVATION_CONTRACTS.md](RESERVATION_CONTRACTS.md)); **`F05-B` bloqueado** hasta completar Bloque 02-B, tablas/políticas RLS y RPCs transaccionales.
- **Fase 06 (`F06-A` frontend — Rutinas y progreso físico):** **implementada en frontend** (puerta técnica superada con `79/79` pruebas) dentro de `/routines` y `/progress` (ver [TRAINING_PROGRESS_CONTRACTS.md](TRAINING_PROGRESS_CONTRACTS.md)); **`F06-B` bloqueado** por `02-B`, `RF-32`/`RF-33` y RLS reales.
- **Fase 07 (`F07-A` frontend — Notificaciones, avisos y perfil):** **implementada en frontend** dentro de `/notices`, `/profile` y `/profile/notifications` (bandeja unificada con contador compartido en `Inicio`, detalle con rutas en lista blanca, preferencias por categoría separadas del permiso del dispositivo y edición de teléfono validada; ver [NOTIFICATION_PROFILE_CONTRACTS.md](NOTIFICATION_PROFILE_CONTRACTS.md)); **`F07-B` bloqueado** por `02-B`, `RF-29` y proveedor push real.
- **Fase 08 (`F08-A` frontend — Dashboard web consolidado en monorepo):** **implementada en `dashboard-web/`** preservando el historial Git completo (`0039c30` móvil + `3e88e24` web vía `git subtree` sin `--squash`, sin `.git` anidado). **`F08-B` bloqueado** por `02-B`, Realtime, RPCs y mapa oficial de geocerca. **Fase 09 no iniciada.**

## 6. Stack tecnológico

| Capa | Tecnología |
|---|---|
| Framework móvil | Flutter `3.50.3` (canal `stable`) |
| Lenguaje | Dart `3.14.3` (Null Safety) |
| Estado / DI | `flutter_riverpod` (`^3.5.0`) |
| Navegación | `go_router` (`^18.2.0`) |
| Localización | `flutter_localizations` + `intl` (`^0.20.3`) |
| Componentes UI base | `material_ui` (`^1.13.0`) |
| `Persistencia visual local` | `shared_preferences` (`^2.5.6`) |
| `Backend / Auth SDK` | `supabase_flutter` (`^2.18.5`) |
| `Almacenamiento seguro` | `flutter_secure_storage` (`^11.2.0`) |
| `Calidad estática` | `flutter_lints` (`^6.0.0`) |
| Plataforma inicial | Android (API 26+ / Android 8.0+) |

## 7. Referencias oficiales

- **Prototipo UX/UI (Hatchable):** `https://uts-power-zone-uxui.hatchable.site/` (`proj_i9Rh6GBBA83J`, v15).
- **Tablero Trello:** `https://trello.com/b/yHPZxD88/powerzoneuts` (`ARQ-07`, `DEV-01` y `UX-05` cerradas; `RF-01`, `RF-02`, `RF-04`, `RF-05` activas y `RF-03` en conciliación).
- **Repositorio GitHub:** `https://github.com/powerzoneuts/frontend`.
