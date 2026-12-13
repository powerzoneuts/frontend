# Especificaciones de Pantallas (Referencia UX/UI Hatchable)

> **Importante:** Las veinte pantallas listadas en este documento provienen del prototipo oficial en Hatchable (`proj_i9Rh6GBBA83J`, v15) y constituyen **referencias UX/UI para fases futuras**. Ninguna de estas pantallas funcionales ha sido implementada durante las Fases 00 y 01. En Fase 01 únicamente existen `/welcome` y el catálogo interno de desarrollo `/design-preview` (*PowerZone Design System*, restringido en `PROD`).

---

## 1. Catálogo de pantallas originales de Hatchable

| ID | Pantalla | Rol principal | Prioridad | Módulo / Propósito UX/UI |
|---|---|---|---|---|
| `A01` | Bienvenida | Estudiante | P1 | Presentar identidad UTS POWER ZONE y dirigir a acceso |
| `A02` | Inicio de sesión | Estudiante / Entrenador autorizado | P0 | Autenticar al usuario |
| `A03` | Registro | Estudiante | P1 | Flujo ilustrativo de creación de cuenta en prototipo |
| `A04` | Recuperación de acceso | Usuario | P1 | Recuperar acceso sin filtrar existencia de cuentas |
| `S01` | Inicio del estudiante | Estudiante | P0 | Acceso rápido a QR, próxima reserva, novedades y rutinas |
| `S02` | Acceso con QR dinámico | Estudiante | P0 | Presentar QR vigente sobre fondo blanco opaco de alto contraste |
| `S03` | Comprobación de ubicación | Estudiante | P0 | Solicitar permiso y comunicar estado real de geolocalización |
| `S04` | Resultado de acceso | Estudiante | P0 | Comunicar acceso autorizado o rechazado con motivo claro |
| `S05` | Horarios disponibles | Estudiante | P1 | Consultar sesiones por fecha y cupos disponibles |
| `S06` | Detalle y reserva | Estudiante | P1 | Revisar capacidad máxima, ocupación estimada, reservas confirmadas y confirmar solicitud |
| `S07` | Mis reservas | Estudiante | P1 | Consultar próximas reservas, historial y cancelación según reglas |
| `S08` | Rutinas | Estudiante | P1 | Consultar rutinas asignadas o de demostración |
| `S09` | Detalle de ejercicio | Estudiante | P1 | Visualizar instrucciones, series y repeticiones |
| `S10` | Mi progreso | Estudiante | P1 | Mostrar registros de entrenamiento no clínicos |
| `S11` | Comunicados y notificaciones | Estudiante | P1 | Consultar avisos del gimnasio con filtro Todos / No leídos |
| `S12` | Perfil y privacidad | Estudiante | P1 | Consultar datos de cuenta, permisos de ubicación y privacidad |
| `T01` | Panel del entrenador | Entrenador autorizado | P0 | Entrada diferenciada por rol autorizado |
| `T02` | Publicar comunicado | Entrenador autorizado | P1 | Redactar, previsualizar y publicar comunicado |
| `T03` | Asistencia del grupo | Entrenador autorizado | P1 | Consultar asistencia del grupo (propuesta pendiente de validar reglas) |
| `E01` | Estados alternativos | Todos | P2 | Carga, sin conexión, permisos denegados, QR vencido/inválido, aforo lleno, vacío y error de servidor |

---

## 2. Navegación principal futura del estudiante

Implementada en Fase 01 como componente reutilizable `PzFloatingBottomNav` (con selección simulada únicamente dentro del catálogo de diseño; su integración funcional corresponde a la Fase 03):

1. **Inicio** (`S01`)
2. **Acceso** (`S02` / `S03` / `S04`)
3. **Horarios** (`S05` / `S06` / `S07`)
4. **Avisos** (`S11`)
5. **Perfil** (`S12`)

---

## 3. Reconciliación obligatoria entre Hatchable y requisitos técnicos

1. **Autenticación institucional exclusiva (Microsoft Entra ID + Supabase Auth):**
   - Hatchable incluye pantallas simuladas de correo/contraseña (`A02`), registro independiente (`A03`) y recuperación de contraseña (`A04`).
   - Por decisión técnica obligatoria, el registro e inicio de sesión reales se harán **exclusivamente mediante Microsoft Entra ID y Supabase Auth** (`@correo.uts.edu.co` para estudiantes, `@uts.edu.co` para personal), validando tenant institucional y reglas autorizadas del backend.
   - En la **Fase 02** las pantallas `A02`, `A03` y `A04` deberán adaptarse conservando la identidad visual de Hatchable, **sustituyendo los formularios de contraseña, registro independiente y recuperación propia por el acceso institucional Microsoft** (para lo cual en Fase 01 se preparó únicamente el botón visual genérico `PzExternalAuthButton`, sin conexión).
   - El primer acceso podrá activar el onboarding correspondiente al rol; accesos posteriores restaurarán la sesión válida.
   - La configuración y credenciales institucionales de Microsoft Entra ID permanecen pendientes de verificación con Sistemas UTS.
2. **Obtención segura de roles:**
   - Los roles (`Estudiante`, `Entrenador`, `Administrador`) deberán obtenerse exclusivamente desde `public.user_roles` (relacionados con `public.profiles` y `public.roles`), **nunca** desde `user_metadata` ni selección manual en Flutter.
3. **Encuesta inicial de entrenamiento:**
   - Deberá diseñarse en la Fase 02 con los componentes del Design System (`PzTextField`, `PzSegmentedControl`, `PzDropdownField`, etc.).
4. **Dashboard administrativo web (Administrador):**
   - Corresponde a la **Fase 08** y reutilizará la identidad cromática y tipográfica de UTS POWER ZONE adaptada a web.
