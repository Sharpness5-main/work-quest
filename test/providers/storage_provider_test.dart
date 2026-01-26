import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:work_quest/controllers/storage_service.dart';
import 'package:work_quest/providers/storage_provider.dart';

void main() {
  group('StorageProvider', () {
    late ProviderContainer container;

    setUp(() {
      // Mock SharedPreferences
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    group('storageServiceProvider', () {
      test('should initialize and return StorageService', () async {
        final storageService = await container.read(
          storageServiceProvider.future,
        );

        expect(storageService, isA<StorageService>());
      });

      test(
        'should return the same instance when read multiple times',
        () async {
          final service1 = await container.read(storageServiceProvider.future);
          final service2 = await container.read(storageServiceProvider.future);

          expect(identical(service1, service2), true);
        },
      );

      test('should be in loading state initially', () {
        final asyncValue = container.read(storageServiceProvider);

        expect(asyncValue, isA<AsyncLoading>());
      });

      test('should be in data state after initialization', () async {
        // Wait for initialization
        await container.read(storageServiceProvider.future);

        final asyncValue = container.read(storageServiceProvider);

        expect(asyncValue, isA<AsyncData<StorageService>>());
      });

      test(
        'should have functional StorageService after initialization',
        () async {
          final storageService = await container.read(
            storageServiceProvider.future,
          );

          // Test basic functionality
          final records = await storageService.loadRecords();
          expect(records, isEmpty);

          final categories = await storageService.loadCategories();
          expect(categories, isEmpty);
        },
      );
    });

    group('StorageServiceNotifier', () {
      test('build() should initialize StorageService', () async {
        final notifier = container.read(storageServiceProvider.notifier);

        expect(notifier, isA<StorageServiceNotifier>());

        final service = await container.read(storageServiceProvider.future);
        expect(service, isA<StorageService>());
      });
    });
  });
}
