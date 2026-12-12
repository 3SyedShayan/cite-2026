import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:detox/configs/configs.dart';
import 'package:detox/services/firebase/crash/crashlytics.dart';
import 'package:detox/services/logging/app_log.dart';
import 'package:detox/services/logging/bloc_observer.dart';

class _TestCubit extends Cubit<int> {
  _TestCubit() : super(0);

  void triggerError(Object error, StackTrace stackTrace) {
    addError(error, stackTrace);
  }
}

void main() {
  group('EnhancedCrashlytics uninitialized safety', () {
    test('does not throw LateInitializationError before init', () async {
      expect(EnhancedCrashlytics.ins.isInitialized, isFalse);
      expect(() => EnhancedCrashlytics.ins.flog('breadcrumb'), returnsNormally);
      expect(
        () => EnhancedCrashlytics.ins.setCustomKey('k', 'v'),
        returnsNormally,
      );
      await expectLater(
        EnhancedCrashlytics.ins.recordNonFatalEvent(
          Exception('test'),
          StackTrace.current,
          reason: 'unit test',
        ),
        completes,
      );
      expect(
        () => 'error log before crashlytics init'.appLog(
          level: AppLogLevel.error,
          tag: 'TEST',
        ),
        returnsNormally,
      );
    });
  });

  group('Fault & splitError message preservation', () {
    test('strips standard Exception prefix while keeping colons in body', () {
      expect(
        'Exception: Google sign-in failed: invalid client'.splitError,
        'Google sign-in failed: invalid client',
      );
    });

    test('does not truncate PlatformException messages ending with colon', () {
      const raw = 'PlatformException(sign_in_failed, code: 10, details: )';
      expect(raw.splitError, raw);
      final fault = ExceptionFault<void>(Exception(raw), StackTrace.current);
      expect(fault.message, raw);
    });

    test('returns fallback for blank messages', () {
      expect('   '.splitError, 'Unknown error');
    });
  });

  group('BlocState fault lifecycle', () {
    test('sets fault on toFailed and clears stale fault on subsequent states', () {
      final initial = BlocState<String>();
      final fault = UnknownFault<String>('Network down', StackTrace.current);

      final failed = initial.toFailed(fault: fault);
      expect(failed.isFailed, isTrue);
      expect(failed.hasError, isTrue);
      expect(failed.errorMessage, 'Network down');

      final retrying = failed.toLoading();
      expect(retrying.isLoading, isTrue);
      expect(retrying.hasError, isFalse);
      expect(retrying.fault, isNull);

      final succeeded = failed.toSuccess(data: 'ok');
      expect(succeeded.isSuccess, isTrue);
      expect(succeeded.hasError, isFalse);
      expect(succeeded.fault, isNull);

      final reset = failed.toDefault();
      expect(reset.isDefault, isTrue);
      expect(reset.hasError, isFalse);
      expect(reset.fault, isNull);
    });
  });

  group('HttpFault formatting', () {
    test('extracts nested Google Places error message instead of raw Map string', () {
      final response = http.Response(
        jsonEncode({
          'error': {
            'code': 403,
            'message': 'API key expired',
            'status': 'PERMISSION_DENIED',
          },
        }),
        403,
      );

      final fault = HttpFault<void>.fromResponse(response, StackTrace.current);
      expect(fault.message, 'API key expired');
    });

    test('maps low-level socket ClientException to friendly network message', () {
      final ex = http.ClientException(
        'Failed host lookup: places.googleapis.com',
        Uri.parse('https://places.googleapis.com/v1/places:searchNearby'),
      );

      final fault = HttpFault<void>.fromClientException(ex, StackTrace.current);
      expect(
        fault.message,
        'Network error. Please check your internet connection and try again.',
      );
    });
  });

  group('AppBlocObserver', () {
    test('handles cubit errors without throwing when Crashlytics is uninitialized', () {
      final previousObserver = Bloc.observer;
      Bloc.observer = const AppBlocObserver();
      final cubit = _TestCubit();

      addTearDown(() async {
        await cubit.close();
        Bloc.observer = previousObserver;
      });

      expect(
        () => cubit.triggerError(StateError('boom'), StackTrace.current),
        returnsNormally,
      );
    });
  });
}
