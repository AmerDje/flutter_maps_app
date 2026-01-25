import 'package:flutter_maps_app/core/model/request/directions/compute_routes_request.dart';
import 'package:flutter_maps_app/core/model/request/places/search_place_request.dart';
import 'package:flutter_maps_app/core/model/response/directions/compute_routes_response.dart';
import 'package:flutter_maps_app/core/model/response/places/place_search_result.dart';

/// Abstract interface for Google Maps client operations.
///
/// This abstraction enables:
/// - Easy mocking for unit tests
/// - Decorator pattern for caching
/// - Swapping implementations without changing consumers
abstract class IMapsClient {
  /// Searches for places based on text query.
  Future<List<PlaceSearchResult>> searchPlace({
    required SearchPlaceRequest request,
  });

  /// Gets directions/route between two positions.
  Future<DirectionInfo?> getDirectionsFromPositions({
    required ComputeRoutesRequest request,
  });

  /// Reverse geocodes a position to get the formatted address.
  Future<String?> getAddressFromPosition({
    required Position position,
  });
}
