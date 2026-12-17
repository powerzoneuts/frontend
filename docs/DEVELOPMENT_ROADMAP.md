# Hoja de Ruta Aprobada — UTS POWER ZONE (Frontend)

Las fases técnicas complementan los sprints originales del tablero Trello y delimitan estrictamente el alcance autorizado en cada etapa.

| Fase | Módulo | Estado |
|---|---|---|
| **00** | **Fundamentos Flutter** | **Completada y aprobada** |
| **01** | **Design System & Liquid Glass** | **Completada y aprobada** (con observaciones menores documentadas) |
| **02** | **Autenticación y onboarding** | **Bloque 02-A implementado** (Bloque 02-B pendiente de credenciales Supabase/Microsoft y auditoría backend) |
| **03** | **Inicio y navegación principal** | **Implementada en frontend** (Dashboard `S01` + Shell 5 destinos Liquid Glass + Directiva Permanente; datos reales pendientes de módulos 04–07) |
| 04 | Acceso QR y geolocalización | Pendiente (evolucionará dentro de la pestaña `Acceso`) |
| 05 | Horarios y reservas | Pendiente (evolucionará dentro de la pestaña `Horarios`) |
| 06 | Rutinas y progreso físico | Pendiente (evolucionará desde los accesos de `S01`) |
| 07 | Notificaciones y perfil | Pendiente (evolucionará en `Avisos` y `Perfil`) |
| 08 | Dashboard web | Pendiente |
| 09 | QA y optimización final | Pendiente |

> **Regla de control:** No está permitido iniciar la Fase 04 ni implementar funcionalidades de fases posteriores sin aprobación explícita.

## Directiva Permanente de Desarrollo Incremental

1. UTS POWER ZONE evoluciona como una **única aplicación institucional orientada al usuario final**.
2. Al iniciar sin sesión válida, la app abre directamente en el Login institucional (`LoginScreen`) sin bienvenida intermedia ni cinta `DEBUG`.
3. El Shell inferior de 5 destinos (`Inicio`, `Acceso`, `Horarios`, `Avisos`, `Perfil`) es permanente; cada fase sustituye placeholders dentro de estas mismas rutas.
4. Las simulaciones (`main_demo.dart`) y el catálogo interno (`main_design_system.dart`) permanecen estrictamente aislados en `DEV` y bloqueados en `PROD`.
5. Cada entrega debe validar compilaciones, pruebas y recorrido visual en dispositivo/emulador.
