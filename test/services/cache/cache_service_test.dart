import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:beat_scroll/services/cache/cache_service.dart';
import 'package:beat_scroll/services/cache/ttl_cache.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TtlCache In-Memory Tier 1', () {
    late TtlCache<String, String> cache;

    setUp(() {
      cache = TtlCache<String, String>(
        defaultTtl: const Duration(milliseconds: 100),
      );
    });

    tearDown(() {
      cache.clear();
    });

    test('stores and retrieves value within TTL', () {
      cache.set('key1', 'value1');
      expect(cache.get('key1'), 'value1');
      expect(cache.containsKey('key1'), isTrue);
    });

    test('returns null and purges when TTL expires', () async {
      cache.set('key1', 'value1', ttl: const Duration(milliseconds: 50));
      expect(cache.get('key1'), 'value1');

      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(cache.get('key1'), isNull);
      expect(cache.containsKey('key1'), isFalse);
    });

    test('invalidate removes specific key', () {
      cache.set('key1', 'value1');
      cache.set('key2', 'value2');
      cache.invalidate('key1');

      expect(cache.get('key1'), isNull);
      expect(cache.get('key2'), 'value2');
    });

    test('clear removes all entries in this instance', () {
      cache.set('key1', 'value1');
      cache.set('key2', 'value2');
      cache.clear();

      expect(cache.get('key1'), isNull);
      expect(cache.get('key2'), isNull);
    });

    test('TtlCache.clearAll() purges all active instances', () {
      final cacheA = TtlCache<String, int>();
      final cacheB = TtlCache<String, String>();

      cacheA.set('num', 42);
      cacheB.set('str', 'hello');

      expect(cacheA.get('num'), 42);
      expect(cacheB.get('str'), 'hello');

      TtlCache.clearAll();

      expect(cacheA.get('num'), isNull);
      expect(cacheB.get('str'), isNull);
    });
  });

  group('CacheService Tier 2 & Delta Sync Coordinator', () {
    late CacheService service;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      service = CacheService.ins;
    });

    test('persists and retrieves lastSearchTime per collection', () async {
      final now = DateTime.now();
      expect(await service.getLastSearchTime('items'), isNull);

      await service.setLastSearchTime('items', now);
      final retrieved = await service.getLastSearchTime('items');

      expect(retrieved, isNotNull);
      expect(retrieved!.millisecondsSinceEpoch, now.millisecondsSinceEpoch);
    });

    test('clearLastSearchTime removes collection timestamp', () async {
      final now = DateTime.now();
      await service.setLastSearchTime('items', now);
      expect(await service.getLastSearchTime('items'), isNotNull);

      await service.clearLastSearchTime('items');
      expect(await service.getLastSearchTime('items'), isNull);
    });

    test(
      'getBufferedSearchTime applies clock skew overlap buffer correctly',
      () {
        final now = DateTime(2026, 10, 28, 12, 0, 0);
        final buffered = service.getBufferedSearchTime(
          now,
          buffer: const Duration(minutes: 1),
        );

        expect(buffered, DateTime(2026, 10, 28, 11, 59, 0));
      },
    );

    test('clearAll() removes all sync keys and purges TtlCache', () async {
      final testCache = TtlCache<String, String>();
      testCache.set('temp', 'session_data');

      await service.setLastSearchTime('items', DateTime.now());
      await service.setLastSearchTime('users', DateTime.now());

      expect(await service.getLastSearchTime('items'), isNotNull);
      expect(await service.getLastSearchTime('users'), isNotNull);
      expect(testCache.get('temp'), 'session_data');

      await service.clearAll();

      expect(await service.getLastSearchTime('items'), isNull);
      expect(await service.getLastSearchTime('users'), isNull);
      expect(testCache.get('temp'), isNull);
    });

    test('registerPurgeHandler invokes external purge handlers on clearAll', () async {
      var purgeCalled = false;
      CacheService.registerPurgeHandler(() async {
        purgeCalled = true;
      });

      await service.clearAll();

      expect(purgeCalled, isTrue);
      CacheService.resetPurgeHandlersForTesting();
    });
  });
}
