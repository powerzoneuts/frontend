# AGENTS.md — Dashboard Web UTS POWER ZONE

- **Repositorio independiente:** `D:\power_zone_frontend\dashboard-web` (`uts_powerzone_dashboard`).
- **App móvil intacta:** Prohibido modificar `D:\power_zone_frontend\frontend` desde tareas del dashboard web.
- **Diseño obligatorio:** **Premium Fitness Liquid Glass v1.0** (`DashPalette`, `DashColorTheme`, `Manrope` / `DM Sans`).
- **Seguridad:**
  - Solo roles verificados `trainer` y `admin` acceden al panel (`student` o rol inválido -> `/forbidden`).
  - `PROD` (`lib/main_prod.dart`) deshabilita toda simulación y falla de forma segura (`PendingBackendDashRepository`).
  - Prohibido incluir `service_role`, credenciales, datos reales o push real simulado.
- **Git:** No ejecutar `push`, `merge`, `rebase` ni `reset --hard` sin autorización explícita.
- **Validación:** Toda entrega requiere `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, `flutter test -r expanded --concurrency=1` y compilaciones web (`dev`, `demo`, `prod`).
