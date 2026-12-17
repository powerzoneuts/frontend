import 'package:uts_powerzone/app/bootstrap.dart';
import 'package:uts_powerzone/core/config/app_config.dart';

/// Punto de entrada exclusivo de desarrollo para recorrer el flujo completo con
/// una sesion demostrativa de estudiante ficticio (sin acceso al backend).
Future<void> main() async {
  await bootstrap(AppConfig.devDemo());
}
