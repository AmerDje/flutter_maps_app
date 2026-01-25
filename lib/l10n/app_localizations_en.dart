// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Flutter Maps App';

  @override
  String get searchAddressTitle => 'Search Address';

  @override
  String get searchAddressHint => 'Search address or place...';

  @override
  String get selectLocationOnMap => 'Select location on map';

  @override
  String get selectedLocationTitle => 'SELECTED LOCATION';

  @override
  String get selectingLocation => 'Selecting location...';

  @override
  String get confirmLocation => 'Confirm Location';

  @override
  String get mapStyleTitle => 'Map Style';

  @override
  String get mapStyleSubtitle => 'Select an appearance for your navigation.';

  @override
  String get trafficOption => 'Traffic';

  @override
  String get publicTransportOption => 'Public Transport';

  @override
  String get languageOption => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Spanish';

  @override
  String get applyChanges => 'Apply Changes';

  @override
  String get selectedLocation => 'Selected Location';

  @override
  String get viewAction => 'View';

  @override
  String get routeAction => 'Route';

  @override
  String get destinationTitle => 'Destination';

  @override
  String get clearDestinationTooltip => 'Clear destination';

  @override
  String get currentLocationTooltip => 'Current location';

  @override
  String get styleDefault => 'Default';

  @override
  String get styleNight => 'Night';

  @override
  String get styleNightBlue => 'Night Blue';

  @override
  String get styleUber => 'Uber';

  @override
  String get stylePersonal => 'Personal';

  @override
  String get currentLocationMarkerTitle => 'Current location';

  @override
  String get currentLocationMarkerSnippet => 'Current place';

  @override
  String get destinationLocationMarkerTitle => 'Destination location';

  @override
  String get destinationLocationMarkerSnippet => 'Destination place';

  @override
  String get errorLocationDisabled => 'Location services are disabled.';

  @override
  String get errorLocationDenied => 'Location permissions are denied.';

  @override
  String get errorLocationPermanentlyDenied =>
      'Location permissions are permanently denied.';

  @override
  String get errorNetwork => 'Network error. Please check your connection.';

  @override
  String get errorApi => 'API error. Please try again later.';

  @override
  String get errorUnknown => 'An unknown error occurred.';

  @override
  String get startNavigation => 'Start Navigation';

  @override
  String get distance => 'Distance';

  @override
  String get duration => 'Duration';

  @override
  String get useMyCurrentLocation => 'Use my current location';
}
