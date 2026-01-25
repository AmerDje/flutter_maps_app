class NetworkException implements Exception {
  const NetworkException([this.message]);
  final String? message;

  @override
  String toString() => message ?? 'NetworkException';
}

class ApiException implements Exception {
  const ApiException([this.message, this.statusCode]);
  final String? message;
  final int? statusCode;

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

class LocationException implements Exception {
  const LocationException([this.message]);
  final String? message;

  @override
  String toString() => message ?? 'LocationException';
}
