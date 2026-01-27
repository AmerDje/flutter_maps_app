import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Constants for map markers used throughout the application.
abstract final class MapMarkerIds {
  /// Marker ID for the current user location (origin).
  static const origin = MarkerId('origin_location');

  /// Marker ID for the destination location.
  static const destination = MarkerId('destination_location');

  /// Polyline ID for the route.
  static const polyline = PolylineId('main_route');
}

/// Marker color configurations for visual distinction.
abstract final class MapMarkerColors {
  /// Color hue for origin marker (Azure blue).
  static const double origin = BitmapDescriptor.hueAzure;

  /// Color hue for destination marker (Green).
  static const double destination = BitmapDescriptor.hueGreen;
}
