// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Flutter Maps App';

  @override
  String get searchAddressTitle => 'Buscar dirección';

  @override
  String get searchAddressHint => 'Buscar dirección o lugar...';

  @override
  String get selectLocationOnMap => 'Seleccionar ubicación en el mapa';

  @override
  String get selectedLocationTitle => 'UBICACIÓN SELECCIONADA';

  @override
  String get selectingLocation => 'Seleccionando ubicación...';

  @override
  String get confirmLocation => 'Confirmar Ubicación';

  @override
  String get mapStyleTitle => 'Estilo de Mapa';

  @override
  String get mapStyleSubtitle =>
      'Selecciona una apariencia para tu navegación.';

  @override
  String get trafficOption => 'Tráfico';

  @override
  String get publicTransportOption => 'Transporte público';

  @override
  String get languageOption => 'Idioma';

  @override
  String get languageEnglish => 'Inglés';

  @override
  String get languageSpanish => 'Español';

  @override
  String get applyChanges => 'Aplicar Cambios';

  @override
  String get selectedLocation => 'Ubicación seleccionada';

  @override
  String get viewAction => 'Ver';

  @override
  String get routeAction => 'Ruta';

  @override
  String get destinationTitle => 'Destino';

  @override
  String get clearDestinationTooltip => 'Limpiar destino';

  @override
  String get currentLocationTooltip => 'Ubicación actual';

  @override
  String get styleDefault => 'Predeterminado';

  @override
  String get styleNight => 'Noche';

  @override
  String get styleNightBlue => 'Noche Azul';

  @override
  String get styleUber => 'Uber';

  @override
  String get stylePersonal => 'Personal';

  @override
  String get currentLocationMarkerTitle => 'Ubicación actual';

  @override
  String get currentLocationMarkerSnippet => 'Lugar actual';

  @override
  String get destinationLocationMarkerTitle => 'Ubicación de destino';

  @override
  String get destinationLocationMarkerSnippet => 'Lugar de destino';

  @override
  String get errorLocationDisabled =>
      'Los servicios de ubicación están deshabilitados.';

  @override
  String get errorLocationDenied =>
      'Los permisos de ubicación fueron denegados.';

  @override
  String get errorLocationPermanentlyDenied =>
      'Los permisos de ubicación están denegados permanentemente.';

  @override
  String get errorNetwork => 'Error de red. Por favor, revisa tu conexión.';

  @override
  String get errorApi => 'Error de API. Por favor, intenta de nuevo.';

  @override
  String get errorUnknown => 'Ocurrió un error desconocido.';

  @override
  String get startNavigation => 'Iniciar Navegación';

  @override
  String get distance => 'Distancia';

  @override
  String get duration => 'Duración';

  @override
  String get useMyCurrentLocation => 'Usar mi ubicación actual';
}
