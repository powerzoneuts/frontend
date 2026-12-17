# Guía de Configuración Pendiente — Microsoft Entra ID (Bloque 02-B)

> **Estado:** Pendiente de ejecución administrativa por parte de Sistemas UTS y el responsable de Supabase. Este documento no representa una configuración aplicada ni contiene credenciales reales.

## 1. Decisiones de Identidad Institucional

- Proveedor único: **Microsoft Entra ID** (cuentas organizacionales UTS).
- Dominios institucionales previstos (sujetos a confirmación oficial):
  - Estudiantes: `@correo.uts.edu.co`
  - Personal institucional: `@uts.edu.co`
- Alcance OAuth mínimo requerido desde Flutter: `email` (no solicitar permisos de Graph para contactos, calendario, correo ni archivos).
- Administración de contraseñas y recuperación: exclusiva de Microsoft 365 UTS; PowerZone nunca solicita ni almacena contraseñas.

## 2. Pasos requeridos en Microsoft Entra ID (Azure Portal)

1. Registrar una aplicación en el **Tenant institucional de las Unidades Tecnológicas de Santander** bajo *Single tenant (Accounts in this organizational directory only)*.
2. Copiar el **Directory (tenant) ID** y el **Application (client) ID**.
3. Generar un **Client Secret** y custodiarlo exclusivamente en el entorno seguro del servidor / panel de Supabase (nunca en código Flutter ni en Git).
4. Registrar la **Redirect URI** entregada por Supabase Auth (`https://<PROJECT_REF>.supabase.co/auth/v1/callback`).
5. Configurar emisión de claims de correo verificados (incluyendo `email` y validación de `xms_edov` cuando aplique según la guía oficial de Supabase Auth Azure).

## 3. Pasos requeridos en Supabase Auth

1. Habilitar el proveedor **Azure (Microsoft)** en *Authentication -> Providers*.
2. Ingresar `Client ID`, `Client Secret` y `Azure Tenant URL` (`https://login.microsoftonline.com/<TENANT_ID>/v2.0`).
3. Deshabilitar proveedores o flujos incompatibles con la decisión aprobada (email/password, signups anónimos, magic links si no están autorizados).
4. Registrar las URLs de retorno permitidas en **Redirect URLs** diferenciando ambientes:
   - DEV provisional: `co.edu.uts.powerzone.app.dev://login-callback`
   - PROD provisional: `co.edu.uts.powerzone.app://login-callback`
   - Recomendación futura previa a publicación: migrar a **Android App Links HTTPS** sobre dominio institucional verificado con `assetlinks.json`.

## 4. Criterios de Validación de Bloque 02-B

- Confirmar rechazo de cuentas personales Microsoft (`@outlook.com`, `@hotmail.com`) y cuentas de tenants externos.
- Verificar rechazo o estado `Acceso pendiente de habilitación` para cuentas institucionales válidas sin registro activo en `public.user_roles`.
- Probar callback con la app abierta, cerrada y cancelación del flujo OAuth en Android físico/emulador.
