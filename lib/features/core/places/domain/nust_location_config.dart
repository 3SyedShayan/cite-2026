import 'package:flutter/foundation.dart';

/// Anchored campus coordinates for NUST University (Sector H-12, Islamabad)
/// and configuration for Google Places API (New) requests.
class NustLocationConfig {
  const NustLocationConfig._();

  /// 33°38'44.06"N in decimal degrees.
  static const double latitude = 33.645572;

  /// 72°59'25.24"E in decimal degrees.
  static const double longitude = 72.990344;

  static const String label = 'NUST University';
  static const String subtitle = 'Sector H-12, Islamabad';
  static const String dmsDisplay = '33°38\'44.06"N, 72°59\'25.24"E';
  static const double defaultSearchRadiusMeters = 5000.0;

  /// In debug builds, verified device location pins to NUST University;
  /// release/profile builds use live GPS coordinates.
  static bool get pinToNustInCurrentBuild => kDebugMode;
}

class PlacesApiConfig {
  const PlacesApiConfig._();

  static const String apiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');

  static bool get hasApiKey => apiKey.trim().isNotEmpty;

  static String? photoMediaUrl(String? photoName, {int maxWidthPx = 600}) {
    if (photoName == null || photoName.trim().isEmpty || !hasApiKey) {
      return null;
    }
    return 'https://places.googleapis.com/v1/$photoName/media?maxWidthPx=$maxWidthPx';
  }

  static Map<String, String> get photoHeaders =>
      hasApiKey ? {'X-Goog-Api-Key': apiKey} : const {};
}
