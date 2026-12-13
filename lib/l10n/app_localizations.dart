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
  /// **'La ruta solicitada no está registrada en esta fase de fundamentos.'**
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
