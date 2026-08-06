import 'dart:math';

class GeofenceTarget {
  final String name; // 'home', 'college', 'gym'
  final double lat;
  final double lon;
  final double radiusMeters;

  GeofenceTarget({
    required this.name,
    required this.lat,
    required this.lon,
    this.radiusMeters = 250.0,
  });
}

class GeofenceService {
  static List<GeofenceTarget> userGeofences = [
    GeofenceTarget(name: 'home', lat: 12.9716, lon: 77.5946, radiusMeters: 300),
    GeofenceTarget(name: 'college', lat: 12.9352, lon: 77.6245, radiusMeters: 400),
    GeofenceTarget(name: 'gym', lat: 12.9780, lon: 77.6400, radiusMeters: 200),
  ];

  static String determineLocationType(double lat, double lon) {
    for (var g in userGeofences) {
      double distance = _calculateDistanceMeters(lat, lon, g.lat, g.lon);
      if (distance <= g.radiusMeters) {
        return g.name;
      }
    }
    return 'outdoor';
  }

  static double _calculateDistanceMeters(double lat1, double lon1, double lat2, double lon2) {
    const p = 0.017453292519943295; // Math.PI / 180
    final a = 0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742000 * asin(sqrt(a)); // 2 * R * 1000 meters
  }
}
