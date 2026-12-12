import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:beat_scroll/services/firebase/crash/crashlytics.dart';
import 'package:beat_scroll/services/logging/app_log.dart';

/// Global [BlocObserver] that ensures uncaught BLoC/Cubit errors are always
/// logged to console and reported to Crashlytics.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    '${bloc.runtimeType} uncaught error: $error\n$stackTrace'.appLog(
      level: AppLogLevel.error,
      tag: 'BLOC_ERROR',
    );
    unawaited(
      EnhancedCrashlytics.ins.recordNonFatalEvent(
        error,
        stackTrace,
        reason: '${bloc.runtimeType} uncaught error',
        includeNavigation: true,
      ),
    );
    super.onError(bloc, error, stackTrace);
  }
}
