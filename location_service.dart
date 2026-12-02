// Location service — stub for demo mode.
// Replace with real geolocator implementation in production.

class LocationResult {
  final double latitude;
  final double longitude;
  const LocationResult({required this.latitude, required this.longitude});
}

class LocationService {
  static final LocationService _instance = LocationService._();
  factory LocationService() => _instance;
  LocationService._();

  LocationResult? _lastPosition;
  LocationResult? get lastPosition => _lastPosition;

  Future<bool> requestPermission() async => true;

  Future<LocationResult?> getCurrentPosition() async {
    await Future.delayed(const Duration(milliseconds: 300));
    // Demo coordinates — San Francisco
    _lastPosition = const LocationResult(
      latitude: 37.7749,
      longitude: -122.4194,
    );
    return _lastPosition;
  }

  static double distanceBetween(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    // Simple Euclidean approximation for demo
    final dlat = endLat - startLat;
    final dlng = endLng - startLng;
    return (dlat * dlat + dlng * dlng) * 111.0; // rough km
  }

  static Future<void> openSettings() async {}
}
