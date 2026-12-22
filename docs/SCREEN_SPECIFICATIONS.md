# Especificaciones de Pantallas (Referencia UX/UI Hatchable)

> **Estado actual:** Estándar visual **Premium Fitness Liquid Glass v1.0** consolidado en [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md). **Login (`LoginScreen` `/auth/login`) aprobado visualmente**; **Dashboard principal `S01` (`/home`) aprobado provisionalmente** como base evolutiva; **Bloque 02-A, Fase 03 y `F04-A`–`F07-A` (`/access`, `/schedules`, `/routines`, `/progress`, `/notices`, `/profile`, `/profile/notifications`) implementadas en frontend**; **Bloque 02-B y `F04-B`–`F07-B` bloqueados** por integración backend real. Los módulos `T02`–`T03` y la Fase 08 permanecen pendientes.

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

## 2. Navegación principal permanente del estudiante

Integrada funcionalmente en **Fase 03** mediante `StatefulShellRoute.indexedStack` y `PzFloatingBottomNav`:

1. **Inicio** (`/home` — Dashboard `S01` definitivo con saludo, acceso al gimnasio, próxima reserva, rutinas/progreso, novedades, campana de avisos e icono compacto sol/luna)
2. **Acceso** (`/access` — implementado en `F04-A`: estado de disponibilidad, reserva vigente si existe, ubicación bajo demanda, pase QR de alto contraste sobre blanco sólido, vigencia/expiración/renovación, asistencia activa e historial paginado para estudiante; entrada al escáner `/access/scanner` para entrenador/administrador)
3. **Horarios** (`/schedules` — implementado en `F05-A`: segmentos `Disponibilidad` y `Mis reservas`, selector de fecha, estados completo/cerrado/vacío/fuera de plazo/error, confirmación de reserva, cancelación confirmada, modificación atómica segura y paginación; ver [RESERVATION_CONTRACTS.md](RESERVATION_CONTRACTS.md))
4. **Avisos** (`/notices` — implementado en `F07-A`: bandeja unificada con campana e insignia de `Inicio`, filtros `Todos` / `No leídos`, detalle con lista blanca `NoticeTargetRoute`, lectura confirmada por repositorio y paginación; ver [NOTIFICATION_PROFILE_CONTRACTS.md](NOTIFICATION_PROFILE_CONTRACTS.md))
5. **Perfil** (`/profile` y `/profile/notifications` — implementado en `F07-A`: datos institucionales de solo lectura, edición de teléfono validada según ambiente, preferencias por categoría separadas del permiso del dispositivo, apariencia completa + transparencia reducida, privacidad, ayuda y cierre de sesión seguro)

---

## 3. Reconciliación obligatoria entre Hatchable y requisitos técnicos

1. **Autenticación institucional exclusiva (Microsoft Entra ID + Supabase Auth):**
   - Hatchable incluye pantallas simuladas de correo/contraseña (`A02`), registro independiente (`A03`) y recuperación de contraseña (`A04`).
   - Por decisión técnica obligatoria, el registro e inicio de sesión reales se harán **exclusivamente mediante Microsoft Entra ID y Supabase Auth** (`@correo.uts.edu.co` para estudiantes, `@uts.edu.co` para personal), validando tenant institucional y reglas autorizadas del backend.
   - Implementado en **Fase 02**: `A01` definitiva (`WelcomeScreen`), `A02` adaptada (`LoginScreen` con `Continuar con Microsoft` mediante `PzExternalAuthButton`, sin campos de correo/contraseña ni *Recordarme*), `A03` adaptada (`FirstAccessInfoScreen` informativa que inicia el mismo flujo Microsoft) y `A04` adaptada (`AccessHelpScreen` orientada a soporte Microsoft 365 y Sistemas UTS, sin correos de recuperación desde Supabase).
   - El Bloque 02-B (credenciales reales Microsoft Entra ID + Supabase Auth) permanece pendiente de verificación con Sistemas UTS.
2. **Obtención segura de roles:**
   - Los roles (`Estudiante`, `Entrenador`, `Administrador`) deberán obtenerse exclusivamente desde `public.user_roles` (relacionados con `public.profiles` y `public.roles`), **nunca** desde `user_metadata` ni selección manual en Flutter.
3. **Encuesta inicial de entrenamiento:**
   - Implementada en **Fase 02** (`/onboarding/survey`) con 5 pasos guiados, validaciones colombianas de coma/punto y referencia IMC no diagnóstica, reutilizando los componentes de `design_system.dart`.
4. **Dashboard administrativo web (Administrador):**
   - Corresponde a la **Fase 08** y reutilizará la identidad cromática y tipográfica de UTS POWER ZONE adaptada a web.
