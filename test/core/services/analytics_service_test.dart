import 'package:flutter_test/flutter_test.dart';
import 'package:beat_scroll/core/services/analytics_service.dart';

void main() {
  group('AnalyticsService', () {
    test('sanitizes parameters and handles calls safely without throwing', () async {
      final service = AnalyticsService();

      await expectLater(
        service.logEvent('test_event', {
          'count': 5,
          'refresh': false,
          'enabled': true,
          'label': 'sample',
        }),
        completes,
      );
    });

    test('identifyUser with userProperties handles calls safely without throwing', () async {
      final service = AnalyticsService();

      await expectLater(
        service.identifyUser(
          uid: 'user_123',
          userProperties: {'role': 'member'},
        ),
        completes,
      );
    });
  });
}
