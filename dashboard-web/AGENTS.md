# AGENTS.md — Dashboard Web UTS POWER ZONE

- **Monorepo consolidado:** Ubicado en `D:\power_zone_frontend\frontend\dashboard-web` (`uts_powerzone_dashboard`), integrado mediante `git subtree` sin `--squash` (commit `3e88e24` preservado). Sin `.git` anidado.
- **App móvil intacta:** `pubspec.yaml`, dependencias, pruebas y builds permanecen totalmente independientes entre la raíz móvil y `dashboard-web/`.
- **Diseño obligatorio:** **Premium Fitness Liquid Glass v1.0** (`DashPalette`, `DashColorTheme`, `Manrope` / `DM Sans`).
- **Seguridad:**
  - Solo roles verificados `trainer` y `admin` acceden al panel (`student` o rol inválido -> `/forbidden`).
  - `PROD` (`lib/main_prod.dart`) deshabilita toda simulación y falla de forma segura (`PendingBackendDashRepository`).
  - Prohibido incluir `service_role`, credenciales, datos reales o push real simulado.
- **Git:** No ejecutar `push`, `merge`, `rebase` ni `reset --hard` sin autorización explícita.
- **Validación:** Toda entrega requiere `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, `flutter test -r expanded --concurrency=1` y compilaciones web (`dev`, `demo`, `prod`).
