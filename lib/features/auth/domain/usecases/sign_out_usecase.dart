import 'package:uts_powerzone/features/auth/domain/repositories/auth_repository.dart';

/// Caso de uso para cerrar sesion y limpiar estado autorizado local.
class SignOutUseCase {
  const SignOutUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.signOut();
}
