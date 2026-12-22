# Trazabilidad con Trello — UTS POWER ZONE

- **Tablero oficial:** `https://trello.com/b/yHPZxD88/powerzoneuts`
- **Responsable de actualización en Trello:** Supervisor técnico (ChatGPT). El agente de desarrollo no crea, edita, elimina, cierra ni mueve tarjetas.

---

## 1. Tarjetas cerradas (Fases 00 y 01)

- **ARQ-07 — Estructura del proyecto Flutter y gestión de estado** (`https://trello.com/c/OhlLo4R4`): Cerrada tras aprobación de Fase 00.
- **DEV-01 — Crear proyecto Flutter: estructura, tema, navegación y flavors** (`https://trello.com/c/yxjW97Dg`): Cerrada tras aprobación de Fase 00.
- **UX-05 — Sistema de diseño y prototipo de alta fidelidad** (`https://trello.com/c/D2UUg3vm`): Cerrada tras aprobación de Fase 01 (equivalencia aprobada con Hatchable v15).

---

## 2. Tarjetas activas en Fase 02

- **RF-01 — Registro de usuarios con correo institucional** (`https://trello.com/c/2OckGoPz`): Bloque 02-A cubierto mediante primer acceso Microsoft Entra ID (`FirstAccessInfoScreen` + `OAuthProvider.azure`) sin formularios de contraseña; integración real pendiente del Bloque 02-B.
- **RF-02 — Inicio y cierre de sesión con sesión persistente** (`https://trello.com/c/dbUYhirb`): Bloque 02-A cubierto con `LoginScreen`, `AuthController`, `SecureSupabaseLocalStorage` (`flutter_secure_storage`) y `signOut`; validación real pendiente del Bloque 02-B.
- **RF-04 — Roles y permisos** (`https://trello.com/c/Vsy2nO8y`): Verificación *fail-closed* sobre contrato `public.user_roles` (`UserRole` sin inferencia local ni `user_metadata`), bloqueo `noRoleAssigned` y `authorizationError`.
- **RF-05 — Perfil de usuario y consentimiento de datos** (`https://trello.com/c/LoGYGAUk`): Pantalla de consentimiento expreso sin preselección, perfil inicial con edición exclusiva de teléfono y encuesta de 5 preguntas implementados en frontend; persistencia real y aprobación oficial pendientes del Bloque 02-B.
- **RF-03 — Recuperación y cambio de contraseña** (`https://trello.com/c/CGIvCHwN`): **En conciliación arquitectónica**. Según la decisión obligatoria, Microsoft Entra ID gestiona exclusivamente las contraseñas institucionales; adaptada como ayuda de acceso institucional (`AccessHelpScreen` / A04) sin implementar recuperación local.

---

## 3. Trazabilidad de Fase 03 y Consolidación Visual v1.0

- **Referencia visual vigente:** [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) (**Premium Fitness Liquid Glass v1.0**, aprobado el 20-12-2026).
- **Estado consolidado:** **Login aprobado visualmente**; **Dashboard `S01` aprobado provisionalmente** como base evolutiva; **Bloque 02-A, Fase 03, `F04-A` y `F05-A` implementadas** en frontend; **Bloque 02-B, `F04-B` y `F05-B` bloqueados** (pendiente credenciales reales Supabase/Microsoft, auditoría BD/RLS y contratos/RPCs reales).
- **Alcance implementado en Fase 03:** Inicio directo en login institucional (`LoginScreen`), conservación del primer ingreso guiado y acceso directo a Dashboard `S01` (`/home`) para usuarios con onboarding completo, navegación inferior permanente Liquid Glass de 5 destinos (`Inicio`, `Acceso`, `Horarios`, `Avisos`, `Perfil`), controles completos de apariencia en `Perfil`, y repositorios desacoplados (`DevDemoHomeDashboardRepository` aislado a DEV Demo vs `SupabaseHomeDashboardRepository` honesto).
## 4. Trazabilidad de Fase 04 (`F04-A` Frontend — Acceso QR y Geolocalización)

- **Alcance implementado en `F04-A`:**
  - **RF-13 / RF-15 / RF-16 / RF-18 (alcance UI y lógica cliente):** Pestaña permanente `/access` (`AccessTabScreen`), vinculación de estado en tarjeta hero del Dashboard `S01`, solicitud de ubicación en primer plano bajo demanda con explicación previa (`GeolocatorLocationService`), manejo de denegación/denegación permanente/servicio desactivado/fuera de zona/imprecisión, reevaluación al reanudar (`WidgetsBindingObserver`), pase QR de alto contraste sobre fondo blanco sólido sin desenfoque (`AccessQrPassCard`), contador orientativo de vigencia, ocultamiento al expirar y renovación sin reintentos superpuestos, sesión activa confirmada/cierre e historial paginado (`5` por página).
  - **RF-14 / RF-19 (escáner de rol autorizado — alcance frontend):** Ruta `/access/scanner` (`AccessScannerScreen`) restringida en `resolveAppRedirect` exclusivamente a `UserRole.trainer` y `UserRole.admin`, permiso de cámara bajo demanda (`PermissionHandlerCameraService`), prevención de doble lectura y estados de procesamiento, permitido (ingreso/salida) y rechazado con motivo.
  - **RF-17 / QR-01 (dependientes de backend):** Representación de estados de aforo completo, expiración, rechazo de geocerca, rechazo de reserva e indisponibilidad honesta en `SupabaseAccessRepository`; no se fabrican tokens reales ni se autoriza localmente en cliente.
- **Contratos provisionales y bloqueos:** Documentados en [ACCESS_CONTRACTS.md](ACCESS_CONTRACTS.md). La integración real (`F04-B`) depende del **Bloque 02-B**, configuración oficial de sede, RPC/Edge Functions y reservas reales (Fase 05).
- **Regla de no intervención:** No se crearon, editaron, cerraron ni movieron tarjetas en Trello; la revisión de tarjetas corresponde exclusivamente al supervisor técnico.

## 5. Trazabilidad de Fase 05 (`F05-A` Frontend — Horarios y Reservas)

- **Alcance implementado en `F05-A`:**
  - **RF-08 / RF-09 / RF-10 / RF-12 (alcance UI y lógica cliente):** Pestaña permanente `/schedules` (`SchedulesTabScreen`) con segmentos `Disponibilidad` y `Mis reservas`, selector horizontal de fechas (`SpanishDateFormatter`), estados diferenciados (carga, vacío, sede cerrada, fuera de ventana, cupo lleno, error, pendiente backend), confirmación de reserva con prevención de doble envío, cancelación confirmada, modificación atómica segura solo bajo contrato/fixture y paginación de anteriores.
  - **RF-07 / RF-11 (dependientes de backend):** Consumo de reglas (`bookingHorizonDays`, `maxWeeklyBookings`, `supportsAtomicModification`, `cancellationCutoffMinutes`) y estado de indisponibilidad honesta en `SupabaseSchedulesRepository` sin inventar reglas institucionales.
  - **Coordinación `Inicio` / `Horarios` / `Acceso` (`RF-13`–`RF-19`):** Almacén compartido en `DEV Demo` (`DevDemoSchedulesRepository` + `demoSchedulesRevisionProvider`) y coherencia de fechas relativas; cancelar la reserva de hoy limpia `Próxima reserva` e impide generar QR vigente; una reserva futura no habilita QR para hoy.
- **Contratos provisionales y bloqueos:** Documentados en [RESERVATION_CONTRACTS.md](RESERVATION_CONTRACTS.md). La integración real (`F05-B`) depende del **Bloque 02-B**, tablas/políticas RLS y RPCs transaccionales en Supabase.

## 6. Trazabilidad de Fase 06 (`F06-A` Frontend — Rutinas y Progreso Físico)

- **Alcance implementado en `F06-A`:**
  - **RF-34 (consulta de rutina diaria asignada):** Pantalla secundaria `/routines` (`RoutinesScreen`) con estados diferenciados (`assigned`, `restDay`, `notAssigned`, `emptyPlan`, `updated`, carga, error y pendiente backend) y hoja `Ver ejercicio`.
  - **RF-35 / RF-36 (progreso físico privado y gráfica):** Pantalla secundaria `/progress` (`ProgressScreen`) con filtro cronológico (`30 días`, `90 días`, `Todo`), gráfica neutral `WeightEvolutionChart` (0, 1 y N puntos con alternativa textual), histórico exacto, formulario `Registrar progreso` con validación `es_CO`, borrador en sesión y prevención de doble envío.
  - **RF-32 / RF-33 (dependencias backend/web `F08`):** Sin generador automático ni CRUD de entrenador en la app móvil.
- **Contratos y bloqueos:** Documentados en [TRAINING_PROGRESS_CONTRACTS.md](TRAINING_PROGRESS_CONTRACTS.md). `F06-B` depende del **Bloque 02-B**, RLS y contratos reales de `physical_records`, catálogo y asignación.
- **Backlog de evidencias QA pendientes (`F09`):** escáner por rol autorizado en dispositivo físico, ingreso/salida y rechazos QR restantes (`F04`), confirmación/modificación atómica/sede cerrada/llena/PROD *fail-closed* (`F05`), escenarios adicionales de `Mi progreso`/teclado/errores de red (`F06`) y diálogo real de permiso de notificaciones/push en dispositivo físico (`F07`).

## 7. Trazabilidad de Fase 07 (`F07-A` Frontend — Notificaciones, Avisos y Perfil)

- **Alcance implementado en `F07-A`:**
  - **RF-30 (bandeja unificada y contador compartido):** `NoticesTabScreen` (`/notices`) y `NoticesController` sincronizados con campana y `Novedades institucionales` de `Inicio` (`noticesRevisionProvider`), filtros `Todos`/`No leídos`, detalle en hoja inferior con lista blanca `NoticeTargetRoute`, deduplicación por ID y paginación.
  - **RF-31 / RF-28 (preferencias y permiso del sistema):** `NotificationPreferencesScreen` (`/profile/notifications`) separando preferencias de cuenta, permiso del sistema (`PermissionHandlerNotificationService`) y estado push pendiente (`F07-B`).
  - **RF-05 (perfil institucional y teléfono):** `ProfileTabScreen` (`/profile`) con cabecera institucional de solo lectura, edición de teléfono validada (`InputSanitizers.validatePhone`, demo en memoria vs honesto en `PROD`), apariencia, privacidad, ayuda y cierre de sesión con limpieza de estado.
  - **RF-29 (publicación/segmentación):** fuera de alcance en app estudiante (prevista para backend y dashboard web `F08`).
- **Contratos y bloqueos:** Documentados en [NOTIFICATION_PROFILE_CONTRACTS.md](NOTIFICATION_PROFILE_CONTRACTS.md). `F07-B` depende de `02-B`, RLS y proveedor push real.

## 8. Consolidación Monorepo y Fase 08 (`F08-A` Frontend — Dashboard Web)

- **Consolidación:** `dashboard-web/` integrado en `https://github.com/powerzoneuts/frontend.git` vía `git subtree` sin `--squash` (preserva `0039c30` móvil y `3e88e24` web, sin `.git` anidado).
- **Alcance frontend (`F08-A`):** `DASH-01`, `DASH-02`, `RF-21`–`RF-27`, `RF-29`, `RF-32`, `RF-33` preparados en Flutter Web con `PendingBackendDashRepository` honesto para `PROD` y `DevDemoDashRepository` aislado para `DEV Demo`. Ver [dashboard-web/docs/DASHBOARD_CONTRACTS.md](../dashboard-web/docs/DASHBOARD_CONTRACTS.md).
- **Pendiente (`F08-B` / `F09`):** integración real Supabase/Entra ID/Realtime y mapa oficial de geocerca. El cierre visual web (`F09-A`) ya cuenta con **19 PNGs + 1 CSV verificado** en `docs/evidence/phase_09/web/`; permanecen pendientes las capturas móviles (`M08`–`M13`) y vistas web opcionales por rol (`trainer`, `student` rechazado). Ver [EVIDENCE_INDEX.md](qa/phase_09/EVIDENCE_INDEX.md).
