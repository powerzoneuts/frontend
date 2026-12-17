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

## 3. Trazabilidad de Fase 03 (Directiva Permanente de Desarrollo Frontend)

- **Alcance implementado:** Inicio directo en login institucional (`LoginScreen` sin bienvenida intermedia ni controles técnicos), conservación del primer ingreso guiado y acceso directo a Dashboard `S01` (`/home`) para usuarios con onboarding completo, navegación inferior permanente Liquid Glass de 5 destinos (`Inicio`, `Acceso`, `Horarios`, `Avisos`, `Perfil`), controles completos de apariencia en `Perfil`, y repositorios desacoplados (`DevDemoHomeDashboardRepository` aislado a DEV Demo vs `SupabaseHomeDashboardRepository` honesto sin simulación de operaciones).
- **Relación con tarjetas del tablero:** Continúa la evolución progresiva de UX/UI sobre `UX-05` / `RF-02` / `RF-05` y prepara la estructura modular de los destinos que albergarán las futuras fases (`04` Acceso QR, `05` Horarios y reservas, `06` Rutinas y progreso, `07` Avisos y perfil).
- **Regla de no intervención:** No se crearon, editaron, cerraron ni movieron tarjetas en Trello durante esta fase; la actualización formal en el tablero permanece bajo responsabilidad del supervisor técnico (ChatGPT).
