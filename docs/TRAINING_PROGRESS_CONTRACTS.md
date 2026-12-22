# Contratos Provisionales de Rutinas y Progreso Físico — Fase 06 (`F06-A` Frontend)

> **Estado:** **Interfaces provisionales y experiencia demostrable listas en frontend (`F06-A`); integración real (`F06-B`) pendiente de Bloque 02-B, verificación de tablas/políticas RLS, matrículas, catálogo de ejercicios, asignación por entrenador y operaciones reales en Supabase.**
> No existen migraciones, RPC ni Edge Functions desplegadas desde este repositorio frontend.

---

## 1. Principios de Privacidad, Neutralidad y Alcance

1. **Separación de conceptos:**
   - Los registros de peso/medidas (`PhysicalProgressRecord`) son **estrictamente privados** del estudiante y **nunca** se muestran en `Inicio`, notificaciones ni vistas públicas.
   - El contador de asistencias (`completedSessionsCount`) proviene del dominio de acceso/asistencias, **nunca** del número de registros de peso ni de abrir la pantalla de rutina.
   - Consultar una rutina no registra una asistencia ni marca ejercicios como completados.
2. **Sin prescripción autónoma ni diagnósticos clínicos:**
   - El estudiante únicamente **consulta** la rutina asignada por un entrenador (`RF-34`); no se implementa creación/asignación de rutinas en la app del estudiante ni generadores automáticos.
   - La visualización de progreso (`RF-35`, `RF-36`) es neutral e informativa (valores exactos, fechas y unidades), sin clasificaciones diagnósticas, rangos de peso ideal ni consejos médicos.
3. **Aislamiento de ambientes (`DEV Demo` vs `DEV Normal` / `PROD`):**
   - `SupabaseRoutinesRepository` y `SupabaseProgressRepository` responden con indisponibilidad honesta (`isBackendPending: true` / `TrainingServiceUnavailableFailure`) sin inventar rutinas, ejercicios ni escrituras locales.
   - `DevDemoRoutinesRepository` y `DevDemoProgressRepository` son exclusivos de `DEV Demo` (`PZ_DEMO_MODE=true`) y nunca son alcanzables en `PROD`.
4. **Limpieza y borrador de sesión:**
   - Los controladores `RoutinesController` y `ProgressController` limpian estado y borradores en memoria al cerrar sesión o cambiar de usuario.
   - Ante fallo de guardado, el borrador del formulario permanece en memoria de la sesión actual para permitir reintento sin pérdida de datos.

---

## 2. Operaciones Esperadas (`F06-B`)

| Contrato | Operación | Roles | Entrada esperada | Respuesta / Reglas |
|---|---|---|---|---|
| `RoutinesRepository` | `fetchDailyRoutine` | `student` | `userId` | `DailyRoutinePlan` (`assigned`, `restDay`, `notAssigned`, `emptyPlan`), `exercises`, `trainerName`, `updatedAt`, `wasRecentlyUpdated`. RLS por estudiante/matrícula. |
| `ProgressRepository` | `fetchProgressOverview` | `student` (y entrenador asignado según política RLS) | `userId` | `ProgressOverviewSnapshot` (`records` privados ordenables cronológicamente, `completedSessionsCount` separado). No altera `student_surveys`. |
| `ProgressRepository` | `createProgressRecord` | `student` | `userId`, `NewProgressRecordInput` (`recordedAt`, `weightKg` 35–250 kg, `waistCm`/`hipCm` opcionales, `note` opcional) | Persistencia en `public.physical_records` (pendiente de verificación de esquema/RLS); rechaza valores inválidos o no finitos; idempotente frente a doble envío. |

---

## 3. Dependencias Reales Pendientes para `F06-B` y Fases Posteriores

1. Cierre previo del **Bloque 02-B** (credenciales Supabase reales, Microsoft Entra ID y verificación de `public.profiles`, `public.roles`, `public.user_roles`, `public.student_surveys` y `public.physical_records`).
2. Catálogo de ejercicios (`RF-32`) y creación/asignación de rutinas por entrenador (`RF-33`), previstos para backend y dashboard web (`F08`).
3. Confirmación de si `RF-34` incluirá persistencia de ejercicios completados por sesión o se mantiene como consulta + asistencia independiente.
4. Políticas RLS y contratos de `enrollment_id`/autoría para `physical_records`, además de posibles reglas de edición/eliminación si se autorizan.
5. **Gamificación (rachas, logros, ranking):** fuera de alcance en `F06-A`; requiere planificación y definición de privacidad explícita antes de implementarse.
