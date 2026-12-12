import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/features/support/settings/repositories/settings_repo.dart';
import 'package:detox/features/support/settings/viewmodel/cubit.dart';

class _MockSettingsRepo extends Mock implements SettingsRepo {}

void main() {
  late _MockSettingsRepo repo;
  late SignOutCleanupRegistry cleanupRegistry;
  late Map<String, dynamic> localStore;

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() {
    repo = _MockSettingsRepo();
    cleanupRegistry = SignOutCleanupRegistry.forTesting();
    localStore = <String, dynamic>{
      'themeMode': 'system',
      'dailyGoalMinutes': 60,
      'remindersEnabled': false,
      'weekStartMonday': false,
      'progressRange': '1m',
    };

    when(() => repo.loadLocalPreferences()).thenAnswer(
      (_) async => Map<String, dynamic>.from(localStore),
    );
    when(() => repo.updateLocalPreferences(any())).thenAnswer((inv) async {
      final patch = inv.positionalArguments.first as Map<String, dynamic>;
      localStore.addAll(patch);
    });
    when(() => repo.clearLocalPreferences()).thenAnswer((_) async {
      localStore.remove('dailyGoalMinutes');
      localStore.remove('remindersEnabled');
      localStore.remove('weekStartMonday');
      localStore.remove('progressRange');
    });
    when(() => repo.observeSettings(any())).thenAnswer(
      (_) => const Stream.empty(),
    );
    when(() => repo.updateSettings(any(), any())).thenAnswer((_) async {});
  });

  group('SettingsCubit', () {
    test('persists themeMode across light, dark, and system', () async {
      final cubit = SettingsCubit(
        repo: repo,
        cleanupRegistry: cleanupRegistry,
      );
      addTearDown(cubit.close);
      await cubit.loadLocal();

      await cubit.setThemeMode('dark');
      expect(cubit.state.settings.themeMode, 'dark');
      expect(localStore['themeMode'], 'dark');

      await cubit.setThemeMode('light');
      expect(cubit.state.settings.themeMode, 'light');
      expect(localStore['themeMode'], 'light');

      await cubit.setThemeMode('invalid');
      expect(cubit.state.settings.themeMode, 'system');
      expect(localStore['themeMode'], 'system');
    });

    test('preserves themeMode across sign-out cleanup while resetting user-scoped prefs', () async {
      final cubit = SettingsCubit(
        repo: repo,
        cleanupRegistry: cleanupRegistry,
      );
      addTearDown(cubit.close);
      await cubit.loadLocal();

      await cubit.setThemeMode('dark');
      await cubit.setDailyGoalMinutes(90, 'uid_1');
      await cubit.setProgressRange('3m');
      expect(cubit.state.settings.dailyGoalMinutes, 90);
      expect(cubit.state.settings.progressRange, '3m');

      await cleanupRegistry.runPreSignOut();
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.settings.themeMode, 'dark');
      expect(cubit.state.settings.dailyGoalMinutes, 60);
      expect(cubit.state.settings.progressRange, '1m');
      verify(() => repo.clearLocalPreferences()).called(1);
    });
  });
}
