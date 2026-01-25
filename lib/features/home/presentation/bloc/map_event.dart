part of 'map_bloc.dart';

abstract class MapEvent extends Equatable {
  const MapEvent();

  @override
  List<Object?> get props => [];
}

class SetOriginMarkerEvent extends MapEvent {
  const SetOriginMarkerEvent({
    required this.lat,
    required this.lng,
    required this.title,
    required this.snippet,
  });

  final double lat;
  final double lng;
  final String title;
  final String snippet;

  @override
  List<Object?> get props => [lat, lng, title, snippet];
}

class SetDestinationMarkerEvent extends MapEvent {
  const SetDestinationMarkerEvent({
    required this.lat,
    required this.lng,
    required this.title,
    required this.snippet,
    this.address,
    this.isCurrentLocation = false,
  });

  final double lat;
  final double lng;
  final String title;
  final String snippet;
  final String? address;
  final bool isCurrentLocation;

  @override
  List<Object?> get props => [
    lat,
    lng,
    address,
    title,
    snippet,
    isCurrentLocation,
  ];
}

class SetPolylineEvent extends MapEvent {
  const SetPolylineEvent({
    required this.origin,
    required this.destination,
    required this.polylineColor,
    required this.optionParams,
    this.width = 5,
  });

  final Position origin;
  final Position destination;
  final Color polylineColor;
  final ({bool showTraffic, bool isTransport}) optionParams;
  final int width;

  @override
  List<Object?> get props => [
    origin,
    destination,
    polylineColor,
    optionParams,
    width,
  ];
}

class ClearMapEvent extends MapEvent {
  const ClearMapEvent();
}
