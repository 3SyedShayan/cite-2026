import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:detox/app.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/support/home_widgets/services/home_widget_service.dart';
import 'package:detox/firebase_options.dart';
import 'package:detox/services/firebase/crash/crashlytics.dart';
import 'package:detox/services/logging/app_log.dart';
import 'package:detox/services/logging/bloc_observer.dart';
import 'package:detox/services/notifications/local.dart';

Trace? appStartupTrace;
Stopwatch? appStartupStopwatch;

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = const AppBlocObserver();

  // 1. Initialize Typography, Firebase & Crashlytics
  AppText.init();
  final firebaseApp = await ensureFirebaseInitialized();
  if (firebaseApp != null) {
    try {
      await EnhancedCrashlytics.ins.init();
    } catch (e, st) {
      'EnhancedCrashlytics init failed: $e\n$st'.appLog(
        level: AppLogLevel.error,
        tag: 'BOOTSTRAP',
      );
    }

    // 2. Performance tracing
    try {
      appStartupTrace = FirebasePerformance.instance.newTrace(
        'app_bootstrap_duration',
      );
      await appStartupTrace?.start();
      appStartupStopwatch = Stopwatch()..start();
    } catch (e, st) {
      'FirebasePerformance startup trace failed: $e\n$st'.appLog(
        level: AppLogLevel.warning,
        tag: 'BOOTSTRAP',
      );
    }
  }

  // 3. Local notifications, home widgets, device orientation & runApp
  try {
    await LocalNotificationHandler.ins.init();
  } catch (e, st) {
    'LocalNotificationHandler init failed: $e\n$st'.appLog(
      level: AppLogLevel.warning,
      tag: 'BOOTSTRAP',
    );
  }
  try {
    await HomeWidgetService.ins.init();
  } catch (e, st) {
    'HomeWidgetService init failed: $e\n$st'.appLog(
      level: AppLogLevel.warning,
      tag: 'BOOTSTRAP',
    );
  }
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const ProviderScope(child: MainMobileApp()));
}

Future<FirebaseApp?> ensureFirebaseInitialized() async {
  try {
    return await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on FirebaseException catch (e) {
    if (e.code == 'duplicate-app') {
      return Firebase.app();
    }
    rethrow;
  } on UnsupportedError catch (e) {
    'Firebase initialization skipped on unsupported platform: $e'.appLog(
      level: AppLogLevel.warning,
      tag: 'BOOTSTRAP',
    );
    return null;
  }
}
