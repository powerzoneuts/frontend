# Hoja de Ruta Aprobada — UTS POWER ZONE (Frontend)

Las fases técnicas complementan los sprints originales del tablero Trello y delimitan estrictamente el alcance autorizado en cada etapa. Toda implementación sigue el estándar vigente **Premium Fitness Liquid Glass v1.0** ([DESIGN_SYSTEM.md](DESIGN_SYSTEM.md)).

| Fase | Módulo | Estado |
|---|---|---|
| **00** | **Fundamentos Flutter** | **Completada y aprobada** |
| **01** | **Design System & Liquid Glass** | **Completada y aprobada** · Consolidada como **Premium Fitness Liquid Glass v1.0** ([DESIGN_SYSTEM.md](DESIGN_SYSTEM.md)) |
| **02** | **Autenticación y onboarding** | **Bloque 02-A implementado** (`LoginScreen` aprobado visualmente) · **Bloque 02-B bloqueado** (pendiente credenciales Supabase/Microsoft y auditoría backend) |
| **03** | **Inicio y navegación principal** | **Implementada en frontend** · **Dashboard `S01` aprobado provisionalmente** como base evolutiva + Shell 5 destinos Liquid Glass |
| **04** | **Acceso QR y geolocalización** | **F04-A implementado en frontend** dentro de `/access` y `/access/scanner` (`F04-B` backend pendiente de `02-B`, reservas y contratos reales; ver [ACCESS_CONTRACTS.md](ACCESS_CONTRACTS.md)) |
| **05** | **Horarios y reservas** | **F05-A implementado en frontend** dentro de `/schedules` (Disponibilidad, confirmación, Mis reservas, cancelación/modificación segura y sincronización con Inicio/Acceso; `F05-B` backend pendiente de `02-B` y RPCs reales; ver [RESERVATION_CONTRACTS.md](RESERVATION_CONTRACTS.md)) |
| **06** | **Rutinas y progreso físico** | **F06-A implementado en frontend** (puerta técnica validada: `dart format` 0 cambios, `flutter analyze` 0 issues, suite completa **79/79**) dentro de `/routines` y `/progress` (`F06-B` backend pendiente de `02-B`, `RF-32`/`RF-33` y RLS; ver [TRAINING_PROGRESS_CONTRACTS.md](TRAINING_PROGRESS_CONTRACTS.md)) |
| **07** | **Notificaciones y perfil** | **F07-A implementado en frontend** dentro de `/notices`, `/profile` y `/profile/notifications` (`F07-B` backend/push pendiente de `02-B`, `RF-29` y proveedor push; ver [NOTIFICATION_PROFILE_CONTRACTS.md](NOTIFICATION_PROFILE_CONTRACTS.md)) |
| **08** | **Dashboard web** | **F08-A implementado y consolidado en monorepo** (`dashboard-web/`, historial preservado vía `git subtree` sin `--squash`; `F08-B` backend/Realtime/mapa pendiente de `02-B`; ver [DASHBOARD_CONTRACTS.md](../dashboard-web/docs/DASHBOARD_CONTRACTS.md)) |
| **09** | **QA y optimización final** | **F09-A frontend y cierre visual completados** (0 defectos abiertos; `DEF-09-01` a `DEF-09-08` corregidos y verificados; **22 PNGs + 1 CSV** web + **9 PNGs** móvil `M08`–`M13` en `docs/evidence/phase_09/`; `86/86` móvil + `8/8` web; ver [INFORME_F09_A.md](qa/phase_09/INFORME_F09_A.md) y [EVIDENCE_INDEX.md](qa/phase_09/EVIDENCE_INDEX.md)). Listo para integración backend (`02-B`, `F04-B`–`F08-B`), escaneo QR físico, SUS y firma APK. |

> **Regla de control:** No está permitido iniciar la Fase 08 ni implementar funcionalidades de fases posteriores sin aprobación explícita.

## Directiva Permanente de Desarrollo Incremental

1. UTS POWER ZONE evoluciona como una **única aplicación institucional orientada al usuario final**.
2. Al iniciar sin sesión válida, la app abre directamente en el Login institucional (`LoginScreen`) sin bienvenida intermedia ni cinta `DEBUG`.
3. El Shell inferior de 5 destinos (`Inicio`, `Acceso`, `Horarios`, `Avisos`, `Perfil`) es permanente; cada fase sustituye placeholders dentro de estas mismas rutas.
4. Las simulaciones (`main_demo.dart`) y el catálogo interno (`main_design_system.dart`) permanecen estrictamente aislados en `DEV` y bloqueados en `PROD`.
5. Cada entrega debe validar compilaciones, pruebas y recorrido visual en dispositivo/emulador.
