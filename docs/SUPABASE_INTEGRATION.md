# Auditoría e Integración con Supabase — UTS POWER ZONE (Fase 02)

## 1. Resultado de Auditoría Previa del Backend (Desde Workspace Frontend)

El workspace autorizado (`D:\power_zone_frontend\frontend`) contiene exclusivamente el código fuente Flutter y la documentación frontend. No se encontraron documentos backend previos (`docs/01-MVP-Scope.md`, `docs/07-BaseDatos.md`, `docs/08-RLS.md`), migraciones SQL ni credenciales activas de Supabase en este entorno local.

Conforme a las reglas de la Fase 02, **no se modificó Supabase ni se ejecutó SQL**, clasificándose los recursos esperados de forma honesta:

| Recurso esperado en backend | Estado de verificación (Fase 02) | Uso previsto en Frontend |
|---|---|---|
| Proyecto Supabase autorizado (`URL` / `Publishable Key`) | **Acceso no disponible** | Requerido vía `--dart-define` para Bloque 02-B |
| `public.profiles` | **Documentado, pero no verificado** | Perfil institucional de lectura, estado `is_active`, teléfono y versión/fecha de consentimiento |
| `public.roles` | **Documentado, pero no verificado** | Catálogo autorizado (`student`, `trainer`, `admin`) |
| `public.user_roles` | **Documentado, pero no verificado** | Relación usuario-rol autorizada del lado servidor |
| `public.training_goals` | **Documentado, pero no verificado** | Catálogo dinámico de objetivos para Pregunta 1 |
| `public.student_surveys` | **Documentado, pero no verificado** | Estado de encuesta completada y registro inicial |
| `public.physical_records` | **Documentado, pero no verificado** | Registro corporal inicial calculado/validado en servidor |
| `public.gym_settings` | **Documentado, pero no verificado** | Límite dinámico de días disponibles (`max_weekly_schedules`) |
| RPC `submit_initial_survey` | **Documentado, pero no verificado** | Persistencia atómica e idempotente de encuesta inicial |
| Trigger / RPC de aprovisionamiento primer acceso | **Acceso no disponible** | Creación idempotente de perfil al primer login Microsoft |
| Políticas RLS | **Acceso no disponible** | Restricción de lectura y edición exclusiva de campos autorizados |

## 2. Contrato de Parámetros por Ambiente

Definidos en `.env.example` (valores ficticios únicamente) e inyectados mediante `--dart-define`:

- `SUPABASE_URL`
- `SUPABASE_PUBLISHABLE_KEY`
- `AUTH_REDIRECT_URI` (opcional; por defecto usa `co.edu.uts.powerzone.app.dev://login-callback` en DEV y `co.edu.uts.powerzone.app://login-callback` en PROD).

Nunca se incluyen `service_role`, secretos de PostgreSQL ni `Microsoft Client Secret`.

## 3. Propuesta de Requerimientos Backend para Bloque 02-B

Para pasar del estado `Integración institucional pendiente` al Bloque 02-B real se requiere confirmar en Supabase:

1. Existencia de trigger idempotente `on auth.users` o RPC autorizado para aprovisionamiento inicial en `public.profiles` sin duplicar registros en reingresos.
2. Políticas RLS en `public.profiles` que impidan al estudiante actualizar `id`, `email`, `full_name`, `document_number`, `is_active`, roles o permisos desde PostgREST, permitiendo solo el campo autorizado (`phone`) y el registro controlado de consentimiento.
3. Confirmación del contrato de `public.training_goals`, `public.student_surveys` y la función `submit_initial_survey` (incluyendo recálculo de IMC en servidor y manejo idempotente de doble envío).
