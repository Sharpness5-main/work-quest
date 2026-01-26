import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:work_quest/models/work_category.dart';
import 'package:work_quest/providers/category_provider.dart';
import 'package:work_quest/providers/storage_provider.dart';

void main() {
  group('CategoryProvider', () {
    late ProviderContainer container;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    group('categoriesProvider', () {
      test('should load empty list on first launch', () async {
        final categories = await container.read(categoriesProvider.future);

        expect(categories, isEmpty);
      });

      test('should return AsyncLoading initially', () {
        final asyncValue = container.read(categoriesProvider);

        expect(asyncValue, isA<AsyncLoading>());
      });

      test('should return AsyncData after loading', () async {
        await container.read(categoriesProvider.future);

        final asyncValue = container.read(categoriesProvider);

        expect(asyncValue, isA<AsyncData<List<WorkCategory>>>());
      });
    });

    group('CategoriesNotifier.addCategory', () {
      test('should add a category successfully', () async {
        final notifier = container.read(categoriesProvider.notifier);
        final category = WorkCategory(
          id: 'cat_001',
          name: 'Programming',
          createdAt: DateTime(2026, 1, 26),
        );

        await notifier.addCategory(category);

        final categories = await container.read(categoriesProvider.future);
        expect(categories.length, 1);
        expect(categories[0].id, 'cat_001');
        expect(categories[0].name, 'Programming');
      });

      test('should add multiple categories', () async {
        final notifier = container.read(categoriesProvider.notifier);

        await notifier.addCategory(
          WorkCategory(
            id: 'cat_001',
            name: 'Programming',
            createdAt: DateTime(2026, 1, 26),
          ),
        );

        await notifier.addCategory(
          WorkCategory(
            id: 'cat_002',
            name: 'Math',
            createdAt: DateTime(2026, 1, 26),
          ),
        );

        await notifier.addCategory(
          WorkCategory(
            id: 'cat_003',
            name: 'English',
            createdAt: DateTime(2026, 1, 26),
          ),
        );

        final categories = await container.read(categoriesProvider.future);
        expect(categories.length, 3);
      });

      test('should persist categories to storage', () async {
        final notifier = container.read(categoriesProvider.notifier);
        await notifier.addCategory(
          WorkCategory(
            id: 'cat_001',
            name: 'Programming',
            createdAt: DateTime(2026, 1, 26),
          ),
        );

        // Verify persistence by loading from storage directly
        final storageService = await container.read(
          storageServiceProvider.future,
        );
        final loaded = await storageService.loadCategories();

        expect(loaded.length, 1);
        expect(loaded[0].id, 'cat_001');
      });

      test('should go through loading state during add', () async {
        final notifier = container.read(categoriesProvider.notifier);
        final states = <AsyncValue<List<WorkCategory>>>[];

        container.listen(categoriesProvider, (previous, next) {
          states.add(next);
        }, fireImmediately: true);

        // Wait for initial load
        await container.read(categoriesProvider.future);

        // Clear states and add category
        states.clear();
        await notifier.addCategory(
          WorkCategory(
            id: 'cat_001',
            name: 'Programming',
            createdAt: DateTime(2026, 1, 26),
          ),
        );

        // Should have loading -> data states
        expect(states.any((s) => s is AsyncLoading), true);
        expect(states.last, isA<AsyncData<List<WorkCategory>>>());
      });
    });

    group('CategoriesNotifier.deleteCategory', () {
      test('should delete an existing category', () async {
        final notifier = container.read(categoriesProvider.notifier);

        // Add categories first
        await notifier.addCategory(
          WorkCategory(
            id: 'cat_001',
            name: 'Programming',
            createdAt: DateTime(2026, 1, 26),
          ),
        );
        await notifier.addCategory(
          WorkCategory(
            id: 'cat_002',
            name: 'Math',
            createdAt: DateTime(2026, 1, 26),
          ),
        );

        // Delete one
        await notifier.deleteCategory('cat_001');

        final categories = await container.read(categoriesProvider.future);
        expect(categories.length, 1);
        expect(categories[0].id, 'cat_002');
      });

      test('should handle deleting non-existent category silently', () async {
        final notifier = container.read(categoriesProvider.notifier);

        await notifier.addCategory(
          WorkCategory(
            id: 'cat_001',
            name: 'Programming',
            createdAt: DateTime(2026, 1, 26),
          ),
        );

        // Try to delete non-existent category
        await notifier.deleteCategory('non_existent_id');

        final categories = await container.read(categoriesProvider.future);
        expect(categories.length, 1);
      });

      test('should persist deletion to storage', () async {
        final notifier = container.read(categoriesProvider.notifier);

        await notifier.addCategory(
          WorkCategory(
            id: 'cat_001',
            name: 'Programming',
            createdAt: DateTime(2026, 1, 26),
          ),
        );
        await notifier.deleteCategory('cat_001');

        // Verify persistence
        final storageService = await container.read(
          storageServiceProvider.future,
        );
        final loaded = await storageService.loadCategories();

        expect(loaded, isEmpty);
      });

      test('should delete all categories one by one', () async {
        final notifier = container.read(categoriesProvider.notifier);

        await notifier.addCategory(
          WorkCategory(
            id: 'cat_001',
            name: 'Programming',
            createdAt: DateTime(2026, 1, 26),
          ),
        );
        await notifier.addCategory(
          WorkCategory(
            id: 'cat_002',
            name: 'Math',
            createdAt: DateTime(2026, 1, 26),
          ),
        );

        await notifier.deleteCategory('cat_001');
        await notifier.deleteCategory('cat_002');

        final categories = await container.read(categoriesProvider.future);
        expect(categories, isEmpty);
      });
    });

    group('State consistency', () {
      test('should maintain state after multiple operations', () async {
        final notifier = container.read(categoriesProvider.notifier);

        // Add, delete, add sequence
        await notifier.addCategory(
          WorkCategory(
            id: 'cat_001',
            name: 'A',
            createdAt: DateTime(2026, 1, 26),
          ),
        );
        await notifier.addCategory(
          WorkCategory(
            id: 'cat_002',
            name: 'B',
            createdAt: DateTime(2026, 1, 26),
          ),
        );
        await notifier.deleteCategory('cat_001');
        await notifier.addCategory(
          WorkCategory(
            id: 'cat_003',
            name: 'C',
            createdAt: DateTime(2026, 1, 26),
          ),
        );

        final categories = await container.read(categoriesProvider.future);
        expect(categories.length, 2);
        expect(categories.map((c) => c.id).toList(), ['cat_002', 'cat_003']);
      });
    });
  });
}
