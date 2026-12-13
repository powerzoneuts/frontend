/// Ambientes de ejecucion soportados en la Fase 00.
enum AppEnvironment {
  dev,
  prod;

  bool get isDev => this == AppEnvironment.dev;
  bool get isProd => this == AppEnvironment.prod;

  String get code => switch (this) {
    AppEnvironment.dev => 'DEV',
    AppEnvironment.prod => 'PROD',
  };
}
