import 'package:flutter_maps_app/core/client/i_maps_client.dart';
import 'package:flutter_maps_app/core/model/request/directions/compute_routes_request.dart';
import 'package:flutter_maps_app/core/model/request/places/search_place_request.dart';
import 'package:flutter_maps_app/core/model/response/directions/compute_routes_response.dart';
import 'package:flutter_maps_app/core/model/response/places/place_search_result.dart';

/// A cached entry with value and expiration time.
class _CacheEntry<T> {
  _CacheEntry(this.value, this.expiresAt);

  final T value;
  final DateTime expiresAt;

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

/// A decorator that wraps [IMapsClient] with in-memory caching.
///
/// Caches:
/// - Geocoding results: 5 minutes TTL
/// - Route results: 2 minutes TTL
///
/// Place search is intentionally not cached as queries are highly variable.
class CachedMapsClient implements IMapsClient {
  CachedMapsClient({required IMapsClient client}) : _client = client;

  final IMapsClient _client;

  /// Cache for geocoding (address lookup) results.
  final Map<String, _CacheEntry<String?>> _geocodeCache = {};

  /// Cache for route direction results.
  final Map<String, _CacheEntry<DirectionInfo?>> _routeCache = {};

  /// TTL for geocoding cache entries.
  static const _geocodeTtl = Duration(minutes: 5);

  /// TTL for route cache entries.
  static const _routeTtl = Duration(minutes: 2);

  @override
  Future<List<PlaceSearchResult>> searchPlace({
    required SearchPlaceRequest request,
  }) {
    // Not cached - search queries are too variable
    return _client.searchPlace(request: request);
  }

  @override
  Future<DirectionInfo?> getDirectionsFromPositions({
    required ComputeRoutesRequest request,
  }) async {
    final cacheKey = _buildRouteCacheKey(request);

    // Check cache
    final cached = _routeCache[cacheKey];
    if (cached != null && !cached.isExpired) {
      return cached.value;
    }

    // Fetch and cache
    final result = await _client.getDirectionsFromPositions(request: request);
    _routeCache[cacheKey] = _CacheEntry(
      result,
      DateTime.now().add(_routeTtl),
    );

    return result;
  }

  @override
  Future<String?> getAddressFromPosition({
    required Position position,
  }) async {
    final cacheKey =
        '${position.lat.toStringAsFixed(5)},${position.lng.toStringAsFixed(5)}';

    // Check cache
    final cached = _geocodeCache[cacheKey];
    if (cached != null && !cached.isExpired) {
      return cached.value;
    }

    // Fetch and cache
    final result = await _client.getAddressFromPosition(position: position);
    _geocodeCache[cacheKey] = _CacheEntry(
      result,
      DateTime.now().add(_geocodeTtl),
    );

    return result;
  }

  /// Builds a unique cache key for route requests.
  String _buildRouteCacheKey(ComputeRoutesRequest request) {
    final origin = request.origin.location.latLng;
    final dest = request.destination.location.latLng;
    return '${origin.latitude},${origin.longitude}->'
        '${dest.latitude},${dest.longitude}|'
        '${request.travelMode}|${request.routingPreference}';
  }

  /// Clears all cached data.
  void clearCache() {
    _geocodeCache.clear();
    _routeCache.clear();
  }
}
