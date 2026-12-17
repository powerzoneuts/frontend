import 'package:uts_powerzone/features/auth/domain/entities/auth_failure.dart';
import 'package:uts_powerzone/features/auth/domain/repositories/auth_repository.dart';

/// Caso de uso para iniciar autenticacion institucional con Microsoft Entra ID.
class SignInWithMicrosoftUseCase {
  const SignInWithMicrosoftUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call() async {
    if (!_repository.isConfigured) {
      throw const ConfigMissingFailure();
    }
    await _repository.signInWithMicrosoft();
  }
}
