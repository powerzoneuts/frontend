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

## 5. Estado actual (Fase 03 — Inicio y Navegación Principal)

Sobre las Fases 00, 01 (`5ce3811`) y 02 Bloque 02-A, la **Fase 03** aplica la **Directiva Permanente de Desarrollo Frontend**:

- Inicio directo en `LoginScreen` (`/auth/login`) al no existir sesión válida (sin bienvenida intermedia, sin cinta `DEBUG` y sin selectores de apariencia en autenticación).
- Restauración de sesión / acceso posterior directo al **Dashboard `S01` (`/home`)** cuando el onboarding ya fue completado; flujo guiado de consentimiento, perfil (teléfono editable únicamente) y encuesta de 5 preguntas en primer ingreso.
- **Dashboard `S01` definitivo** con saludo personalizado, identidad PowerZone, botón sol/luna para alternar claro/oscuro, campana de avisos, acceso principal al gimnasio, próxima reserva, accesos a rutinas/progreso y novedades institucionales.
- **Navegación inferior permanente Liquid Glass** de 5 destinos (`Inicio`, `Acceso`, `Horarios`, `Avisos`, `Perfil`), con opciones completas de apariencia en `Perfil`.
- El Bloque 02-B (credenciales reales Supabase/Microsoft Entra ID y verificación de BD/RLS) permanece pendiente de provisión administrativa.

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
