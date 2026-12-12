import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:beat_scroll/core/bindings/app_core_binding.dart';
import 'package:beat_scroll/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:beat_scroll/core/services/analytics_service.dart';
import 'package:beat_scroll/shared/widgets/feedback/app_snackbars.dart';

class _FakeAnalyticsService extends AnalyticsService {
  _FakeAnalyticsService({super.observer}) : super.test();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AnalyticsService originalAnalytics;

  setUp(() {
    originalAnalytics = AnalyticsService.ins;
  });

  tearDown(() {
    AnalyticsService.ins = originalAnalytics;
  });

  group('AppCoreBinding', () {
    testWidgets('provides all core singleton services via Provider', (
      tester,
    ) async {
      final testObserver = NavigatorObserver();
      final fakeAnalytics = _FakeAnalyticsService(observer: testObserver);
      AnalyticsService.ins = fakeAnalytics;

      late AnalyticsService resolvedAnalytics;
      late SignOutCleanupRegistry resolvedCleanup;
      late SnackbarService resolvedSnackbar;

      await tester.pumpWidget(
        MultiProvider(
          providers: AppCoreBinding.providers,
          child: Builder(
            builder: (context) {
              resolvedAnalytics = context.read<AnalyticsService>();
              resolvedCleanup = context.read<SignOutCleanupRegistry>();
              resolvedSnackbar = context.read<SnackbarService>();

              return MaterialApp(
                navigatorObservers: [resolvedAnalytics.observer],
                home: const SizedBox.shrink(),
              );
            },
          ),
        ),
      );

      expect(resolvedAnalytics, same(fakeAnalytics));
      expect(resolvedAnalytics.observer, same(testObserver));
      expect(resolvedCleanup, same(SignOutCleanupRegistry.ins));
      expect(resolvedSnackbar, same(SnackbarService.instance));
    });
  });
}
