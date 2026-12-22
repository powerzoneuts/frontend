# Matriz RF / RNF y Aceptación `F09-A`

| ID / Req | Plataforma | Estado `F09-A` | Evidencia / Nota |
|---|---|---|---|
| `RF-01`, `RF-02`, `RF-04`, `RF-05` (`02-A`) | Móvil | **Parcial (frontend)** | Flujos, guardas *fail-closed* y teléfono validado cubiertos por suite móvil (`86/86`). `02-B` real pendiente. |
| `RF-03` | Móvil | **No aplica (conciliación)** | Recuperación administrada exclusivamente por Microsoft Entra ID (`AccessHelpScreen`). |
| `RF-13`–`RF-19`, `QR-01` (`F04-A`) | Móvil | **Parcial (frontend)** | Ubicación bajo demanda, QR demo no válido, expiración/renovación, historial paginado y escáner por rol. `F04-B` real pendiente. |
| `RF-07`–`RF-12` (`F05-A`) | Móvil | **Parcial (frontend)** | Disponibilidad, reserva/cancelación/modificación segura, Mis reservas y sync con Inicio/Acceso. `F05-B` real pendiente. |
| `RF-32`–`RF-36` (`F06-A`) | Móvil | **Parcial (frontend)** | `Mi rutina`, `Mi progreso` (`M08` claro/oscuro, `M09` formulario), gráfica `0/1/N` y validaciones `es_CO`. `F06-B` real pendiente. |
| `RF-28`–`RF-31` (`F07-A`) | Móvil | **Parcial (frontend)** | Bandeja unificada (`M10`), lista blanca de rutas, preferencias y permiso del SO (`M11`), perfil (`M12`). `F07-B` (push FCM real) pendiente. |
| `DASH-01`, `DASH-02`, `RF-21`–`RF-27`, `RF-29`, `RF-32`, `RF-33` (`F08-A`) | Web | **Parcial (frontend)** | Implementado en `dashboard-web/` con guardas (`admin`, `trainer`, `student` denegado), KPIs 4/2/1, tablas, pluralización corregida (`DEF-09-08`), descarga CSV UTF-8 BOM verificada byte a byte, `PROD` *fail-closed* y **22 PNGs + 1 CSV** en `docs/evidence/phase_09/web/`. `F08-B` real pendiente. |
| `RNF-02`, `SYNC-03/04/05` | Móvil ↔ Web | **No ejecutado** | Requiere backend Supabase + Realtime real (`<= 3 s` objetivo). |
| `RNF-06` / `RNF-07` | Móvil / Web | **Parcial (frontend)** | `360×640` `1.6×`, `768×900`, `1280×720`, claro/oscuro y movimiento/transparencia reducidos verificados en tests. SUS con usuarios reales pendiente. |
| `SYNC-01` | Monorepo | **Parcial** | Monorepo consolidado vía `git subtree`; paquete Dart compartido portable propuesto para post-integración. |
