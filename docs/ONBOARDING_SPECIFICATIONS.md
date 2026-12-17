# Especificación de Onboarding, Consentimiento y Encuesta Inicial (Fase 02)

## 1. Flujo Progresivo de Onboarding

1. **Verificación de identidad y roles (`AuthController`)**:
   - Solo usuarios autenticados y activos con al menos un rol en `public.user_roles` avanzan al onboarding.
2. **Consentimiento de tratamiento de datos (`/onboarding/consent`)**:
   - Presenta la finalidad institucional, versión del documento e información sobre datos personales y físicos.
   - Casilla de aceptación **no premarcada** (`consentChecked == false`).
   - El botón de rechazo abre diálogo de confirmación y permite cerrar sesión (`signOut`).
   - En `SupabaseOnboardingRepository` (modo real sin política oficial aprobada `isOfficialApproved == false`), la aceptación real permanece bloqueada hasta aprobación legal institucional y soporte backend.
3. **Revisión de perfil institucional (`/onboarding/profile`)**:
   - Campos de **solo lectura**: nombre completo, correo institucional, documento institucional (si existe), rol verificado y estado del perfil.
   - **Único campo editable**: teléfono de contacto (validado entre 7 y 15 dígitos).
   - Para roles no estudiantiles (`trainer`, `admin`), el flujo evita exigir automáticamente la encuesta de estudiante y permite continuar hacia el destino autorizado tras verificar perfil y consentimiento.
4. **Encuesta inicial del estudiante (`/onboarding/survey`) — Máximo 5 preguntas**:
   - Paso 1: Objetivo principal (`TrainingGoalOption`, preparado para cargarse desde `training_goals` activos).
   - Paso 2: Condición física actual (`Sedentario / Principiante`, `Moderado / Intermedio`, `Activo / Regular`).
   - Paso 3: Tipo de entrenamiento preferido (`Musculación y fuerza`, `Entrenamiento funcional`, `Cardio y resistencia`, `Mixto / General`).
   - Paso 4: Medidas corporales — Peso (35 a 250 kg) y Estatura en centímetros en interfaz (120 a 230 cm, convertida a 1,20–2,30 m al serializar al backend). Acepta coma o punto decimal con hasta 2 decimales y muestra referencia orientativa no clínica de IMC.
   - Paso 5: Disponibilidad semanal (1 hasta `maxWeeklySchedules`, con respaldo seguro por defecto de 3).
   - Permite retroceder conservando las respuestas en memoria y prohíbe omitir o enviar sin completar los 5 pasos.
5. **Confirmación y destino provisional protegido (`/onboarding/complete` -> `/home-preview`)**:
   - Verifica el acceso protegido y el cierre de sesión seguro; el dashboard definitivo corresponde a la Fase 03.
