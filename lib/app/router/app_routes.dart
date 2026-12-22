/// Identificadores de rutas de UTS POWER ZONE.
abstract final class AppRoutes {
  static const String designPreview = '/design-preview';

  static const String login = '/auth/login';
  static const String firstAccess = '/auth/first-access';
  static const String authHelp = '/auth/help';
  static const String authStatus = '/auth/status';
  static const String loginCallback = '/login-callback';

  static const String onboardingConsent = '/onboarding/consent';
  static const String onboardingProfile = '/onboarding/profile';
  static const String onboardingSurvey = '/onboarding/survey';
  static const String onboardingComplete = '/onboarding/complete';

  static const String accessPending = '/access-pending';
  static const String sessionExpired = '/session-expired';

  // Destinos permanentes de la navegacion principal (Fase 03+).
  static const String home = '/home';
  static const String access = '/access';
  static const String accessScanner = '/access/scanner';
  static const String schedules = '/schedules';
  static const String notices = '/notices';
  static const String profile = '/profile';
  static const String notificationPreferences = '/profile/notifications';
  static const String routines = '/routines';
  static const String progress = '/progress';
}
