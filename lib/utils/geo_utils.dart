import 'dart:math';

/// Haversine formula to calculate distance between two GPS coordinates.
/// Returns distance in meters.
double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
  const double earthRadius = 6371000; // meters
  final double dLat = _toRadians(lat2 - lat1);
  final double dLon = _toRadians(lon2 - lon1);

  final double a = sin(dLat / 2) * sin(dLat / 2) +
      cos(_toRadians(lat1)) *
          cos(_toRadians(lat2)) *
          sin(dLon / 2) *
          sin(dLon / 2);

  final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
  return earthRadius * c;
}

double _toRadians(double degrees) => degrees * pi / 180;

/// Formats distance for display.
String formatDistance(double meters) {
  if (meters >= 1000) {
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }
  return '${meters.toInt()} m';
}

/// GPS Drift Filter — requires [requiredCount] consecutive readings
/// inside the geofence before confirming arrival.
class GpsDriftFilter {
  final int requiredCount;
  int _consecutiveInsideCount = 0;

  GpsDriftFilter({this.requiredCount = 3});

  /// Feed a new reading. Returns true if the filter confirms arrival.
  bool update(bool isInsideGeofence) {
    if (isInsideGeofence) {
      _consecutiveInsideCount++;
    } else {
      _consecutiveInsideCount = 0;
    }
    return _consecutiveInsideCount >= requiredCount;
  }

  void reset() {
    _consecutiveInsideCount = 0;
  }

  int get currentCount => _consecutiveInsideCount;
}
