import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beat_scroll/app.dart';
import 'package:beat_scroll/configs/configs.dart';
import 'package:beat_scroll/firebase_options.dart';
import 'package:beat_scroll/services/firebase/crash/crashlytics.dart';
import 'package:beat_scroll/services/logging/app_log.dart';
import 'package:beat_scroll/services/logging/bloc_observer.dart';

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

  // 3. Device orientation & runApp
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
