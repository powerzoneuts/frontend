# Handoff Técnico hacia Integración Backend (`02-B` y `F04-B`–`F08-B`)

## Orden lógico de integración recomendado

1. **Bloque `02-B` — Identidad, roles y perfil:**
   - Credenciales Supabase (`SUPABASE_URL`, `SUPABASE_ANON_KEY`) y tenant oficial Microsoft Entra ID (`@correo.uts.edu.co`, `@uts.edu.co`).
   - Verificar tablas y políticas RLS reales: `public.profiles`, `public.roles`, `public.user_roles`, `public.training_goals`, `public.student_surveys`, `public.physical_records`.
2. **Fase `05-B` — Configuración de sede, horarios y reservas:**
   - Contratos en [RESERVATION_CONTRACTS.md](../../RESERVATION_CONTRACTS.md): RPCs transaccionales de reserva, cancelación y modificación atómica; reglas `bookingHorizonDays`, `maxWeeklyBookings` y `cancellationCutoffMinutes`.
3. **Fase `04-B` — Acceso QR, geocerca y asistencias:**
   - Contratos en [ACCESS_CONTRACTS.md](../../ACCESS_CONTRACTS.md): emisión de QR firmado de corta duración, validación atómica de un solo uso en portería, geocerca y aforo oficial (`gym_settings`).
4. **Fase `06-B` — Catálogo de ejercicios, rutinas y progreso físico:**
   - Contratos en [TRAINING_PROGRESS_CONTRACTS.md](../../TRAINING_PROGRESS_CONTRACTS.md): matrículas, `RF-32`, `RF-33` y RLS estricta para `physical_records`.
5. **Fase `07-B` — Bandeja de avisos, preferencias y push FCM:**
   - Contratos en [NOTIFICATION_PROFILE_CONTRACTS.md](../../NOTIFICATION_PROFILE_CONTRACTS.md): `markAsRead` autoritativo, `RF-29` segmentación, ciclo de vida de token push y pruebas en segundo plano / app cerrada.
6. **Fase `08-B` — Dashboard web, Realtime, auditoría y mapa oficial:**
   - Contratos en [DASHBOARD_CONTRACTS.md](../../../dashboard-web/docs/DASHBOARD_CONTRACTS.md): canales Realtime por sesión, objetivo de latencia `<= 3 s`, proveedor de mapa para geocerca oficial y auditoría inalterable.

## Nota arquitectónica (`SYNC-01`)

El monorepo ya unifica ambos proyectos con `pubspec.yaml` independientes. La extracción de DTOs/enums a un paquete Dart interno compartido se recomienda después de congelar los contratos reales de `02-B` y `F04-B`–`F08-B`.
