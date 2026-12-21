# Contratos Provisionales de Acceso QR y Geolocalización — Fase 04 (`F04-A` Frontend)

> **Estado:** **Interfaces provisionales listas en frontend (`F04-A`); integración real (`F04-B`) pendiente de Bloque 02-B, políticas RLS, RPC/Edge Functions, módulo real de reservas y configuración de sede en Supabase.**
> No existen migraciones, RPC ni Edge Functions desplegadas desde este repositorio frontend.

---

## 1. Principios de Seguridad y Autorización (Fail-Closed)

1. **El cliente nunca autoriza ingresos ni firma códigos QR:**
   - Flutter captura la ubicación puntual en primer plano (`GeolocatorLocationService`) y la hora local solo como **señales orientativas**; la geocerca oficial, aforo, vigencia de reserva, firma criptográfica y un solo uso del pase corresponden exclusivamente al backend.
   - No se almacenan secretos, claves privadas ni `service_role` en la aplicación.
2. **Aislamiento de ambientes (`DEV Demo` vs `DEV Normal` / `PROD`):**
   - `SupabaseAccessRepository` reporta indisponibilidad honesta (`isBackendPending: true` / `AccessServiceUnavailableFailure`) hasta que los contratos `F04-B` estén desplegados y verificados.
   - `DevDemoAccessRepository` es exclusivo de `DEV` con `demoMode == true` (`main_demo.dart` / `PZ_DEMO_MODE=true`), genera pases marcados con `DEMO-POWERZONE-NO-VALIDO-PARA-INGRESO-*` y el rótulo visible `Demostración · No válido para ingreso`, e impide su instanciación en `PROD`.
3. **Permisos bajo demanda:**
   - Ubicación (`ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION`) se solicita únicamente al pulsar **Generar código de ingreso** tras mostrar explicación previa; nunca en el login ni en segundo plano.
   - Cámara (`CAMERA`) se solicita únicamente dentro de `/access/scanner` al activar el escáner, protegido por rol (`UserRole.trainer` o `UserRole.admin`).

---

## 2. Operaciones Esperadas (`AccessRepository`) y Contratos Provisionales para `F04-B`

| Operación (`AccessRepository`) | Roles autorizados | Entrada esperada desde Frontend | Respuesta esperada desde Backend | Efecto / Idempotencia / Seguridad |
|---|---|---|---|---|
| `fetchAccessOverview` | `student`, `trainer`, `admin` | `userId` (sesión JWT verificada) | `GymAvailabilityStatus` (`open`, `nearCapacity`, `full`, `closed`), `currentOccupancy`, `maxCapacity`, `activeReservation` (opcional), `activeSession` (opcional) | Solo lectura filtrada por `auth.uid()` vía RLS; no deduce asistencia por existencia de QR. |
| `requestAccessQrPass` | `student` | `userId`, `AccessLocationFix` (`latitude`, `longitude`, `accuracyMeters`, `capturedAt`, `isMocked`), `reservationId` (opcional) | `AccessQrPass` firmado/opaco (`passId`, `payload`, `issuedAt`, `expiresAt`, `displayReference`) o rechazo tipado | Backend valida perfil activo, reserva vigente, geocerca institucional, aforo disponible y vigencia; debe ser seguro frente a reintentos repetidos (reemplaza o retorna pase vigente según política). |
| `validateScannedQr` | `trainer`, `admin` | `trainerUserId` (verificado en `public.user_roles`), `rawQrPayload` | `QrValidationDecision` (`allowed`, `actionType`: `entry`/`exit`/`rejected`, `processedAt`, `studentName`, `studentEmail`, `scheduleLabel`, `rejectionReason`) | Operación atómica e idempotente de un solo uso en servidor: valida firma, expiración UTC del servidor, consumo previo (`tokenAlreadyUsed`), reserva/aforo y alternancia entrada/salida; prohibido exponer a `student`. |
| `registerConfirmedExit` | `student` (si política lo habilita) / `trainer` | `userId`, `sessionId` | Confirmación de cierre con marca de salida autorizada del servidor | Idempotente frente a doble pulsación; calcula duración oficial en servidor entre `check_in_at` y `check_out_at`. |
| `fetchAttendanceHistory` | `student` | `userId`, `page` (base 0), `pageSize` (5 por defecto) | `AttendanceHistoryPage` (`items`, `page`, `hasMore`) ordenada descendentemente | Paginada por cursor/rango en servidor; RLS restringida al propietario o personal autorizado. |

---

## 3. Motivos Tipados de Rechazo y Errores (`AccessRejectionReason` / `LocationIssueKind`)

- **Rechazos de servidor (`AccessRejectionReason`):**
  - `backendPending`: servicio/configuración de sede no desplegado.
  - `noActiveReservation`: estudiante sin reserva vigente para la franja actual (dirige a `/schedules`).
  - `outsideGeofence`: coordenada fuera del radio autorizado de la sede (no fija radio ni coordenadas en cliente).
  - `capacityFull`: aforo máximo alcanzado en sala (`RF-17`).
  - `tokenExpired`: pase vencido en reloj autoritativo del servidor (`QR-01`).
  - `tokenAlreadyUsed`: intento de reutilizar un pase ya consumido.
  - `tokenInvalid`: carga no reconocida o firma inválida.
  - `profileInactive` / `unauthorizedRole`: cuenta bloqueada o rol sin permiso de portería.
  - `activeSessionExists` / `noActiveSessionToExit`: inconsistencia de estado de asistencia abierta/cerrada.
- **Incidencias de dispositivo (`LocationIssueKind` / `CameraIssueKind`):**
  - `serviceDisabled`: GPS del sistema desactivado (ofrece acceso a ajustes de ubicación).
  - `denied`: permiso denegado temporalmente (explica motivo y permite reintentar).
  - `deniedForever`: permiso denegado permanentemente (ofrece abrir ajustes de la app y reevaluar al volver `resumed`).
  - `unavailableOrInsufficient`: lectura no disponible o precisión insuficiente (`accuracyMeters > 150 m` o timeout).

---

## 4. Dependencias Reales Pendientes para `F04-B`

1. Cierre previo del **Bloque 02-B** (credenciales Supabase reales, Microsoft Entra ID y verificación de `public.profiles`, `public.roles`, `public.user_roles`).
2. Configuración institucional de sede en servidor (coordenadas, polígono/radio de geocerca y `max_capacity` en `public.gym_settings`).
3. Despliegue de tablas/políticas RLS y RPC/Edge Functions para emisión de tokens QR firmados de corta duración, validación atómica en portería y registro de asistencias.
4. Disponibilidad real del módulo de reservas (**Fase 05**) para validar `noActiveReservation` frente a franjas reales.
