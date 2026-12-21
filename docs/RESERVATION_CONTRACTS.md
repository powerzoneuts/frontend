# Contratos Provisionales de Horarios y Reservas — Fase 05 (`F05-A` Frontend)

> **Estado:** **Interfaces provisionales y experiencia demostrable listas en frontend (`F05-A`); integración real (`F05-B`) pendiente de Bloque 02-B, verificación de tablas/políticas RLS, RPC transaccionales de reserva/cancelación/modificación y reglas institucionales definitivas en Supabase.**
> No existen migraciones, RPC ni Edge Functions desplegadas desde este repositorio frontend.

---

## 1. Principios de Seguridad, Concurrencia y Verdad de Servidor

1. **El cliente nunca decide cupos ni autoriza reservas:**
   - La disponibilidad (`availableSpots / maxSpots`), el horizonte reservable (`bookingHorizonDays`), los límites semanales (`maxWeeklyBookings`), las ventanas de cancelación y la elegibilidad para ingreso QR son gobernados exclusivamente por el backend.
   - El frontend **no** descuenta cupos de forma optimista ni da por confirmada una reserva o cancelación antes de recibir respuesta autorizada del repositorio.
   - Los cupos de una franja reservable **no** se derivan del aforo físico actual dentro de la sala ni viceversa.
2. **Modificación segura:**
   - Solo se habilita el cambio directo de franja cuando el repositorio declara `supportsAtomicModification == true`.
   - Prohibido implementar en cliente una secuencia `cancelar → reservar` que arriesgue perder el cupo original en caso de fallo de red o concurrencia.
3. **Aislamiento estricto (`DEV Demo` vs `DEV Normal` / `PROD`):**
   - `SupabaseSchedulesRepository` falla de forma segura y honesta (`isBackendPending: true` / `ScheduleServiceUnavailableFailure`) hasta que los contratos `F05-B` estén desplegados.
   - `DevDemoSchedulesRepository` es exclusivo de `DEV Demo` (`main_demo.dart` / `PZ_DEMO_MODE=true`), utiliza un almacén en memoria compartido para coordinar `Inicio`, `Horarios` y `Acceso`, y nunca es alcanzable en `PROD`.
4. **Coherencia temporal:**
   - El formato visible en `es_CO` está centralizado en `SpanishDateFormatter` (`lib/core/utils/spanish_date_formatter.dart`).
   - El reloj local solo se usa para presentación orientativa y nunca como fuente de autorización.

---

## 2. Operaciones Esperadas (`SchedulesRepository`) y Contratos para `F05-B`

| Operación | Roles | Entrada esperada | Respuesta esperada | Efecto / Idempotencia / Seguridad |
|---|---|---|---|---|
| `fetchDayAvailability` | `student`, `trainer`, `admin` | `userId`, `date` (fecha local de sede) | `ScheduleDayAvailability` (`facilityStatus`, `slots`, `rules`, `facilityMessage`) | Solo lectura por fecha; distingue sede abierta, cerrada, fuera de ventana, día sin franjas y cupo lleno. |
| `fetchReservations` | `student` | `userId`, `page`, `pageSize` | `ReservationsPage` (`upcoming`, `past`, `page`, `hasMorePast`) | RLS filtrada por `auth.uid()`; lista próximas y anteriores paginadas. |
| `createReservation` | `student` | `userId`, `slotId` | `BookingActionResult` (`booking`, `message`) o rechazo tipado | Operación transaccional en servidor: valida cupo disponible, límite semanal, ausencia de cruces y ventana; idempotente frente a doble envío. |
| `cancelReservation` | `student` | `userId`, `bookingId` | Confirmación de cancelación | Valida estado elegible y ventana de cancelación en servidor; libera cupo de forma atómica e invalida estado local de `Inicio`, `Horarios` y `Acceso`. |
| `modifyReservation` | `student` | `userId`, `bookingId`, `newSlotId` | `BookingActionResult` (`isAtomicModification: true`) | Operación **atómica** en servidor: si falla la toma de la nueva franja, preserva intacta la reserva original. |
| `fetchNextReservation` | `student` | `userId` | `ReservationRecord?` | Lectura ligera para sincronizar la tarjeta `Próxima reserva` de `Inicio`. |

---

## 3. Motivos Tipados de Rechazo (`ScheduleRejectionReason`)

- `backendPending`: servicio/configuración de horarios y reservas no desplegado.
- `slotFull`: cupos agotados al confirmar.
- `conflictExists`: cruce de horario o reserva duplicada en la misma franja.
- `weeklyLimitReached`: límite semanal institucional alcanzado (`RF-11`).
- `outsideBookingWindow`: fecha u hora fuera del horizonte permitido.
- `facilityClosed`: sede cerrada o mantenimiento programado.
- `sessionExpired`: sesión institucional inválida o vencida.
- `reservationNotFound`: la reserva ya no existe o no admite la transición solicitada.
- `modificationNotSupported`: el backend no expone modificación atómica.
- `uncertainResponse`: falta de confirmación inequívoca; obliga a refrescar antes de reintentar.

---

## 4. Dependencias Reales Pendientes para `F05-B`

1. Cierre previo del **Bloque 02-B** (credenciales Supabase reales, Microsoft Entra ID y verificación de `public.profiles`, `public.roles`, `public.user_roles`).
2. Definición y despliegue de tablas/políticas RLS para catálogo de horarios, excepciones de calendario/cierres, reglas de reserva y registros de reservas (`RF-07`, `RF-11`).
3. RPC/Edge Functions transaccionales para reservar (`RF-09`), cancelar (`RF-10`) y modificar atómicamente (si la política institucional lo habilita).
4. Integración cruzada con `F04-B` para validar que el pase QR solo se emita sobre reservas confirmadas y vigentes en reloj UTC del servidor.
