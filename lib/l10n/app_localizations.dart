import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('es', 'CO'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'UTS POWER ZONE'**
  String get appTitle;

  /// No description provided for @appSubtitleAcademic.
  ///
  /// In es, this message translates to:
  /// **'Prototipo académico UTS'**
  String get appSubtitleAcademic;

  /// No description provided for @envDevBadge.
  ///
  /// In es, this message translates to:
  /// **'DEV'**
  String get envDevBadge;

  /// No description provided for @envDevBanner.
  ///
  /// In es, this message translates to:
  /// **'Ambiente de desarrollo · Fase 00'**
  String get envDevBanner;

  /// No description provided for @envProdLabel.
  ///
  /// In es, this message translates to:
  /// **'Producción (provisional Fase 00)'**
  String get envProdLabel;

  /// No description provided for @welcomePhaseTag.
  ///
  /// In es, this message translates to:
  /// **'FASE 00 · FUNDAMENTOS FLUTTER'**
  String get welcomePhaseTag;

  /// No description provided for @welcomeProvisionalNotice.
  ///
  /// In es, this message translates to:
  /// **'Pantalla técnica provisional de verificación. No corresponde a la pantalla A01 definitiva ni conecta servicios reales.'**
  String get welcomeProvisionalNotice;

  /// No description provided for @welcomeHeadline.
  ///
  /// In es, this message translates to:
  /// **'Tu espacio para entrenar mejor'**
  String get welcomeHeadline;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Base modular y sistema visual Fresh Apple Liquid Glass para el gimnasio de las Unidades Tecnológicas de Santander.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomePrimaryCta.
  ///
  /// In es, this message translates to:
  /// **'Explorar demostración visual'**
  String get welcomePrimaryCta;

  /// No description provided for @welcomeSecondaryCta.
  ///
  /// In es, this message translates to:
  /// **'Ver estado de tema'**
  String get welcomeSecondaryCta;

  /// No description provided for @welcomeArchitectureSummary.
  ///
  /// In es, this message translates to:
  /// **'Clean Architecture · Feature-First · MVVM · Riverpod · GoRouter'**
  String get welcomeArchitectureSummary;

  /// No description provided for @welcomeProdCatalogNotice.
  ///
  /// In es, this message translates to:
  /// **'Modo producción provisional: el catálogo interno de diseño está deshabilitado en este ambiente.'**
  String get welcomeProdCatalogNotice;

  /// No description provided for @previewScreenTitle.
  ///
  /// In es, this message translates to:
  /// **'PowerZone Design System'**
  String get previewScreenTitle;

  /// No description provided for @previewTechnicalBannerTitle.
  ///
  /// In es, this message translates to:
  /// **'Herramienta interna de desarrollo · Fase 01'**
  String get previewTechnicalBannerTitle;

  /// No description provided for @previewTechnicalBannerBody.
  ///
  /// In es, this message translates to:
  /// **'Catálogo interactivo del sistema visual Fresh Apple Liquid Glass. Uso exclusivo de desarrollo y pruebas; no simula autenticación ni operaciones del gimnasio.'**
  String get previewTechnicalBannerBody;

  /// No description provided for @previewReduceTransparencyLabel.
  ///
  /// In es, this message translates to:
  /// **'Reducir transparencia'**
  String get previewReduceTransparencyLabel;

  /// No description provided for @previewReduceTransparencySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Sustituye el desenfoque Liquid Glass por superficies sólidas de alto contraste.'**
  String get previewReduceTransparencySubtitle;

  /// No description provided for @previewHighContrastGlassLabel.
  ///
  /// In es, this message translates to:
  /// **'Vidrio de alto contraste'**
  String get previewHighContrastGlassLabel;

  /// No description provided for @previewBackToWelcome.
  ///
  /// In es, this message translates to:
  /// **'Volver a bienvenida'**
  String get previewBackToWelcome;

  /// No description provided for @previewTestUnknownRoute.
  ///
  /// In es, this message translates to:
  /// **'Probar ruta desconocida'**
  String get previewTestUnknownRoute;

  /// No description provided for @themeSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Apariencia de la aplicación'**
  String get themeSectionTitle;

  /// No description provided for @themeSectionSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Adapta la interfaz al modo claro, oscuro o del sistema.'**
  String get themeSectionSubtitle;

  /// No description provided for @themeModeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeModeDark;

  /// No description provided for @paletteSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Paleta cromática del prototipo'**
  String get paletteSectionTitle;

  /// No description provided for @paletteSectionSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tokens visuales derivados de Hatchable (no certificados como manual institucional).'**
  String get paletteSectionSubtitle;

  /// No description provided for @tokenForest.
  ///
  /// In es, this message translates to:
  /// **'Verde bosque'**
  String get tokenForest;

  /// No description provided for @tokenForestSecondary.
  ///
  /// In es, this message translates to:
  /// **'Bosque secundario'**
  String get tokenForestSecondary;

  /// No description provided for @tokenWine.
  ///
  /// In es, this message translates to:
  /// **'Vino UTS'**
  String get tokenWine;

  /// No description provided for @tokenCream.
  ///
  /// In es, this message translates to:
  /// **'Crema'**
  String get tokenCream;

  /// No description provided for @tokenNight.
  ///
  /// In es, this message translates to:
  /// **'Azul noche'**
  String get tokenNight;

  /// No description provided for @tokenDigitalBlue.
  ///
  /// In es, this message translates to:
  /// **'Azul digital'**
  String get tokenDigitalBlue;

  /// No description provided for @tokenSmokeWhite.
  ///
  /// In es, this message translates to:
  /// **'Blanco humo'**
  String get tokenSmokeWhite;

  /// No description provided for @tokenSuccess.
  ///
  /// In es, this message translates to:
  /// **'Éxito'**
  String get tokenSuccess;

  /// No description provided for @tokenError.
  ///
  /// In es, this message translates to:
  /// **'Error'**
  String get tokenError;

  /// No description provided for @tokenInk.
  ///
  /// In es, this message translates to:
  /// **'Tinta'**
  String get tokenInk;

  /// No description provided for @tokenMuted.
  ///
  /// In es, this message translates to:
  /// **'Secundario'**
  String get tokenMuted;

  /// No description provided for @tokenBorder.
  ///
  /// In es, this message translates to:
  /// **'Borde'**
  String get tokenBorder;

  /// No description provided for @typographySectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Escala tipográfica'**
  String get typographySectionTitle;

  /// No description provided for @typographySectionSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Manrope para títulos e identidad; DM Sans para cuerpo, formularios y navegación.'**
  String get typographySectionSubtitle;

  /// No description provided for @typeSampleDisplay.
  ///
  /// In es, this message translates to:
  /// **'Título principal (30–32 sp)'**
  String get typeSampleDisplay;

  /// No description provided for @typeSampleHeadline.
  ///
  /// In es, this message translates to:
  /// **'Encabezado de sección (22–24 sp)'**
  String get typeSampleHeadline;

  /// No description provided for @typeSampleBody.
  ///
  /// In es, this message translates to:
  /// **'Texto normal legible con escalado del sistema (16 sp).'**
  String get typeSampleBody;

  /// No description provided for @typeSampleBodySecondary.
  ///
  /// In es, this message translates to:
  /// **'Texto secundario de apoyo para descripciones breves (14 sp).'**
  String get typeSampleBodySecondary;

  /// No description provided for @typeSampleMetadata.
  ///
  /// In es, this message translates to:
  /// **'Metadatos e indicadores auxiliares · America/Bogota · es_CO (13 sp)'**
  String get typeSampleMetadata;

  /// No description provided for @glassSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Fundamentos Liquid Glass'**
  String get glassSectionTitle;

  /// No description provided for @glassSectionSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Superficies translúcidas selectivas con desenfoque moderado, reflejo especular y borde luminoso.'**
  String get glassSectionSubtitle;

  /// No description provided for @glassSampleTitle.
  ///
  /// In es, this message translates to:
  /// **'Capa flotante de referencia'**
  String get glassSampleTitle;

  /// No description provided for @glassSampleDescription.
  ///
  /// In es, this message translates to:
  /// **'Los efectos translúcidos se reservan para barras o superficies contextuales, nunca detrás de texto crítico ni códigos QR.'**
  String get glassSampleDescription;

  /// No description provided for @componentsSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Componentes reutilizables base'**
  String get componentsSectionTitle;

  /// No description provided for @componentsSectionSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Botones, superficies sólidas, carga, error y estados accesibles.'**
  String get componentsSectionSubtitle;

  /// No description provided for @componentPrimaryAction.
  ///
  /// In es, this message translates to:
  /// **'Acción principal'**
  String get componentPrimaryAction;

  /// No description provided for @componentPrimaryLoading.
  ///
  /// In es, this message translates to:
  /// **'Simular carga'**
  String get componentPrimaryLoading;

  /// No description provided for @componentSecondaryAction.
  ///
  /// In es, this message translates to:
  /// **'Acción secundaria'**
  String get componentSecondaryAction;

  /// No description provided for @componentDisabledAction.
  ///
  /// In es, this message translates to:
  /// **'Acción deshabilitada'**
  String get componentDisabledAction;

  /// No description provided for @componentSuccessPill.
  ///
  /// In es, this message translates to:
  /// **'Estado confirmado'**
  String get componentSuccessPill;

  /// No description provided for @componentLoadingLabel.
  ///
  /// In es, this message translates to:
  /// **'Cargando información…'**
  String get componentLoadingLabel;

  /// No description provided for @componentErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No pudimos completar la solicitud'**
  String get componentErrorTitle;

  /// No description provided for @componentErrorDescription.
  ///
  /// In es, this message translates to:
  /// **'Estado de error de demostración con mensaje claro, icono y acción de recuperación.'**
  String get componentErrorDescription;

  /// No description provided for @componentRetryAction.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get componentRetryAction;

  /// No description provided for @environmentSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Configuración de ambiente'**
  String get environmentSectionTitle;

  /// No description provided for @environmentNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Ambiente activo'**
  String get environmentNameLabel;

  /// No description provided for @environmentAppIdLabel.
  ///
  /// In es, this message translates to:
  /// **'Identificador provisional'**
  String get environmentAppIdLabel;

  /// No description provided for @environmentLocaleLabel.
  ///
  /// In es, this message translates to:
  /// **'Configuración regional'**
  String get environmentLocaleLabel;

  /// No description provided for @unknownRouteTitle.
  ///
  /// In es, this message translates to:
  /// **'Ruta no encontrada'**
  String get unknownRouteTitle;

  /// No description provided for @unknownRouteMessage.
  ///
  /// In es, this message translates to:
  /// **'La sección solicitada no está disponible o no existe.'**
  String get unknownRouteMessage;

  /// No description provided for @unknownRouteAction.
  ///
  /// In es, this message translates to:
  /// **'Volver al inicio'**
  String get unknownRouteAction;

  /// No description provided for @backButtonSemantics.
  ///
  /// In es, this message translates to:
  /// **'Regresar'**
  String get backButtonSemantics;

  /// No description provided for @a01HeroDescription.
  ///
  /// In es, this message translates to:
  /// **'Acceso al gimnasio, horarios y comunicación institucional en un solo lugar.'**
  String get a01HeroDescription;

  /// No description provided for @a01PrimaryCta.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get a01PrimaryCta;

  /// No description provided for @a01InfoLink.
  ///
  /// In es, this message translates to:
  /// **'Privacidad y uso de datos'**
  String get a01InfoLink;

  /// No description provided for @a01InfoModalTitle.
  ///
  /// In es, this message translates to:
  /// **'Privacidad y acceso institucional'**
  String get a01InfoModalTitle;

  /// No description provided for @a01InfoModalBody.
  ///
  /// In es, this message translates to:
  /// **'UTS POWER ZONE utiliza exclusivamente cuentas institucionales de Microsoft Entra ID (@correo.uts.edu.co y @uts.edu.co). Tus datos se gestionan bajo los lineamientos de protección de datos personales de Colombia.'**
  String get a01InfoModalBody;

  /// No description provided for @a02Title.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido a PowerZone'**
  String get a02Title;

  /// No description provided for @a02Subtitle.
  ///
  /// In es, this message translates to:
  /// **'Accede con tu cuenta institucional de las Unidades Tecnológicas de Santander.'**
  String get a02Subtitle;

  /// No description provided for @a02ExclusiveNotice.
  ///
  /// In es, this message translates to:
  /// **'Acceso exclusivo institucional Microsoft Entra ID (@correo.uts.edu.co / @uts.edu.co).'**
  String get a02ExclusiveNotice;

  /// No description provided for @a02PrimaryCta.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Microsoft'**
  String get a02PrimaryCta;

  /// No description provided for @a02FirstAccessLink.
  ///
  /// In es, this message translates to:
  /// **'¿Primera vez en PowerZone?'**
  String get a02FirstAccessLink;

  /// No description provided for @a02HelpLink.
  ///
  /// In es, this message translates to:
  /// **'¿Necesitas ayuda para ingresar?'**
  String get a02HelpLink;

  /// No description provided for @a03Title.
  ///
  /// In es, this message translates to:
  /// **'Primer acceso institucional'**
  String get a03Title;

  /// No description provided for @a03Subtitle.
  ///
  /// In es, this message translates to:
  /// **'No necesitas crear una contraseña nueva. Tu ingreso se realiza con tu cuenta institucional Microsoft.'**
  String get a03Subtitle;

  /// No description provided for @a03EligibilityTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Quién puede ingresar?'**
  String get a03EligibilityTitle;

  /// No description provided for @a03EligibilityBody.
  ///
  /// In es, this message translates to:
  /// **'Estudiantes (@correo.uts.edu.co) y personal autorizado (@uts.edu.co) habilitados por las Unidades Tecnológicas de Santander.'**
  String get a03EligibilityBody;

  /// No description provided for @a03DataUsageTitle.
  ///
  /// In es, this message translates to:
  /// **'Información utilizada en el registro'**
  String get a03DataUsageTitle;

  /// No description provided for @a03DataUsageBody.
  ///
  /// In es, this message translates to:
  /// **'Utilizamos únicamente tu correo institucional, nombre completo, estado del perfil y los roles asignados en el servidor.'**
  String get a03DataUsageBody;

  /// No description provided for @a03OnboardingStepsTitle.
  ///
  /// In es, this message translates to:
  /// **'Qué ocurre después de iniciar sesión'**
  String get a03OnboardingStepsTitle;

  /// No description provided for @a03OnboardingStepsBody.
  ///
  /// In es, this message translates to:
  /// **'Revisarás y aceptarás el tratamiento de datos, verificarás tu perfil inicial y completarás una encuesta breve de hasta cinco preguntas.'**
  String get a03OnboardingStepsBody;

  /// No description provided for @a04Title.
  ///
  /// In es, this message translates to:
  /// **'Ayuda de acceso institucional'**
  String get a04Title;

  /// No description provided for @a04Subtitle.
  ///
  /// In es, this message translates to:
  /// **'La administración de contraseñas y recuperación de cuentas pertenece exclusivamente a Microsoft y Sistemas UTS.'**
  String get a04Subtitle;

  /// No description provided for @a04PasswordNoticeTitle.
  ///
  /// In es, this message translates to:
  /// **'Recuperación y cambio de contraseña'**
  String get a04PasswordNoticeTitle;

  /// No description provided for @a04PasswordNoticeBody.
  ///
  /// In es, this message translates to:
  /// **'PowerZone nunca solicita ni almacena contraseñas institucionales. Gestiona tu contraseña desde el portal oficial de Microsoft 365 UTS.'**
  String get a04PasswordNoticeBody;

  /// No description provided for @a04InactiveTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuenta inactiva o sin permisos'**
  String get a04InactiveTitle;

  /// No description provided for @a04InactiveBody.
  ///
  /// In es, this message translates to:
  /// **'Si tu correo ingresa con Microsoft pero el sistema indica acceso pendiente o perfil inactivo, solicita habilitación ante Bienestar o Sistemas UTS.'**
  String get a04InactiveBody;

  /// No description provided for @a04VerifyConnectionCta.
  ///
  /// In es, this message translates to:
  /// **'Reintentar verificación'**
  String get a04VerifyConnectionCta;

  /// No description provided for @a04BackToLoginCta.
  ///
  /// In es, this message translates to:
  /// **'Volver al acceso'**
  String get a04BackToLoginCta;

  /// No description provided for @authConfigPendingTitle.
  ///
  /// In es, this message translates to:
  /// **'Integración institucional pendiente'**
  String get authConfigPendingTitle;

  /// No description provided for @authConfigPendingBody.
  ///
  /// In es, this message translates to:
  /// **'El acceso institucional con Microsoft está en proceso de habilitación. Consulta la sección de ayuda si requieres soporte.'**
  String get authConfigPendingBody;

  /// No description provided for @authVerifyingTitle.
  ///
  /// In es, this message translates to:
  /// **'Verificando acceso institucional'**
  String get authVerifyingTitle;

  /// No description provided for @authVerifyingBody.
  ///
  /// In es, this message translates to:
  /// **'Comprobando sesión, perfil y roles autorizados en el servidor...'**
  String get authVerifyingBody;

  /// No description provided for @authNoRoleTitle.
  ///
  /// In es, this message translates to:
  /// **'Acceso pendiente de habilitación'**
  String get authNoRoleTitle;

  /// No description provided for @authNoRoleBody.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta Microsoft fue verificada, pero aún no tiene un rol institucional asignado en PowerZone.'**
  String get authNoRoleBody;

  /// No description provided for @authProfileInactiveTitle.
  ///
  /// In es, this message translates to:
  /// **'Perfil inactivo o restringido'**
  String get authProfileInactiveTitle;

  /// No description provided for @authProfileInactiveBody.
  ///
  /// In es, this message translates to:
  /// **'Tu perfil institucional se encuentra inactivo en el sistema. Comunícate con la administración del gimnasio UTS.'**
  String get authProfileInactiveBody;

  /// No description provided for @authSessionExpiredTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión institucional expiró'**
  String get authSessionExpiredTitle;

  /// No description provided for @authSessionExpiredBody.
  ///
  /// In es, this message translates to:
  /// **'Por tu seguridad debes volver a autenticarte con tu cuenta Microsoft para continuar.'**
  String get authSessionExpiredBody;

  /// No description provided for @authErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No pudimos completar la verificación'**
  String get authErrorTitle;

  /// No description provided for @authSignOutCta.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get authSignOutCta;

  /// No description provided for @devSimPanelTitle.
  ///
  /// In es, this message translates to:
  /// **'Simulación de escenarios · DEV'**
  String get devSimPanelTitle;

  /// No description provided for @devSimPanelSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Disponible únicamente en ambiente DEV para validar estados sin conexión institucional real.'**
  String get devSimPanelSubtitle;

  /// No description provided for @consentScreenTitle.
  ///
  /// In es, this message translates to:
  /// **'Tratamiento de datos'**
  String get consentScreenTitle;

  /// No description provided for @consentPendingBannerTitle.
  ///
  /// In es, this message translates to:
  /// **'Documento sujeto a aprobación institucional'**
  String get consentPendingBannerTitle;

  /// No description provided for @consentCheckLabel.
  ///
  /// In es, this message translates to:
  /// **'He leído y acepto el tratamiento de mis datos personales e información física para los fines descritos.'**
  String get consentCheckLabel;

  /// No description provided for @consentContinueCta.
  ///
  /// In es, this message translates to:
  /// **'Aceptar y continuar'**
  String get consentContinueCta;

  /// No description provided for @consentRejectCta.
  ///
  /// In es, this message translates to:
  /// **'Rechazar y cerrar sesión'**
  String get consentRejectCta;

  /// No description provided for @profileScreenTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu perfil institucional'**
  String get profileScreenTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Verifica tus datos sincronizados desde la institución. Por seguridad, solo tu teléfono de contacto puede actualizarse aquí.'**
  String get profileSubtitle;

  /// No description provided for @profilePhoneLabel.
  ///
  /// In es, this message translates to:
  /// **'Teléfono de contacto'**
  String get profilePhoneLabel;

  /// No description provided for @profilePhoneHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. 3001234567'**
  String get profilePhoneHint;

  /// No description provided for @profilePhoneHelper.
  ///
  /// In es, this message translates to:
  /// **'Entre 7 y 15 dígitos (ej. 3001234567).'**
  String get profilePhoneHelper;

  /// No description provided for @profileReadOnlyNote.
  ///
  /// In es, this message translates to:
  /// **'Correo, nombre, documento, estado y roles son administrados por la institución.'**
  String get profileReadOnlyNote;

  /// No description provided for @profileSaveContinueCta.
  ///
  /// In es, this message translates to:
  /// **'Guardar y continuar'**
  String get profileSaveContinueCta;

  /// No description provided for @surveyScreenTitle.
  ///
  /// In es, this message translates to:
  /// **'Encuesta inicial'**
  String get surveyScreenTitle;

  /// No description provided for @surveySkipUnavailableNote.
  ///
  /// In es, this message translates to:
  /// **'Paso requerido para habilitar tus funcionalidades de estudiante.'**
  String get surveySkipUnavailableNote;

  /// No description provided for @surveyNextCta.
  ///
  /// In es, this message translates to:
  /// **'Siguiente pregunta'**
  String get surveyNextCta;

  /// No description provided for @surveyPreviousCta.
  ///
  /// In es, this message translates to:
  /// **'Pregunta anterior'**
  String get surveyPreviousCta;

  /// No description provided for @surveySubmitCta.
  ///
  /// In es, this message translates to:
  /// **'Finalizar encuesta'**
  String get surveySubmitCta;

  /// No description provided for @onboardingCompleteTitle.
  ///
  /// In es, this message translates to:
  /// **'Onboarding completado'**
  String get onboardingCompleteTitle;

  /// No description provided for @onboardingCompleteSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tu perfil institucional y preferencias iniciales quedaron listos para continuar.'**
  String get onboardingCompleteSubtitle;

  /// No description provided for @onboardingContinueHomeCta.
  ///
  /// In es, this message translates to:
  /// **'Ir al inicio'**
  String get onboardingContinueHomeCta;

  /// No description provided for @navHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navHome;

  /// No description provided for @navAccess.
  ///
  /// In es, this message translates to:
  /// **'Acceso'**
  String get navAccess;

  /// No description provided for @navSchedules.
  ///
  /// In es, this message translates to:
  /// **'Horarios'**
  String get navSchedules;

  /// No description provided for @navNotices.
  ///
  /// In es, this message translates to:
  /// **'Avisos'**
  String get navNotices;

  /// No description provided for @navProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get navProfile;

  /// No description provided for @homeGreetingPrefix.
  ///
  /// In es, this message translates to:
  /// **'Hola'**
  String get homeGreetingPrefix;

  /// No description provided for @homeSubtitleDefault.
  ///
  /// In es, this message translates to:
  /// **'Tu espacio institucional de entrenamiento'**
  String get homeSubtitleDefault;

  /// No description provided for @homeQuickAccessTitle.
  ///
  /// In es, this message translates to:
  /// **'Acceso al gimnasio'**
  String get homeQuickAccessTitle;

  /// No description provided for @homeQuickAccessCta.
  ///
  /// In es, this message translates to:
  /// **'Abrir acceso'**
  String get homeQuickAccessCta;

  /// No description provided for @homeNextReservationTitle.
  ///
  /// In es, this message translates to:
  /// **'Próxima reserva'**
  String get homeNextReservationTitle;

  /// No description provided for @homeRoutinesTitle.
  ///
  /// In es, this message translates to:
  /// **'Rutinas'**
  String get homeRoutinesTitle;

  /// No description provided for @homeProgressTitle.
  ///
  /// In es, this message translates to:
  /// **'Progreso'**
  String get homeProgressTitle;

  /// No description provided for @homeNoticesSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Novedades institucionales'**
  String get homeNoticesSectionTitle;

  /// No description provided for @homeNoticesViewAll.
  ///
  /// In es, this message translates to:
  /// **'Ver todos'**
  String get homeNoticesViewAll;

  /// No description provided for @homeThemeToggleLight.
  ///
  /// In es, this message translates to:
  /// **'Cambiar a modo claro'**
  String get homeThemeToggleLight;

  /// No description provided for @homeThemeToggleDark.
  ///
  /// In es, this message translates to:
  /// **'Cambiar a modo oscuro'**
  String get homeThemeToggleDark;

  /// No description provided for @demoModeBanner.
  ///
  /// In es, this message translates to:
  /// **'Modo demostración · Sesión de estudiante ficticia'**
  String get demoModeBanner;

  /// No description provided for @appInstitutionSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Unidades Tecnológicas de Santander'**
  String get appInstitutionSubtitle;

  /// No description provided for @loginSecondarySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Accede con tu cuenta institucional UTS.'**
  String get loginSecondarySubtitle;

  /// No description provided for @loginAccessHelpLink.
  ///
  /// In es, this message translates to:
  /// **'Ayuda para ingresar'**
  String get loginAccessHelpLink;

  /// No description provided for @loginPrivacyLink.
  ///
  /// In es, this message translates to:
  /// **'Privacidad'**
  String get loginPrivacyLink;

  /// No description provided for @loginConfigPendingCompact.
  ///
  /// In es, this message translates to:
  /// **'El acceso institucional todavía no está disponible.'**
  String get loginConfigPendingCompact;

  /// No description provided for @loginHelpFirstAccessTitle.
  ///
  /// In es, this message translates to:
  /// **'Primer acceso a PowerZone'**
  String get loginHelpFirstAccessTitle;

  /// No description provided for @loginHelpAccountIssuesTitle.
  ///
  /// In es, this message translates to:
  /// **'Problemas con la cuenta institucional'**
  String get loginHelpAccountIssuesTitle;

  /// No description provided for @loginHelpSupportTitle.
  ///
  /// In es, this message translates to:
  /// **'Información de soporte'**
  String get loginHelpSupportTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'es':
      {
        switch (locale.countryCode) {
          case 'CO':
            return AppLocalizationsEsCo();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
