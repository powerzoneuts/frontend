# Contratos Provisionales de Notificaciones, Avisos y Perfil — Fase 07 (`F07-A` Frontend)

> **Estado:** **Interfaces provisionales y experiencia móvil consolidada en frontend (`F07-A`); integración real (`F07-B`) pendiente de Bloque 02-B, verificación de tablas/políticas RLS, segmentación de comunicados (`RF-29`), proveedor push real (FCM) y pruebas end-to-end con app cerrada/segundo plano.**
> No existen migraciones, RPC ni Edge Functions desplegadas desde este repositorio frontend.

---

## 1. Principios de Seguridad, Fuente Única y Privacidad

1. **Bandeja y contador unificados:**
   - La campana de `Inicio`, la insignia de la pestaña `Avisos`, el filtro `No leídos` y `Novedades institucionales` derivan del mismo repositorio/estado (`DevDemoNotificationsRepository` + `noticesRevisionProvider` en `DEV Demo`; `SupabaseNotificationsRepository` en `DEV normal`/`PROD`).
   - El contador de no leídos **solo** cambia tras confirmación del repositorio (`markAsRead`). Nunca se decrementa de forma optimista ni por renderizar la lista.
   - Los avisos se deduplican por `id` y se ordenan cronológicamente descendente.
2. **Lista blanca de rutas (`NoticeTargetRoute`):**
   - Solo se permiten destinos internos conocidos (`schedules`, `access`, `routines`, `progress`).
   - Se rechazan URLs externas o rutas arbitrarias del payload.
   - Pulsar una notificación nunca ejecuta acciones mutadoras (reservar, cancelar ni generar QR).
3. **Separación de tres estados de notificación:**
   - Preferencias de cuenta confirmadas por repositorio (`NotificationCategoryPreference`).
   - Permiso de notificaciones del sistema operativo (`SystemNotificationPermissionStatus`), solicitado bajo demanda en `Preferencias de avisos`, nunca en login.
   - Estado de suscripción push real (`PushSubscriptionStatus.pendingIntegration` hasta `F07-B`).
   - La bandeja in-app funciona independientemente del permiso push.
4. **Privacidad:**
   - Ningún aviso ni vista previa de bloqueo incluye peso, medidas, notas privadas, tokens QR ni datos de otros estudiantes.
   - En `Perfil`, nombre, correo institucional y rol son de solo lectura; solo el teléfono admite validación y edición según permisos del repositorio.
5. **Aislamiento (`DEV Demo` vs `DEV Normal` / `PROD`):**
   - `SupabaseNotificationsRepository` responde `isBackendPending: true` sin datos ni preferencias simuladas en `DEV normal`/`PROD`.
   - `DevDemoNotificationsRepository` es exclusivo de `DEV Demo` (`PZ_DEMO_MODE=true`) y nunca se instancia en `PROD`.

---

## 2. Operaciones Esperadas (`F07-B`)

| Contrato | Operación | Roles | Entrada esperada | Respuesta / Seguridad |
|---|---|---|---|---|
| `NotificationsRepository` | `fetchNotices` | `student`, `trainer`, `admin` | `userId`, `page`, `pageSize` | `NoticesPage` (`items`, `unreadCount` total autoritativo, `page`, `hasMore`). RLS por destinatario/segmentación en servidor. |
| `NotificationsRepository` | `markAsRead` | `student`, `trainer`, `admin` | `userId`, `noticeId` | Retorna `unreadCount` actualizado desde servidor; idempotente ante repetición. |
| `NotificationsRepository` | `fetchPreferences` | `student`, `trainer`, `admin` | `userId` | Lista de `NotificationCategoryPreference` con `isEditable` y `lockReason` gobernados por servidor. |
| `NotificationsRepository` | `updatePreference` | `student`, `trainer`, `admin` | `userId`, `category`, `enabled` | Rechaza cambios en categorías no editables; confirma persistencia antes de actualizar UI. |
| *Push device lifecycle (propuesto)* | `registerPushToken` / `revokePushToken` | autenticado | `userId`, `deviceToken`, `platform` | Asociar/desasociar instalación al iniciar/cerrar sesión y refrescar token sin registrar tokens en logs. |

---

## 3. Dependencias Reales Pendientes para `F07-B`

1. Cierre previo del **Bloque 02-B** (credenciales Supabase reales, Microsoft Entra ID y verificación de `public.profiles`, `public.roles`, `public.user_roles`).
2. Publicación y segmentación de comunicados (`RF-29`), previstas para backend y dashboard web (`F08`).
3. Integración con proveedor de mensajería push (FCM) y pruebas reales con app cerrada, segundo plano y primer plano (`RF-28`).
4. Persistencia real de lectura, conteo autoritativo, preferencias por categoría y actualización de teléfono en `public.profiles` (`RF-05`).
