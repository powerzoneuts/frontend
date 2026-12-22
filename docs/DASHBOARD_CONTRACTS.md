# Contratos del Dashboard Web y Sincronización — `F08-A` / `ARQ-05`

> **Estado:** **Contratos provisionales y demostración en memoria (`F08-A`); integración real (`F08-B`) pendiente de Bloque `02-B`, verificación de tablas/políticas RLS, RPCs transaccionales, canales Realtime y pruebas E2E móvil ↔ dashboard.**

---

## 1. Principios de Autorización y Verdad de Servidor

- El dashboard web solo admite roles verificados `trainer` y `admin`. Cualquier sesión `student`, inactiva o con rol inválido es redirigida a `/forbidden` (fail-closed).
- Ninguna operación mutadora escribe directamente en tablas sin pasar por el repositorio/RPC autorizado.
- `PendingBackendDashRepository` (`DEV normal` / `PROD`) falla de forma honesta (`isBackendPending: true`) sin fabricar datos ni mutaciones locales.
- `DevDemoDashRepository` es exclusivo de `main_demo.dart` (`PZ_DEMO_MODE=true`) y mantiene un único estado en memoria dentro de la sesión web.

---

## 2. Mapa de Módulos y Contraparte Móvil

| Módulo Web | Ruta Web | Contraparte Móvil | Permisos Propuestos | Estado Backend (`F08-B`) |
|---|---|---|---|---|
| Inicio / Aforo | `/home`, `/attendance` | `F04-A` (`/access`) | `trainer`, `admin` | Pendiente (`gym_settings`, `attendance_logs`, Realtime) |
| Franjas / Reservas | `/schedules`, `/bookings` | `F05-A` (`/schedules`) | `admin` gestión franjas; ambos consulta/operación | Pendiente (`schedules`, `reservations`, RPCs) |
| Usuarios / Estudiantes | `/users`, `/students` | `02-A` / `RF-05` | `admin` roles/suspensión/asignación; `trainer` sus asignados | Pendiente (`profiles`, `roles`, `user_roles`, asignaciones) |
| Ejercicios / Rutinas | `/exercises`, `/routines` | `F06-A` (`/routines`) | `trainer` asignación a sus estudiantes | Pendiente (`RF-32`, `RF-33`) |
| Progreso físico | `/progress` | `F06-A` (`/progress`) | Solo `trainer` asignado (sin acceso automático `admin`) | Pendiente (`physical_records`, RLS) |
| Comunicados | `/notices` | `F07-A` (`/notices`) | `trainer`, `admin` (según audiencia autorizada) | Pendiente (`RF-29`, FCM) |
| Reportes | `/reports` | — | Según ámbito autorizado; CSV sanitizado contra fórmulas | Pendiente |
| Configuración | `/settings` | `F04-A` / `F05-A` | `admin` edición; `trainer` consulta | Pendiente (`RF-27`, mapa geocerca oficial) |

---

## 3. Sincronización Futura App ↔ Dashboard (`SYNC-03/04/05`, `RF-22`)

- **Objetivo de latencia:** `<= 3 s` en pruebas repetidas sobre backend real (**No ejecutado** en `F08-A`).
- **Estrategia prevista para `F08-B`:** suscripciones Realtime autenticadas por sesión, deduplicación por ID/timestamp UTC del servidor, *resnapshot* al reconectar, manejo de respuesta incierta y limpieza total al cerrar sesión.
