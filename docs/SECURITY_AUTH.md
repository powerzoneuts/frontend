# Seguridad de Autenticación y Sesión — UTS POWER ZONE (Fase 02)

## 1. Controles Implementados en Flutter

- **Almacenamiento seguro de sesión y PKCE**:
  - `SecureSupabaseLocalStorage` y `SecureGotrueAsyncStorage` delegan en `flutter_secure_storage` (`AndroidOptions(resetOnError: true)`), con claves separadas por ambiente (`pz_dev_*` y `pz_prod_*`).
  - Se prohíbe almacenar sesiones o tokens en `SharedPreferences` (que permanece exclusivamente para la preferencia visual de apariencia sin datos personales).
- **Ausencia de secretos en cliente**:
  - No se almacenan contraseñas, `service_role`, claves administrativas ni `Microsoft Client Secret`.
  - Los logs de callback y tokens están suprimidos en los adaptadores de autenticación.
- **Control de acceso fail-closed**:
  - Ninguna pantalla operativa o de onboarding confía solo en la apertura del navegador o en caché local sin verificación del servidor.
  - Fallos en la consulta de roles (`RoleLookupFailure`) o listas vacías (`noRoleAssigned`) deniegan el acceso sin otorgar rol por defecto.
- **Aislamiento de simulación DEV**:
  - `AppConfig.prod()` fija `enableDevAuthSimulation = false`.
  - `devSimulatedAuthRepositoryProvider` y `DevAuthSimulationPanel` verifican ese flag y retornan `null` / widget vacío en `PROD`.
- **Protección de datos corporales**:
  - El borrador de medidas de la encuesta (`weightKg`, `heightCm`) se mantiene únicamente en memoria durante la sesión activa y se limpia al cerrar sesión (`resetSessionDraft()`).

## 2. Riesgos y Controles Pendientes de Bloque 02-B

- **Esquema personalizado provisional vs App Links HTTPS**: actualmente se configuran los esquemas personalizados provisionales `co.edu.uts.powerzone.app.dev://login-callback` y `co.edu.uts.powerzone.app://login-callback` junto con flujo PKCE. Antes de salida a producción se recomienda migrar a App Links HTTPS verificados mediante dominio institucional y `assetlinks.json`.
- **Reconciliación RLS y recálculo de IMC**: las restricciones de edición del perfil (`phone` únicamente) y el cálculo/almacenamiento oficial de medidas físicas y consentimiento deben respaldarse obligatoriamente con políticas RLS y RPC en Supabase.
