import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:beat_scroll/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:beat_scroll/core/services/analytics_service.dart';
import 'package:beat_scroll/shared/widgets/feedback/app_snackbars.dart';

/// Registers app-wide Provider services that must exist before any route.
class AppCoreBinding {
  const AppCoreBinding._();

  /// Core service providers mounted above [MaterialApp] in [MainMobileApp].
  static List<SingleChildWidget> get providers => [
    Provider<AnalyticsService>.value(value: AnalyticsService.ins),
    Provider<SignOutCleanupRegistry>.value(value: SignOutCleanupRegistry.ins),
    ChangeNotifierProvider<SnackbarService>.value(
      value: SnackbarService.instance,
    ),
  ];
}
