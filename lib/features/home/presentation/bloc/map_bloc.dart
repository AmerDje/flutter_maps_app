import 'dart:ui';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_maps_app/core/client/maps_client.dart';
import 'package:flutter_maps_app/core/error/exceptions.dart';
import 'package:flutter_maps_app/core/model/map_models.dart';
import 'package:flutter_maps_app/core/model/request/directions/compute_routes_request.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

part 'map_event.dart';

part 'map_state.dart';

class MapBloc extends Bloc<MapEvent, MapState> {
  MapBloc({required this.mapsClient}) : super(MapState.initial()) {
    on<SetOriginMarkerEvent>(_onSetOriginMarker);
    on<SetDestinationMarkerEvent>(_onSetDestinationMarker);
    on<SetPolylineEvent>(_onSetPolyline);
    on<ClearMapEvent>(_onClearMap);
  }

  final MapsClient mapsClient;

  void _onSetOriginMarker(SetOriginMarkerEvent event, Emitter<MapState> emit) {
    const markerId = MarkerId('Current location');
    final updatedMarkers = Map<MarkerId, Marker>.from(state.markers);

    updatedMarkers[markerId] = Marker(
      markerId: markerId,
      position: LatLng(event.lat, event.lng),
      infoWindow: InfoWindow(
        title: event.title,
        snippet: event.snippet,
      ),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
    );

    emit(
      state.copyWith(
        markers: updatedMarkers,
        origin: (lat: event.lat, lng: event.lng),
      ),
    );
  }

  void _onSetDestinationMarker(
    SetDestinationMarkerEvent event,
    Emitter<MapState> emit,
  ) {
    const markerId = MarkerId('Destination location');
    final updatedMarkers = Map<MarkerId, Marker>.from(state.markers);

    updatedMarkers[markerId] = Marker(
      markerId: markerId,
      position: LatLng(event.lat, event.lng),
      infoWindow: InfoWindow(
        title: event.title,
        snippet: event.snippet,
      ),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
    );

    emit(
      state.copyWith(
        markers: updatedMarkers,
        destination: (lat: event.lat, lng: event.lng),
        address: event.address,
      ),
    );
  }

  Future<void> _onSetPolyline(
    SetPolylineEvent event,
    Emitter<MapState> emit,
  ) async {
    emit(state.copyWith(isLoadingRoute: true, clearError: true));

    try {
      final request = ComputeRoutesRequest(
        origin: RouteLocation(
          location: LocationWrapper(
            latLng: LocationLatLng(
              latitude: event.origin.lat,
              longitude: event.origin.lng,
            ),
          ),
        ),
        destination: RouteLocation(
          location: LocationWrapper(
            latLng: LocationLatLng(
              latitude: event.destination.lat,
              longitude: event.destination.lng,
            ),
          ),
        ),
        travelMode: event.optionParams.isTransport ? 'TRANSIT' : 'DRIVE',
        routingPreference: event.optionParams.showTraffic
            ? 'TRAFFIC_AWARE'
            : 'TRAFFIC_UNAWARE',
        computeAlternativeRoutes: false,
        units: 'METRIC',
      );

      final direction = await mapsClient.getDirectionsFromPositions(
        request: request,
      );

      if (direction == null) {
        emit(
          state.copyWith(
            isLoadingRoute: false,
            errorMessage: 'Unable to fetch route data',
          ),
        );
        return;
      }

      // 1. Prepare all strings first
      final allEncodedPoints = direction.steps.map((s) => s.points).toList();

      // 2. Decode them all in ONE background isolate call
      final List<LatLng> pointList = await compute(
        _decodeAllPolylines,
        allEncodedPoints,
      );

      // Snap the polyline to the exact marker locations
      pointList
        ..insert(0, LatLng(event.origin.lat, event.origin.lng))
        ..add(LatLng(event.destination.lat, event.destination.lng));

      const polylineId = PolylineId('polyline');
      final updatedPolylines = Map<PolylineId, Polyline>.from(state.polylines);

      updatedPolylines[polylineId] = Polyline(
        polylineId: polylineId,
        points: pointList,
        color: event.polylineColor,
        width: event.width,
      );

      emit(
        state.copyWith(
          polylines: updatedPolylines,
          routeData: RouteData(
            bounds: direction.bounds,
            km: direction.km,
            eta: direction.eta,
          ),
          isLoadingRoute: false,
          clearError: true,
        ),
      );
    } on NetworkException catch (_) {
      emit(
        state.copyWith(
          isLoadingRoute: false,
          errorMessage: 'errorNetwork',
        ),
      );
    } on ApiException catch (_) {
      emit(
        state.copyWith(
          isLoadingRoute: false,
          errorMessage: 'errorApi',
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isLoadingRoute: false,
          errorMessage: 'errorUnknown',
        ),
      );
    }
  }

  void _onClearMap(ClearMapEvent event, Emitter<MapState> emit) {
    emit(
      state.copyWith(
        polylines: <PolylineId, Polyline>{},
        clearRouteData: true,
        clearError: true,
        clearDestination: true,
      ),
    );
  }
}

// This runs entirely in the background isolate
List<LatLng> _decodeAllPolylines(List<String> encodedStrings) {
  final List<LatLng> totalPoints = [];
  for (final encoded in encodedStrings) {
    totalPoints.addAll(_decodePolyLine(encoded));
  }
  return totalPoints;
}

List<LatLng> _decodePolyLine(String encoded) {
  final poly = <LatLng>[];
  final len = encoded.length;

  var index = 0;
  var lat = 0;
  var lng = 0;

  while (index < len) {
    int b;
    var shift = 0;
    var result = 0;

    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1f) << shift;
      shift += 5;
    } while (b >= 0x20);

    final dLat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    lat += dLat;
    shift = 0;
    result = 0;

    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1f) << shift;
      shift += 5;
    } while (b >= 0x20);

    final dLng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    lng += dLng;

    final p = LatLng(lat.toDouble() / 1E5, lng.toDouble() / 1E5);
    poly.add(p);
  }

  return poly;
}
