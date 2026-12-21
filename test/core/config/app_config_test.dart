import 'package:flutter_test/flutter_test.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_environment.dart';
import 'package:uts_powerzone/core/constants/app_constants.dart';

void main() {
  group('Configuracion de ambientes dev, demo, catalogo y prod', () {
    test(
      'dev normal oculta banners tecnicos y abre en login institucional',
      () {
        final AppConfig dev = AppConfig.dev();

        expect(dev.environment, AppEnvironment.dev);
        expect(dev.environment.isDev, isTrue);
        expect(dev.environment.isProd, isFalse);
        expect(dev.showDevBanner, isFalse);
        expect(dev.demoMode, isFalse);
        expect(dev.enableDesignPreview, isTrue);
        expect(dev.initialRoute, AppRoutes.login);
        expect(dev.provisionalApplicationId, endsWith('.dev'));
        expect(dev.localeCode, 'es_CO');
        expect(dev.functionalTimeZone, AppConstants.functionalTimeZone);
      },
    );

    test(
      'devDemo y devDesignCatalog configuran entradas internas exclusivas DEV',
      () {
        final AppConfig demo = AppConfig.devDemo();
        final AppConfig catalog = AppConfig.devDesignCatalog();

        expect(demo.environment.isDev, isTrue);
        expect(demo.demoMode, isTrue);
        expect(demo.initialRoute, AppRoutes.login);
        expect(demo.enableDevAuthSimulation, isTrue);

        expect(catalog.environment.isDev, isTrue);
        expect(catalog.demoMode, isFalse);
        expect(catalog.initialRoute, AppRoutes.designPreview);
        expect(catalog.enableDesignPreview, isTrue);
      },
    );

    test(
      'prod deshabilita catalogo, banner y simulacion incluso ante overrides',
      () {
        final AppConfig prod = AppConfig.prod();

        expect(prod.environment, AppEnvironment.prod);
        expect(prod.environment.isProd, isTrue);
        expect(prod.environment.isDev, isFalse);
        expect(prod.showDevBanner, isFalse);
        expect(prod.enableDesignPreview, isFalse);
        expect(prod.enableDevAuthSimulation, isFalse);
        expect(prod.demoMode, isFalse);
        expect(prod.demoAccessScenarioCode, isEmpty);
        expect(prod.initialRoute, AppRoutes.login);
        expect(prod.provisionalApplicationId, 'co.edu.uts.powerzone.app');
        expect(prod.appTitle, AppConstants.appVisibleName);
      },
    );
  });
}
