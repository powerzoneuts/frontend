import 'package:flutter_test/flutter_test.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_environment.dart';
import 'package:uts_powerzone/core/constants/app_constants.dart';

void main() {
  group('Configuracion de ambientes dev y prod', () {
    test(
      'dev habilita indicador visual, catalogo y sufijo .dev provisional',
      () {
        final AppConfig dev = AppConfig.dev();

        expect(dev.environment, AppEnvironment.dev);
        expect(dev.environment.isDev, isTrue);
        expect(dev.environment.isProd, isFalse);
        expect(dev.showDevBanner, isTrue);
        expect(dev.enableDesignPreview, isTrue);
        expect(dev.provisionalApplicationId, endsWith('.dev'));
        expect(dev.localeCode, 'es_CO');
        expect(dev.functionalTimeZone, AppConstants.functionalTimeZone);
      },
    );

    test('prod deshabilita banner y catalogo y usa id base provisional', () {
      final AppConfig prod = AppConfig.prod();

      expect(prod.environment, AppEnvironment.prod);
      expect(prod.environment.isProd, isTrue);
      expect(prod.environment.isDev, isFalse);
      expect(prod.showDevBanner, isFalse);
      expect(prod.enableDesignPreview, isFalse);
      expect(prod.provisionalApplicationId, 'co.edu.uts.powerzone.app');
      expect(prod.appTitle, AppConstants.appVisibleName);
    });
  });
}
