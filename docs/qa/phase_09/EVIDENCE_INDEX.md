# Índice de Evidencia Visual — Fase 09-A (`UTS POWER ZONE`)

- **Rama:** `feature/phase-09-frontend-qa`
- **Entorno verificado (Web):** Navegador Chromium vía Playwright MCP (`1280×720` y `768×900`) sobre builds reales de `dashboard-web/build/web` (`DEV Demo Admin` y `PROD`).
- **Evidencias históricas preservadas:** **89 archivos PNG** en carpetas previas (`docs/evidence/` raíz: 5, `phase_01/`: 9, `phase_02/`: 15, `phase_02/consolidated/`: 5, `phase_03/`: 13, `phase_04/`: 10, `phase_05/`: 5, `phase_06/`: 2, `visual_refinement/`: 11, `visual_refinement/dashboard_contrast/`: 8, `visual_refinement/final_login/`: 6).
- **Nuevas evidencias en `docs/evidence/phase_09/web/`:** **20 archivos** (**19 PNGs + 1 CSV** verificado byte a byte).

---

## 1. Evidencia Web (`docs/evidence/phase_09/web/`)

| ID | Archivo / Estado | Descripción y verificación |
|---|---|---|
| `W01` | [W01_login_demo_1280x720.png](../../evidence/phase_09/web/W01_login_demo_1280x720.png) | **Capturada e inspeccionada.** Login inmersivo `DEV Demo` (`Liquid Glass`, botón `Continuar con Microsoft`, aviso discreto de demostración). |
| `W01` | [W01_login_prod_1280x720.png](../../evidence/phase_09/web/W01_login_prod_1280x720.png) | **Capturada e inspeccionada (tras fix `DEF-09-07`).** Login `PROD` *fail-closed* con aviso honesto y botón deshabilitado de contraste legible. |
| `W01` | Pendiente (`PZ_DEMO_ROLE=student`) | Estado de acceso denegado para rol estudiante cubierto en pruebas widget (`dashboard_web_test.dart`). |
| `W02` | [W02_home_admin_light_1280x720.png](../../evidence/phase_09/web/W02_home_admin_light_1280x720.png) | **Capturada e inspeccionada.** Panel `Inicio` admin en modo claro con grilla KPI **4 columnas** y los 12 destinos del sidebar visibles. |
| `W02` | [W02_home_admin_dark_1280x720.png](../../evidence/phase_09/web/W02_home_admin_dark_1280x720.png) | **Capturada e inspeccionada.** Panel `Inicio` admin en modo oscuro con grilla KPI **4 columnas** y alto contraste. |
| `W02` | Pendiente (`PZ_DEMO_ROLE=trainer`) | `Inicio` y `Progreso` entrenador cubiertos en test compacto `768×900` (`dashboard_web_test.dart`). |
| `W03` | [W03_attendance_light_1280x720.png](../../evidence/phase_09/web/W03_attendance_light_1280x720.png) | **Capturada e inspeccionada.** `Aforo y asistencias` con tabla, búsqueda, filtro de sesiones abiertas y etiquetas de estado. |
| `W04` | [W04_schedules_light_1280x720.png](../../evidence/phase_09/web/W04_schedules_light_1280x720.png) | **Capturada e inspeccionada.** `Horarios y franjas` con estados localizados (`Activa`/`Llena`). |
| `W04` | [W04_bookings_light_1280x720.png](../../evidence/phase_09/web/W04_bookings_light_1280x720.png) | **Capturada e inspeccionada.** `Reservas` con acciones de marcar asistencia y cancelar. |
| `W05` | [W05_users_light_1280x720.png](../../evidence/phase_09/web/W05_users_light_1280x720.png) | **Capturada e inspeccionada.** `Usuarios y roles` con columnas claras, estados y acción suspender. |
| `W05` | [W05_students_light_1280x720.png](../../evidence/phase_09/web/W05_students_light_1280x720.png) | **Capturada e inspeccionada.** `Estudiantes` con programa, objetivo y selector de entrenador asignado. |
| `W06` | [W06_exercises_light_1280x720.png](../../evidence/phase_09/web/W06_exercises_light_1280x720.png) | **Capturada e inspeccionada.** `Catálogo de ejercicios` en modo claro. |
| `W06` | [W06_routines_light_1280x720.png](../../evidence/phase_09/web/W06_routines_light_1280x720.png) | **Capturada e inspeccionada.** `Rutinas` en modo claro. *(Nota menor observada: pluralización `"1 ejercicios"` registrada como mejora cosmética P3 en `DEFECTOS.md`).* |
| `W07` | [W07_progress_admin_restricted_1280x720.png](../../evidence/phase_09/web/W07_progress_admin_restricted_1280x720.png) | **Capturada e inspeccionada.** Guarda de privacidad en `Progreso físico` restringiendo datos privados al rol `Administrador`. |
| `W08` | [W08_notices_light_1280x720.png](../../evidence/phase_09/web/W08_notices_light_1280x720.png) | **Capturada e inspeccionada.** `Comunicados` con formulario seguro y lista de comunicados de muestra. |
| `W09` | [W09_reports_table_light_1280x720.png](../../evidence/phase_09/web/W09_reports_table_light_1280x720.png) | **Capturada e inspeccionada.** `Reportes` en modo claro con KPIs en **4 columnas**, tabla `DataTable`, estados localizados y nota explícita de alcance. |
| `W09` | [W09_reports_table_dark_1280x720.png](../../evidence/phase_09/web/W09_reports_table_dark_1280x720.png) | **Capturada e inspeccionada.** `Reportes` en modo oscuro. |
| `W10` | [W10_reports_csv_downloaded_1280x720.png](../../evidence/phase_09/web/W10_reports_csv_downloaded_1280x720.png) | **Capturada e inspeccionada (tras fix `DEF-09-05`).** Banner de éxito `Archivo descargado: uts_powerzone_reporte_20261221.csv`. |
| `W10` | [uts_powerzone_reporte_20261221.csv](../../evidence/phase_09/web/uts_powerzone_reporte_20261221.csv) | **Descargado y verificado byte a byte.** `354 bytes`, primeros 3 bytes `239-187-191` (`EF-BB-BF` UTF-8 BOM), 5 filas CSV válidas y sanitizadas. |
| `W11` | [W11_settings_light_1280x720.png](../../evidence/phase_09/web/W11_settings_light_1280x720.png) | **Capturada e inspeccionada.** `Configuración` con parámetros del gimnasio y aviso honesto de mapa de geocerca pendiente. |
| `W12` | [W12_reports_compact_768x900.png](../../evidence/phase_09/web/W12_reports_compact_768x900.png) | **Capturada e inspeccionada.** Layout compacto `768×900` con KPIs **2×2**, botón de menú y scroll horizontal limpio. |
| `W12` | [W12_drawer_open_768x900.png](../../evidence/phase_09/web/W12_drawer_open_768x900.png) | **Capturada e inspeccionada.** `Drawer` abierto con acceso a todos los destinos. |

---

## 2. Evidencia Móvil (histórica preservada + pendientes)

| Rango | Ubicación / Estado | Nota |
|---|---|---|
| `M01`–`M02` | `docs/evidence/visual_refinement/final_login/` (6 PNGs) | Login inmersivo aprobado visualmente en claro, oscuro, ayuda, privacidad, `PROD` y compacto. |
| `M03` | `docs/evidence/visual_refinement/dashboard_contrast/` (8 PNGs) + `phase_03/` (13 PNGs) | Dashboard `S01` y navegación inferior permanente de 5 destinos. |
| `M04`–`M05` | `docs/evidence/phase_04/` (10 PNGs) | Acceso QR y geolocalización (escáner físico pendiente de hardware). |
| `M06` | `docs/evidence/phase_05/` (5 PNGs) | Horarios y reservas (`Disponibilidad`, `Mis reservas`). |
| `M07` | `docs/evidence/phase_06/` (2 PNGs) | `Mi rutina` (`assigned`). |
| `M08`–`M13` | **Pendiente en dispositivo físico / emulador estable** | `Mi progreso` (`0/1/N`), `Avisos`, `Preferencias de notificaciones`, `Perfil` (`phase_07/`), y pruebas en hardware Android físico (ver `DEF-09-03` y `DEF-09-04`). Cubiertas al 100 % en la suite automatizada (`86/86`). |
