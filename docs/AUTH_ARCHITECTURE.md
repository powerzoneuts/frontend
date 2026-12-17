# Arquitectura de Autenticación y Autorización — UTS POWER ZONE (Fase 02)

## 1. Decisión arquitectónica exclusiva

El único proveedor de autenticación institucional de **UTS POWER ZONE** es **Microsoft Entra ID** integrado a través de **Supabase Auth** (`OAuthProvider.azure` con flujo **PKCE** y alcance mínimo `email`).

No se implementa ni se implementará:

- Registro o inicio de sesión mediante correo y contraseña local.
- Recuperación o cambio de contraseña desde Flutter ni mediante correos de Supabase.
- Proveedores sociales externos (Google, Apple, Facebook), magic links ni acceso anónimo.
- Inferencia o asignación de roles desde el cliente Flutter ni uso de `user_metadata` como fuente de autorización.

## 2. Capas Clean Architecture + Feature-First + MVVM

- `lib/core/config/supabase_config.dart`: lectura externa `--dart-define` (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `AUTH_REDIRECT_URI`), separada para `DEV` y `PROD`.
- `lib/core/security/secure_storage_service.dart` & `supabase_secure_storage.dart`: almacenamiento cifrado para sesión Supabase (`SecureSupabaseLocalStorage`) y verificadores PKCE (`SecureGotrueAsyncStorage`) mediante `flutter_secure_storage` (`AndroidOptions(resetOnError: true)`), evitando `SharedPreferences`.
- `lib/features/auth/domain/`:
  - Entidades puras: `UserRole`, `AuthUser`, `AuthSession`, `AuthFailure`, `AuthState` (`AuthStatus` con 17 estados explícitos).
  - Contrato: `AuthRepository`.
  - Casos de uso: `SignInWithMicrosoftUseCase`, `VerifySessionAndAuthorizationUseCase`, `SignOutUseCase`.
- `lib/features/auth/data/`:
  - `SupabaseProfileMapper`: mapeo seguro de filas de perfil.
  - `SupabaseAuthDatasource` y `SupabaseAuthRepository`: adaptador oficial sobre `supabase_flutter`.
  - `DevSimulatedAuthRepository`: simulador explícito de 12 escenarios disponible únicamente cuando `AppConfig.enableDevAuthSimulation == true` (deshabilitado e inalcanzable en `PROD`).
- `lib/features/auth/presentation/`:
  - `auth_providers.dart`: inyección segura según ambiente (`DEV` vs `PROD`).
  - `AuthController`: máquina de estados Riverpod sin llamadas simultáneas duplicadas.
  - Pantallas adaptadas: A02 (`LoginScreen`), A03 (`FirstAccessInfoScreen`), A04 (`AccessHelpScreen`), `AuthStatusScreen`, y `DevAuthSimulationPanel` (solo `DEV`).

## 3. Estrategia Fail-Closed de Verificación

Cada arranque, retorno OAuth o restauración de sesión ejecuta en secuencia:

1. Validar configuración (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `AUTH_REDIRECT_URI`).
2. Restaurar sesión y verificar expiración (`sessionExpired` si vencida).
3. Consultar perfil institucional (`public.profiles`). Si `isActive == false`, bloquear en `profileInactive`.
4. Consultar roles autorizados (`public.user_roles` -> `public.roles`).
   - Si ocurre un error de consulta/red -> `authorizationError` (`RoleLookupFailure` o `NetworkAuthFailure`), **nunca** se interpreta como lista vacía ni se conserva caché previa.
   - Si la lista de roles es vacía -> `noRoleAssigned` (acceso bloqueado, no se infiere rol por dominio).
5. Comprobar consentimiento vigente -> `consentPending` si falta aceptación.
6. Comprobar encuesta inicial **solo si el rol activo es `UserRole.student`** -> `onboardingPending` si está pendiente.
7. Únicamente tras superar todas las validaciones se alcanza `AuthStatus.authorized` con `hasVerifiedAccess == true`.

## 4. Protección de Rutas (GoRouter)

`resolveAppRedirect` integra `AuthController` con `GoRouter` mediante un `ChangeNotifier` reactivo (`_AuthRouterRefreshNotifier`):

- Bloquea `/onboarding/*`, `/home-preview`, `/access-pending`, `/session-expired` y `/auth/status` cuando no hay sesión verificada.
- Redirige a `/onboarding/consent` si falta autorización expresa de datos.
- Impide saltar `/onboarding/profile` o `/onboarding/survey` (en estudiantes) hacia `/home-preview`.
- En `PROD`, `/design-preview` se excluye del árbol de rutas y la simulación `DEV` no se instancia.
