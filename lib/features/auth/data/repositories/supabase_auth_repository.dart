import 'package:uts_powerzone/features/auth/data/datasources/supabase_auth_datasource.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_session.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/domain/entities/user_role.dart';
import 'package:uts_powerzone/features/auth/domain/repositories/auth_repository.dart';

/// Repositorio real de autenticacion respaldado por Supabase Auth y PostgreSQL.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._datasource);

  final SupabaseAuthDatasource _datasource;

  @override
  bool get isConfigured => _datasource.isConfigured;

  @override
  bool get isSimulated => false;

  @override
  String? get simulationLabel => null;

  @override
  Stream<AuthEvent> watchAuthEvents() => _datasource.watchAuthEvents();

  @override
  Future<AuthSession?> restoreSession() async => _datasource.currentSession();

  @override
  Future<void> signInWithMicrosoft() => _datasource.signInWithMicrosoft();

  @override
  Future<AuthUser?> fetchInstitutionalProfile(String userId) =>
      _datasource.fetchInstitutionalProfile(userId);

  @override
  Future<List<UserRole>> fetchAuthorizedRoles(String userId) =>
      _datasource.fetchAuthorizedRoles(userId);

  @override
  Future<bool> hasAcceptedConsent(String userId) =>
      _datasource.hasAcceptedConsent(userId);

  @override
  Future<bool> hasCompletedInitialSurvey(String userId) =>
      _datasource.hasCompletedInitialSurvey(userId);

  @override
  Future<void> signOut() => _datasource.signOut();
}
