# Plan de QA Frontend — Fase 09-A (`UTS POWER ZONE`)

- **Rama:** `feature/phase-09-frontend-qa` (creada desde `9def7de` en `feature/phase-08-monorepo-consolidation`).
- **Alcance:** Auditoría técnica, pruebas unitarias/widget, compilaciones y preparación de handoff backend del **monorepo frontend** (app móvil en `./` + dashboard web en `./dashboard-web/`).
- **Fuera de alcance:** integración real Supabase/Microsoft Entra ID (`02-B`, `F04-B`–`F08-B`), RLS/RPC en servidor, push FCM en segundo plano/app cerrada, pruebas E2E multiusuario, evaluación SUS con personas reales, firma institucional de APK y despliegue.

## Niveles de verificación diferenciados

| Nivel | Descripción | Estado en `F09-A` |
|---|---|---|
| Unitarias / Widget | Lógica de dominio, repositorios, guardas, aislamiento `DEV Demo`/`PROD`, accesibilidad `360×640` `1.6×` y `768×900`/`1280×720` | Ejecutado en ambos clientes |
| Compilaciones locales | `flutter build apk` (móvil) y `flutter build web` (web) sin firma institucional | Ejecutado |
| Evidencia visual previa | Capturas reales en `Pixel_8` guardadas en `docs/evidence/visual_refinement/`, `phase_04/`, `phase_05/` y `phase_06/` | Preservadas |
| Evidencia visual web (`F09-A`) | 19 capturas reales en Chromium (`1280×720`, `768×900`, claro/oscuro, `DEMO`/`PROD`) + descarga CSV verificada (`239-187-191`) en `docs/evidence/phase_09/web/` | Ejecutado y verificado |
| Evidencia visual pendiente | `docs/evidence/phase_07/`, `Mi progreso` / `escáner` físico (`M08`–`M13`) y vistas web opcionales (`trainer`, `student` rechazado) | Registrado en [EVIDENCE_INDEX.md](EVIDENCE_INDEX.md) |
| Backend real / E2E / SUS | RLS, Realtime `<= 3 s`, QR firmado `<= 2 s`, push FCM y pruebas con usuarios reales | No ejecutado (bloqueado por backend) |
