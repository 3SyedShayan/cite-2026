import 'dart:math' as math;

/// Pure Haversine distance utility for geospatial proximity sorting.
class DistanceCalculator {
  const DistanceCalculator._();

  static const double _earthRadiusMeters = 6371000.0;

  static double metersBetween(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    final dLat = _toRadians(lat2 - lat1);
    final dLng = _toRadians(lng2 - lng1);
    final rLat1 = _toRadians(lat1);
    final rLat2 = _toRadians(lat2);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(rLat1) *
            math.cos(rLat2) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusMeters * c;
  }

  static String formatDistance(double meters) {
    final safeMeters = meters < 0 ? 0.0 : meters;
    if (safeMeters < 1000) {
      return '${safeMeters.round()} m';
    }
    return '${(safeMeters / 1000).toStringAsFixed(1)} km';
  }

  static double _toRadians(double degrees) => degrees * (math.pi / 180.0);
}
