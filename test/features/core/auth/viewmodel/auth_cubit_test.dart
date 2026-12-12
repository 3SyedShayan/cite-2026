import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/auth/repositories/auth_repo.dart';
import 'package:detox/features/core/auth/viewmodel/cubit.dart';
import 'package:detox/services/fault/faults.dart';

class _MockAuthRepo extends Mock implements AuthRepo {}

class _FakeAnalyticsService extends AnalyticsService {
  _FakeAnalyticsService() : super.test(observer: NavigatorObserver());

  @override
  Future<void> identifyUser({
    required String uid,
    Map<String, String>? userProperties,
  }) async {}

  @override
  Future<void> clearUser() async {}

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async {}
}

void main() {
  late _MockAuthRepo repo;
  late SignOutCleanupRegistry cleanupRegistry;
  late _FakeAnalyticsService analytics;
  late StreamController<Map<String, dynamic>?> authStream;

  const userJson = <String, dynamic>{
    'uid': 'uid_123',
    'email': 'student@example.com',
    'displayName': 'Ada Lovelace',
    'photoUrl': null,
  };

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() {
    repo = _MockAuthRepo();
    cleanupRegistry = SignOutCleanupRegistry.forTesting();
    analytics = _FakeAnalyticsService();
    authStream = StreamController<Map<String, dynamic>?>.broadcast();

    when(() => repo.currentUser).thenReturn(null);
    when(() => repo.authStateChanges()).thenAnswer((_) => authStream.stream);
    when(() => repo.ensureUserProfile(any())).thenAnswer((_) async {});
  });

  tearDown(() async {
    await authStream.close();
  });

  Future<List<AuthState>> record(Future<void> Function(AuthCubit) act) async {
    final cubit = AuthCubit(
      repo: repo,
      cleanupRegistry: cleanupRegistry,
      analytics: analytics,
    );
    addTearDown(cubit.close);
    final states = <AuthState>[];
    final sub = cubit.stream.listen(states.add);
    await act(cubit);
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();
    return states;
  }

  group('AuthCubit', () {
    test('signInWithGoogle emits [loading, success] and ensures Firestore profile', () async {
      when(() => repo.signInWithGoogle()).thenAnswer((_) async => userJson);

      final states = await record((c) => c.signInWithGoogle());

      expect(states.first.login.isLoading, isTrue);
      expect(states.last.login.isSuccess, isTrue);
      expect(states.last.user?.uid, 'uid_123');
      verify(() => repo.ensureUserProfile(userJson)).called(1);
    });

    test('signInWithGoogle emits failed when sign-in is cancelled', () async {
      when(() => repo.signInWithGoogle()).thenThrow(
        const UnknownFault('Sign-in was cancelled.', StackTrace.empty),
      );

      final states = await record((c) => c.signInWithGoogle());

      expect(states.first.login.isLoading, isTrue);
      expect(states.last.login.isFailed, isTrue);
      expect(states.last.login.errorMessage, 'Sign-in was cancelled.');
      expect(states.last.user, isNull);
    });

    test('signOut runs pre-sign-out, repo signOut, and post-sign-out in strict order', () async {
      when(() => repo.currentUser).thenReturn(userJson);
      final callOrder = <String>[];

      cleanupRegistry.register(() {
        callOrder.add('pre');
      });
      when(() => repo.signOut()).thenAnswer((_) async {
        callOrder.add('repo_sign_out');
      });
      cleanupRegistry.registerPostSignOut(() {
        callOrder.add('post');
      });

      final states = await record((c) => c.signOut());

      expect(callOrder, ['pre', 'repo_sign_out', 'post']);
      expect(states.last.signOut.isSuccess, isTrue);
      expect(states.last.user, isNull);
    });
  });
}
