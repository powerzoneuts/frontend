import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:uts_powerzone/core/config/supabase_config.dart';
import 'package:uts_powerzone/features/auth/data/models/supabase_profile_dto.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_failure.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_session.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/domain/entities/user_role.dart';
import 'package:uts_powerzone/features/auth/domain/repositories/auth_repository.dart';

/// Adaptador oficial de Supabase Auth + PostgREST para Microsoft Entra ID.
///
/// Utiliza `OAuthProvider.azure` con flujo PKCE y alcance minimo `email`.
/// No imprime URLs de callback, codigos ni tokens en consola.
class SupabaseAuthDatasource {
  SupabaseAuthDatasource({required this.config, this.client});

  final SupabaseConfig config;
  final sb.SupabaseClient? client;

  bool get isConfigured => config.isConfigured && client != null;

  Stream<AuthEvent> watchAuthEvents() {
    final sb.SupabaseClient? sbClient = client;
    if (sbClient == null) {
      return const Stream<AuthEvent>.empty();
    }

    return sbClient.auth.onAuthStateChange.map((sb.AuthState state) {
      final AuthEventKind kind = switch (state.event) {
        sb.AuthChangeEvent.initialSession => AuthEventKind.initialSession,
        sb.AuthChangeEvent.signedIn => AuthEventKind.signedIn,
        sb.AuthChangeEvent.tokenRefreshed => AuthEventKind.tokenRefreshed,
        sb.AuthChangeEvent.signedOut => AuthEventKind.signedOut,
        sb.AuthChangeEvent.userUpdated => AuthEventKind.userUpdated,
        _ => AuthEventKind.userUpdated,
      };
      return AuthEvent(kind: kind, session: _mapSession(state.session));
    });
  }

  AuthSession? currentSession() {
    final sb.SupabaseClient? sbClient = client;
    if (sbClient == null) return null;
    return _mapSession(sbClient.auth.currentSession);
  }

  Future<void> signInWithMicrosoft() async {
    final sb.SupabaseClient? sbClient = client;
    if (sbClient == null || !config.isConfigured) {
      throw const ConfigMissingFailure();
    }

    try {
      // `signInWithOAuth` retorna false si falla la apertura del navegador;
      // nunca significa cancelacion ni exito de autenticacion.
      final bool launched = await sbClient.auth.signInWithOAuth(
        sb.OAuthProvider.azure,
        redirectTo: config.authRedirectUri,
        scopes: 'email',
        authScreenLaunchMode: sb.LaunchMode.externalApplication,
      );
      if (!launched) {
        throw const BrowserLaunchFailure();
      }
    } on AuthFailure {
      rethrow;
    } on SocketException {
      throw const NetworkAuthFailure();
    } on sb.AuthException catch (error) {
      throw _mapAuthException(error);
    } catch (_) {
      throw const BrowserLaunchFailure();
    }
  }

  Future<AuthUser?> fetchInstitutionalProfile(String userId) async {
    final sb.SupabaseClient? sbClient = client;
    if (sbClient == null) throw const ConfigMissingFailure();

    try {
      final Map<String, dynamic>? row = await sbClient
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (row == null) return null;
      return SupabaseProfileMapper.fromMap(row);
    } on SocketException {
      throw const NetworkAuthFailure();
    } on sb.PostgrestException {
      throw const UnknownAuthFailure(
        message: 'No pudimos consultar tu perfil institucional.',
      );
    } catch (_) {
      throw const NetworkAuthFailure();
    }
  }

  Future<List<UserRole>> fetchAuthorizedRoles(String userId) async {
    final sb.SupabaseClient? sbClient = client;
    if (sbClient == null) throw const ConfigMissingFailure();

    try {
      final List<dynamic> rows = await sbClient
          .from('user_roles')
          .select('roles(code, name)')
          .eq('user_id', userId);

      final List<UserRole> roles = <UserRole>[];
      for (final dynamic item in rows) {
        if (item is! Map<String, dynamic>) continue;
        final Object? roleObj = item['roles'];
        if (roleObj is Map<String, dynamic>) {
          final UserRole? parsed =
              UserRole.fromBackendCode(roleObj['code']?.toString()) ??
              UserRole.fromBackendCode(roleObj['name']?.toString());
          if (parsed != null && !roles.contains(parsed)) {
            roles.add(parsed);
          }
        }
      }
      return roles;
    } on SocketException {
      throw const NetworkAuthFailure();
    } on sb.PostgrestException {
      // Estrategia fail-closed: fallo en consulta de roles != lista vacia.
      throw const RoleLookupFailure();
    } catch (_) {
      throw const RoleLookupFailure();
    }
  }

  Future<bool> hasAcceptedConsent(String userId) async {
    final sb.SupabaseClient? sbClient = client;
    if (sbClient == null) throw const ConfigMissingFailure();

    try {
      final Map<String, dynamic>? row = await sbClient
          .from('profiles')
          .select('data_consent_accepted_at')
          .eq('id', userId)
          .maybeSingle();
      if (row == null) return false;
      return row['data_consent_accepted_at'] != null;
    } on sb.PostgrestException {
      throw const UnknownAuthFailure(
        message: 'No pudimos verificar el estado de consentimiento.',
      );
    }
  }

  Future<bool> hasCompletedInitialSurvey(String userId) async {
    final sb.SupabaseClient? sbClient = client;
    if (sbClient == null) throw const ConfigMissingFailure();

    try {
      final Map<String, dynamic>? row = await sbClient
          .from('student_surveys')
          .select('completed_at')
          .eq('profile_id', userId)
          .maybeSingle();
      if (row == null) return false;
      return row['completed_at'] != null;
    } on sb.PostgrestException {
      throw const UnknownAuthFailure(
        message: 'No pudimos verificar el estado de la encuesta inicial.',
      );
    }
  }

  Future<void> signOut() async {
    final sb.SupabaseClient? sbClient = client;
    if (sbClient == null) return;
    try {
      await sbClient.auth.signOut();
    } catch (_) {
      // Limpia sesion local aunque falle la notificacion remota.
    }
  }

  AuthSession? _mapSession(sb.Session? session) {
    if (session == null) return null;
    final int? expiresAtSec = session.expiresAt;
    return AuthSession(
      userId: session.user.id,
      email: session.user.email ?? '',
      expiresAt: expiresAtSec == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(expiresAtSec * 1000),
    );
  }

  AuthFailure _mapAuthException(sb.AuthException error) {
    final String lower = error.message.toLowerCase();
    if (lower.contains('network') || lower.contains('socket')) {
      return const NetworkAuthFailure();
    }
    if (lower.contains('cancel') || lower.contains('access_denied')) {
      return const OAuthCancelledFailure();
    }
    if (lower.contains('expired')) {
      return const SessionExpiredFailure();
    }
    if (lower.contains('domain') || lower.contains('tenant')) {
      return const InstitutionalDomainFailure();
    }
    return const UnauthorizedAccountFailure();
  }
}
