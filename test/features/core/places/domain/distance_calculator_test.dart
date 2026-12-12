import 'package:flutter_test/flutter_test.dart';
import 'package:detox/features/core/places/domain/distance_calculator.dart';
import 'package:detox/features/core/places/domain/nust_location_config.dart';

void main() {
  group('DistanceCalculator', () {
    test('returns 0 when origin and destination coordinates match', () {
      final meters = DistanceCalculator.metersBetween(
        NustLocationConfig.latitude,
        NustLocationConfig.longitude,
        NustLocationConfig.latitude,
        NustLocationConfig.longitude,
      );
      expect(meters, 0.0);
    });

    test('computes realistic Haversine distance from NUST to Faisal Mosque', () {
      // Faisal Mosque is roughly 9-12 km NE of NUST H-12
      final meters = DistanceCalculator.metersBetween(
        NustLocationConfig.latitude,
        NustLocationConfig.longitude,
        33.7295,
        73.0372,
      );
      expect(meters, greaterThan(9000));
      expect(meters, lessThan(13000));
    });

    test('formats meters below 1000m and kilometers at or above 1000m', () {
      expect(DistanceCalculator.formatDistance(0), '0 m');
      expect(DistanceCalculator.formatDistance(-12), '0 m');
      expect(DistanceCalculator.formatDistance(348.7), '349 m');
      expect(DistanceCalculator.formatDistance(1000), '1.0 km');
      expect(DistanceCalculator.formatDistance(1460), '1.5 km');
    });
  });
}
