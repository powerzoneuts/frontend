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

- El inicio de sesión y registro institucional se realizarán **exclusivamente mediante Microsoft Entra ID + Supabase Auth** (sin implementar aún en Fase 01).
- Dominios institucionales previstos: `@correo.uts.edu.co` (estudiantes) y `@uts.edu.co` (personal). El dominio por sí solo no es autorización suficiente; deberá validarse el tenant institucional y las reglas autorizadas del backend.
- El primer acceso mediante Microsoft podrá activar el onboarding correspondiente al rol; los accesos posteriores restaurarán la sesión válida.
- Los roles deberán obtenerse de `public.user_roles` (relacionados con `public.profiles` y `public.roles`), nunca desde `user_metadata` ni selección manual en Flutter.
- No se implementará registro independiente por contraseña, recuperación propia de contraseñas ni captura de contraseñas institucionales en Flutter.
- Las credenciales y configuración institucional de Microsoft Entra ID están pendientes de verificación con Sistemas UTS.

## 5. Estado actual (Fase 01)

La **Fase 01 — Design System & Liquid Glass** construye sobre la Fase 00 aprobada:

- Biblioteca centralizada de componentes `Pz*` (botones, formularios, tarjetas, superficies, navegación flotante Liquid Glass, barra superior, diálogos, hojas inferiores, menús contextuales, avisos superpuestos, feedback y estados alternativos).
- Material *Fresh Apple Liquid Glass* con variantes `light`, `regular` y `elevated`, alto contraste y transparencia reducida.
- Persistencia local ligera de apariencia (`ThemeMode` y transparencia reducida) con `shared_preferences`.
- Catálogo interactivo **PowerZone Design System** en `/design-preview` (restringido en `PROD` cuando `enableDesignPreview` es `false`).
- Corrección de truncamiento en galería cromática y verificación de flavor `PROD`.
- Identificador Android (`co.edu.uts.powerzone.app` / `.dev`) aún **provisional**.

## 6. Stack tecnológico

| Capa | Tecnología |
|---|---|
| Framework móvil | Flutter `3.50.3` (canal `stable`) |
| Lenguaje | Dart `3.14.3` (Null Safety) |
| Estado / DI | `flutter_riverpod` (`^3.5.0`) |
| Navegación | `go_router` (`^18.2.0`) |
| Localización | `flutter_localizations` + `intl` (`^0.20.3`) |
| Componentes UI base | `material_ui` (`^1.13.0`) |
| Persistencia visual local | `shared_preferences` (`^2.5.6`) |
| Calidad estática | `flutter_lints` (`^6.0.0`) |
| Plataforma inicial | Android (API 26+ / Android 8.0+) |

## 7. Referencias oficiales

- **Prototipo UX/UI (Hatchable):** `https://uts-power-zone-uxui.hatchable.site/` (`proj_i9Rh6GBBA83J`, v15).
- **Tablero Trello:** `https://trello.com/b/yHPZxD88/powerzoneuts` (`ARQ-07` y `DEV-01` cerradas; `UX-05` activa).
- **Repositorio GitHub:** `https://github.com/powerzoneuts/frontend`.
