# Índice de Evidencia Visual — Fase 09-A (`UTS POWER ZONE`)

- **Rama:** `feature/phase-09-frontend-qa`
- **Entorno verificado (Web):** Navegador Chromium vía Playwright MCP (`1280×720` y `768×900`) sobre builds reales de `dashboard-web/build/web` (`DEV Demo Admin`, `DEV Demo Trainer`, `DEV Demo Student` y `PROD`).
- **Entorno verificado (Móvil):** Emulador Android `Pixel_8` (`1080×2400`) sobre build vigente `app-dev-debug.apk` (`DEV Demo` con escenarios completos).
- **Evidencias históricas preservadas:** **89 archivos PNG** en carpetas previas (`docs/evidence/` raíz: 5, `phase_01/`: 9, `phase_02/`: 15, `phase_02/consolidated/`: 5, `phase_03/`: 13, `phase_04/`: 10, `phase_05/`: 5, `phase_06/`: 2, `visual_refinement/`: 11, `visual_refinement/dashboard_contrast/`: 8, `visual_refinement/final_login/`: 6).
- **Nuevas evidencias en `docs/evidence/phase_09/`:** **32 archivos** (**22 PNGs + 1 CSV** web + **9 PNGs** móvil).

---

## 1. Evidencia Web (`docs/evidence/phase_09/web/`)

| ID | Archivo | Descripción y verificación |
|---|---|---|
| `W01` | [W01_login_demo_1280x720.png](../../evidence/phase_09/web/W01_login_demo_1280x720.png) | **Capturada e inspeccionada.** Login inmersivo `DEV Demo` (`Liquid Glass`, botón `Continuar con Microsoft`, aviso discreto de demostración). |
| `W01` | [W01_login_prod_1280x720.png](../../evidence/phase_09/web/W01_login_prod_1280x720.png) | **Capturada e inspeccionada (tras fix `DEF-09-07`).** Login `PROD` *fail-closed* con aviso honesto y botón deshabilitado de contraste legible. |
| `W01` | [W01_forbidden_student_1280x720.png](../../evidence/phase_09/web/W01_forbidden_student_1280x720.png) | **Capturada e inspeccionada.** Rol `Estudiante` rechazado (`Acceso denegado`, redirección a `#/forbidden`, botón `Volver al inicio de sesión`). |
| `W02` | [W02_home_admin_light_1280x720.png](../../evidence/phase_09/web/W02_home_admin_light_1280x720.png) | **Capturada e inspeccionada.** Panel `Inicio` admin en modo claro con grilla KPI **4 columnas** y los 12 destinos del sidebar visibles. |
| `W02` | [W02_home_admin_dark_1280x720.png](../../evidence/phase_09/web/W02_home_admin_dark_1280x720.png) | **Capturada e inspeccionada.** Panel `Inicio` admin en modo oscuro con grilla KPI **4 columnas** y alto contraste. |
| `W02` | [W02_home_trainer_light_1280x720.png](../../evidence/phase_09/web/W02_home_trainer_light_1280x720.png) | **Capturada e inspeccionada.** Panel `Inicio` entrenador (`Laura Ríos · Entrenador`), grilla KPI **4 columnas** y `Usuarios y roles` correctamente oculto. |
| `W03` | [W03_attendance_light_1280x720.png](../../evidence/phase_09/web/W03_attendance_light_1280x720.png) | **Capturada e inspeccionada.** `Aforo y asistencias` con tabla, búsqueda, filtro de sesiones abiertas y etiquetas de estado. |
| `W04` | [W04_schedules_light_1280x720.png](../../evidence/phase_09/web/W04_schedules_light_1280x720.png) | **Capturada e inspeccionada.** `Horarios y franjas` con estados localizados (`Activa`/`Llena`). |
| `W04` | [W04_bookings_light_1280x720.png](../../evidence/phase_09/web/W04_bookings_light_1280x720.png) | **Capturada e inspeccionada.** `Reservas` con acciones de marcar asistencia y cancelar. |
| `W05` | [W05_users_light_1280x720.png](../../evidence/phase_09/web/W05_users_light_1280x720.png) | **Capturada e inspeccionada.** `Usuarios y roles` con columnas claras, estados y acción suspender. |
| `W05` | [W05_students_light_1280x720.png](../../evidence/phase_09/web/W05_students_light_1280x720.png) | **Capturada e inspeccionada.** `Estudiantes` con programa, objetivo y selector de entrenador asignado. |
| `W06` | [W06_exercises_light_1280x720.png](../../evidence/phase_09/web/W06_exercises_light_1280x720.png) | **Capturada e inspeccionada.** `Catálogo de ejercicios` en modo claro. |
| `W06` | [W06_routines_light_1280x720.png](../../evidence/phase_09/web/W06_routines_light_1280x720.png) | **Capturada e inspeccionada (tras fix `DEF-09-08`).** Vista `Rutinas` como `Entrenador`, botones de asignación y pluralización correcta (`"1 ejercicio"` / `"3 ejercicios"`). |
| `W07` | [W07_progress_admin_restricted_1280x720.png](../../evidence/phase_09/web/W07_progress_admin_restricted_1280x720.png) | **Capturada e inspeccionada.** Guarda de privacidad en `Progreso físico` restringiendo datos privados al rol `Administrador`. |
| `W07` | [W07_progress_trainer_light_1280x720.png](../../evidence/phase_09/web/W07_progress_trainer_light_1280x720.png) | **Capturada e inspeccionada.** Tabla de progreso físico visible únicamente para el `Entrenador` asignado (`Camila Torres`, `Mateo Herrera`). |
| `W08` | [W08_notices_light_1280x720.png](../../evidence/phase_09/web/W08_notices_light_1280x720.png) | **Capturada e inspeccionada.** `Comunicados` con formulario seguro y lista de comunicados de muestra. |
| `W09` | [W09_reports_table_light_1280x720.png](../../evidence/phase_09/web/W09_reports_table_light_1280x720.png) | **Capturada e inspeccionada.** `Reportes` en modo claro con KPIs en **4 columnas**, tabla `DataTable`, estados localizados y nota explícita de alcance. |
| `W09` | [W09_reports_table_dark_1280x720.png](../../evidence/phase_09/web/W09_reports_table_dark_1280x720.png) | **Capturada e inspeccionada.** `Reportes` en modo oscuro. |
| `W10` | [W10_reports_csv_downloaded_1280x720.png](../../evidence/phase_09/web/W10_reports_csv_downloaded_1280x720.png) | **Capturada e inspeccionada (tras fix `DEF-09-05`).** Banner de éxito `Archivo descargado: uts_powerzone_reporte_20261221.csv`. |
| `W10` | [uts_powerzone_reporte_20261221.csv](../../evidence/phase_09/web/uts_powerzone_reporte_20261221.csv) | **Descargado y verificado byte a byte.** `354 bytes`, primeros 3 bytes `239-187-191` (`EF-BB-BF` UTF-8 BOM), 5 filas CSV válidas y sanitizadas. |
| `W11` | [W11_settings_light_1280x720.png](../../evidence/phase_09/web/W11_settings_light_1280x720.png) | **Capturada e inspeccionada.** `Configuración` con parámetros del gimnasio y aviso honesto de mapa de geocerca pendiente. |
| `W12` | [W12_reports_compact_768x900.png](../../evidence/phase_09/web/W12_reports_compact_768x900.png) | **Capturada e inspeccionada.** Layout compacto `768×900` con KPIs **2×2**, botón de menú y scroll horizontal limpio. |
| `W12` | [W12_drawer_open_768x900.png](../../evidence/phase_09/web/W12_drawer_open_768x900.png) | **Capturada e inspeccionada.** `Drawer` abierto con acceso a todos los destinos. |

---

## 2. Evidencia Móvil (`docs/evidence/phase_09/mobile/` + históricas preservadas)

| ID | Archivo / Ubicación | Descripción y verificación |
|---|---|---|
| `M01`–`M02` | `docs/evidence/visual_refinement/final_login/` (6 PNGs) | Login inmersivo aprobado visualmente en claro, oscuro, ayuda, privacidad, `PROD` y compacto. |
| `M03` | `docs/evidence/visual_refinement/dashboard_contrast/` (8 PNGs) + `phase_03/` (13 PNGs) | Dashboard `S01` y navegación inferior permanente de 5 destinos. |
| `M04`–`M05` | `docs/evidence/phase_04/` (10 PNGs) | Acceso QR y geolocalización (escaneo físico de cámara pendiente de hardware real). |
| `M06` | `docs/evidence/phase_05/` (5 PNGs) | Horarios y reservas (`Disponibilidad`, `Mis reservas`). |
| `M07` | `docs/evidence/phase_06/` (2 PNGs) | `Mi rutina` (`assigned`). |
| `M08` | [M08_progress_light.png](../../evidence/phase_09/mobile/M08_progress_light.png) | **Capturada e inspeccionada (`Pixel_8`).** `Mi progreso` en modo claro: KPIs (`64.2 kg`, `3 sesiones`), filtros `30 días`/`90 días`/`Todo`, gráfica de 4 registros y nota neutral. |
| `M08` | [M08_progress_dark.png](../../evidence/phase_09/mobile/M08_progress_dark.png) | **Capturada e inspeccionada (`Pixel_8`).** `Mi progreso` en modo oscuro con alto contraste y legibilidad de ejes y curva. |
| `M09` | [M09_progress_form.png](../../evidence/phase_09/mobile/M09_progress_form.png) | **Capturada e inspeccionada (`Pixel_8`).** Hoja modal `Registrar progreso` con campos `Peso (kg) *`, `Cintura (cm, opcional)`, `Nota personal (opcional)` (`0/140`), `Guardar registro` y `Cancelar`. |
| `M10` | [M10_notices_light.png](../../evidence/phase_09/mobile/M10_notices_light.png) | **Capturada e inspeccionada (`Pixel_8`).** `Avisos` en modo claro: filtros `Todos` / `No leídos (2)`, insignias sincronizadas con el contador del tab inferior (`2`). |
| `M10` | [M10_notices_dark.png](../../evidence/phase_09/mobile/M10_notices_dark.png) | **Capturada e inspeccionada (`Pixel_8`).** `Avisos` en modo oscuro con contraste correcto en insignias, tarjetas y barra inferior. |
| `M11` | [M11_notification_prefs_light.png](../../evidence/phase_09/mobile/M11_notification_prefs_light.png) | **Capturada e inspeccionada (`Pixel_8`).** `Preferencias de avisos`: estado del permiso del dispositivo (`No concedido`), nota honesta `Entrega push en segundo plano pendiente`, botón `Abrir ajustes del sistema` y categorías de cuenta. |
| `M12` | [M12_profile_light.png](../../evidence/phase_09/mobile/M12_profile_light.png) | **Capturada e inspeccionada (`Pixel_8`).** `Perfil` en modo claro: cabecera institucional de solo lectura, teléfono editable, acceso a `Preferencias de avisos`, selector `Sistema`/`Claro`/`Oscuro` y `Reducir transparencia`. |
| `M12` | [M12_profile_dark.png](../../evidence/phase_09/mobile/M12_profile_dark.png) | **Capturada e inspeccionada (`Pixel_8`).** `Perfil` en modo oscuro con `Reducir transparencia` activo (superficies sólidas de alto contraste). |
| `M13` | [M13_home_dark.png](../../evidence/phase_09/mobile/M13_home_dark.png) | **Capturada e inspeccionada (`Pixel_8`).** `Inicio` en modo oscuro tras alternar el icono luna/sol, con navegación inferior de 5 destinos, badge sincronizado (`2`) y tarjetas `Acceso`, `Próxima reserva`, `Rutinas` y `Progreso`. |
