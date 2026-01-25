import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Flutter Maps App'**
  String get appTitle;

  /// No description provided for @searchAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Address'**
  String get searchAddressTitle;

  /// No description provided for @searchAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Search address or place...'**
  String get searchAddressHint;

  /// No description provided for @selectLocationOnMap.
  ///
  /// In en, this message translates to:
  /// **'Select location on map'**
  String get selectLocationOnMap;

  /// No description provided for @selectedLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'SELECTED LOCATION'**
  String get selectedLocationTitle;

  /// No description provided for @selectingLocation.
  ///
  /// In en, this message translates to:
  /// **'Selecting location...'**
  String get selectingLocation;

  /// No description provided for @confirmLocation.
  ///
  /// In en, this message translates to:
  /// **'Confirm Location'**
  String get confirmLocation;

  /// No description provided for @mapStyleTitle.
  ///
  /// In en, this message translates to:
  /// **'Map Style'**
  String get mapStyleTitle;

  /// No description provided for @mapStyleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select an appearance for your navigation.'**
  String get mapStyleSubtitle;

  /// No description provided for @trafficOption.
  ///
  /// In en, this message translates to:
  /// **'Traffic'**
  String get trafficOption;

  /// No description provided for @publicTransportOption.
  ///
  /// In en, this message translates to:
  /// **'Public Transport'**
  String get publicTransportOption;

  /// No description provided for @languageOption.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageOption;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get languageSpanish;

  /// No description provided for @applyChanges.
  ///
  /// In en, this message translates to:
  /// **'Apply Changes'**
  String get applyChanges;

  /// No description provided for @selectedLocation.
  ///
  /// In en, this message translates to:
  /// **'Selected Location'**
  String get selectedLocation;

  /// No description provided for @viewAction.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewAction;

  /// No description provided for @routeAction.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get routeAction;

  /// No description provided for @destinationTitle.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destinationTitle;

  /// No description provided for @clearDestinationTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear destination'**
  String get clearDestinationTooltip;

  /// No description provided for @currentLocationTooltip.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocationTooltip;

  /// No description provided for @styleDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get styleDefault;

  /// No description provided for @styleNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get styleNight;

  /// No description provided for @styleNightBlue.
  ///
  /// In en, this message translates to:
  /// **'Night Blue'**
  String get styleNightBlue;

  /// No description provided for @styleUber.
  ///
  /// In en, this message translates to:
  /// **'Uber'**
  String get styleUber;

  /// No description provided for @stylePersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get stylePersonal;

  /// No description provided for @currentLocationMarkerTitle.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocationMarkerTitle;

  /// No description provided for @currentLocationMarkerSnippet.
  ///
  /// In en, this message translates to:
  /// **'Current place'**
  String get currentLocationMarkerSnippet;

  /// No description provided for @destinationLocationMarkerTitle.
  ///
  /// In en, this message translates to:
  /// **'Destination location'**
  String get destinationLocationMarkerTitle;

  /// No description provided for @destinationLocationMarkerSnippet.
  ///
  /// In en, this message translates to:
  /// **'Destination place'**
  String get destinationLocationMarkerSnippet;

  /// No description provided for @errorLocationDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled.'**
  String get errorLocationDisabled;

  /// No description provided for @errorLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permissions are denied.'**
  String get errorLocationDenied;

  /// No description provided for @errorLocationPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permissions are permanently denied.'**
  String get errorLocationPermanentlyDenied;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection.'**
  String get errorNetwork;

  /// No description provided for @errorApi.
  ///
  /// In en, this message translates to:
  /// **'API error. Please try again later.'**
  String get errorApi;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'An unknown error occurred.'**
  String get errorUnknown;

  /// No description provided for @startNavigation.
  ///
  /// In en, this message translates to:
  /// **'Start Navigation'**
  String get startNavigation;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @useMyCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useMyCurrentLocation;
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
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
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
