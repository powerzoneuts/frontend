import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uts_powerzone/core/config/app_environment.dart';
import 'package:uts_powerzone/core/security/secure_storage_service.dart';

/// Persistencia segura de sesion Supabase usando `FlutterSecureStorage`
/// en reemplazo de `SharedPreferencesLocalStorage`.
class SecureSupabaseLocalStorage extends LocalStorage {
  SecureSupabaseLocalStorage({
    required this.storage,
    required AppEnvironment environment,
  }) : _sessionKey = 'pz_${environment.code.toLowerCase()}_sb_session';

  final SecureStorageService storage;
  final String _sessionKey;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() async {
    try {
      final String? token = await storage.read(_sessionKey);
      return token != null && token.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<String?> accessToken() async {
    try {
      return await storage.read(_sessionKey);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> persistSession(String persistSessionString) {
    return storage.write(_sessionKey, persistSessionString);
  }

  @override
  Future<void> removePersistedSession() {
    return storage.delete(_sessionKey);
  }
}

/// Almacenamiento seguro del code verifier PKCE para OAuth en reemplazo
/// de `SharedPreferencesGotrueAsyncStorage`.
class SecureGotrueAsyncStorage extends GotrueAsyncStorage {
  SecureGotrueAsyncStorage({
    required this.storage,
    required AppEnvironment environment,
  }) : _prefix = 'pz_${environment.code.toLowerCase()}_pkce_';

  final SecureStorageService storage;
  final String _prefix;

  @override
  Future<String?> getItem({required String key}) async {
    try {
      return await storage.read('$_prefix$key');
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> removeItem({required String key}) async {
    try {
      await storage.delete('$_prefix$key');
    } catch (_) {
      // Ignora fallos no criticos al limpiar verificadores temporales.
    }
  }

  @override
  Future<void> setItem({required String key, required String value}) {
    return storage.write('$_prefix$key', value);
  }
}
