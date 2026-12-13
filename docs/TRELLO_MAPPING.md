# Trazabilidad con Trello — UTS POWER ZONE

- **Tablero oficial:** `https://trello.com/b/yHPZxD88/powerzoneuts`
- **Responsable de actualización en Trello:** Supervisor técnico (ChatGPT). El agente de desarrollo no crea, edita, elimina, cierra ni mueve tarjetas.

---

## 1. Tarjetas cerradas (Fase 00)

- **ARQ-07 — Estructura del proyecto Flutter y gestión de estado** (`https://trello.com/c/OhlLo4R4`): Cerrada tras aprobación de Fase 00.
- **DEV-01 — Crear proyecto Flutter: estructura, tema, navegación y flavors** (`https://trello.com/c/yxjW97Dg`): Cerrada tras aprobación de Fase 00.

---

## 2. Tarjeta activa en Fase 01

### UX-05 — Sistema de diseño y prototipo de alta fidelidad

- **Enlace:** `https://trello.com/c/D2UUg3vm`
- **Estado en tablero:** En progreso.
- **Alcance cubierto en Fase 01 (Flutter):**
  - Biblioteca centralizada de tokens y componentes reutilizables `Pz*` en `lib/core/theme/` y `lib/shared/widgets/` fiel a Hatchable (`proj_i9Rh6GBBA83J`, v15).
  - Material *Fresh Apple Liquid Glass* en tres niveles (`light`, `regular`, `elevated`) con alto contraste y transparencia reducida.
  - Navegación flotante inferior `PzFloatingBottomNav` y barra superior `PzTopBar`.
  - Catálogo interactivo **PowerZone Design System** (`/design-preview`) restringido en `PROD`.
  - Persistencia local de apariencia (`shared_preferences`), accesibilidad, pruebas automatizadas y evidencias visuales en `docs/evidence/phase_01/`.
- **Nota de trazabilidad:** El supervisor técnico recomendó aprobar la Fase 01 con las observaciones documentadas y reconocer el prototipo oficial de Hatchable como equivalente al prototipo Figma para el seguimiento de `UX-05` en Trello (cuya actualización de tarjeta corresponde exclusivamente al supervisor técnico).
