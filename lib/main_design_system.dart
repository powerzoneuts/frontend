import 'package:uts_powerzone/app/bootstrap.dart';
import 'package:uts_powerzone/core/config/app_config.dart';

/// Punto de entrada exclusivo de desarrollo para inspeccionar el catalogo
/// interno PowerZone Design System de forma aislada del producto.
Future<void> main() async {
  await bootstrap(AppConfig.devDesignCatalog());
}
