import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:work_quest/models/work_record.dart';
import 'package:work_quest/providers/storage_provider.dart';
import 'package:work_quest/providers/work_record_provider.dart';

void main() {
  group('WorkRecordProvider', () {
    late ProviderContainer container;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    group('workRecordsProvider', () {
      test('should load empty list on first launch', () async {
        final records = await container.read(workRecordsProvider.future);

        expect(records, isEmpty);
      });

      test('should return AsyncLoading initially', () {
        final asyncValue = container.read(workRecordsProvider);

        expect(asyncValue, isA<AsyncLoading>());
      });

      test('should return AsyncData after loading', () async {
        await container.read(workRecordsProvider.future);

        final asyncValue = container.read(workRecordsProvider);

        expect(asyncValue, isA<AsyncData<List<WorkRecord>>>());
      });
    });

    group('WorkRecordsNotifier.addWorkRecord', () {
      test('should add a work record successfully', () async {
        final notifier = container.read(workRecordsProvider.notifier);
        final record = WorkRecord(
          id: 'rec_001',
          categoryId: 'cat_programming',
          duration: 3600,
          timestamp: DateTime(2026, 1, 26, 10, 0),
          xpGained: 3600,
        );

        await notifier.addWorkRecord(record);

        final records = await container.read(workRecordsProvider.future);
        expect(records.length, 1);
        expect(records[0].id, 'rec_001');
        expect(records[0].duration, 3600);
        expect(records[0].xpGained, 3600);
      });

      test('should add multiple work records', () async {
        final notifier = container.read(workRecordsProvider.notifier);

        await notifier.addWorkRecord(
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_programming',
            duration: 3600,
            timestamp: DateTime(2026, 1, 26, 10, 0),
            xpGained: 3600,
          ),
        );

        await notifier.addWorkRecord(
          WorkRecord(
            id: 'rec_002',
            categoryId: 'cat_math',
            duration: 1800,
            timestamp: DateTime(2026, 1, 26, 14, 0),
            xpGained: 1800,
          ),
        );

        final records = await container.read(workRecordsProvider.future);
        expect(records.length, 2);
      });

      test('should add work record with memo', () async {
        final notifier = container.read(workRecordsProvider.notifier);

        await notifier.addWorkRecord(
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_programming',
            duration: 3600,
            timestamp: DateTime(2026, 1, 26, 10, 0),
            xpGained: 3600,
            memo: 'Completed chapter 5',
          ),
        );

        final records = await container.read(workRecordsProvider.future);
        expect(records[0].memo, 'Completed chapter 5');
      });

      test('should persist records to storage', () async {
        final notifier = container.read(workRecordsProvider.notifier);

        await notifier.addWorkRecord(
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_programming',
            duration: 3600,
            timestamp: DateTime(2026, 1, 26, 10, 0),
            xpGained: 3600,
          ),
        );

        // Verify persistence
        final storageService = await container.read(
          storageServiceProvider.future,
        );
        final loaded = await storageService.loadRecords();

        expect(loaded.length, 1);
        expect(loaded[0].id, 'rec_001');
      });
    });

    group('WorkRecordsNotifier.updateWorkRecord', () {
      test('should update an existing work record', () async {
        final notifier = container.read(workRecordsProvider.notifier);

        // Add record first
        await notifier.addWorkRecord(
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_programming',
            duration: 3600,
            timestamp: DateTime(2026, 1, 26, 10, 0),
            xpGained: 3600,
          ),
        );

        // Update it
        await notifier.updateWorkRecord(
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_programming',
            duration: 7200, // Changed
            timestamp: DateTime(2026, 1, 26, 10, 0),
            xpGained: 7200, // Changed
            memo: 'Extended session', // Added
          ),
        );

        final records = await container.read(workRecordsProvider.future);
        expect(records.length, 1);
        expect(records[0].duration, 7200);
        expect(records[0].xpGained, 7200);
        expect(records[0].memo, 'Extended session');
      });

      test('should update category of work record', () async {
        final notifier = container.read(workRecordsProvider.notifier);

        await notifier.addWorkRecord(
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_programming',
            duration: 3600,
            timestamp: DateTime(2026, 1, 26, 10, 0),
            xpGained: 3600,
          ),
        );

        await notifier.updateWorkRecord(
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_math', // Changed category
            duration: 3600,
            timestamp: DateTime(2026, 1, 26, 10, 0),
            xpGained: 3600,
          ),
        );

        final records = await container.read(workRecordsProvider.future);
        expect(records[0].categoryId, 'cat_math');
      });

      test('should handle updating non-existent record silently', () async {
        final notifier = container.read(workRecordsProvider.notifier);

        await notifier.addWorkRecord(
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_programming',
            duration: 3600,
            timestamp: DateTime(2026, 1, 26, 10, 0),
            xpGained: 3600,
          ),
        );

        // Try to update non-existent record
        await notifier.updateWorkRecord(
          WorkRecord(
            id: 'non_existent',
            categoryId: 'cat_programming',
            duration: 7200,
            timestamp: DateTime(2026, 1, 26, 10, 0),
            xpGained: 7200,
          ),
        );

        final records = await container.read(workRecordsProvider.future);
        expect(records.length, 1);
        expect(records[0].id, 'rec_001');
        expect(records[0].duration, 3600); // Unchanged
      });

      test('should persist update to storage', () async {
        final notifier = container.read(workRecordsProvider.notifier);

        await notifier.addWorkRecord(
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_programming',
            duration: 3600,
            timestamp: DateTime(2026, 1, 26, 10, 0),
            xpGained: 3600,
          ),
        );

        await notifier.updateWorkRecord(
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_programming',
            duration: 7200,
            timestamp: DateTime(2026, 1, 26, 10, 0),
            xpGained: 7200,
          ),
        );

        // Verify persistence
        final storageService = await container.read(
          storageServiceProvider.future,
        );
        final loaded = await storageService.loadRecords();

        expect(loaded[0].duration, 7200);
      });
    });

    group('WorkRecordsNotifier.deleteWorkRecord', () {
      test('should delete an existing work record', () async {
        final notifier = container.read(workRecordsProvider.notifier);

        await notifier.addWorkRecord(
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_programming',
            duration: 3600,
            timestamp: DateTime(2026, 1, 26, 10, 0),
            xpGained: 3600,
          ),
        );

        await notifier.addWorkRecord(
          WorkRecord(
            id: 'rec_002',
            categoryId: 'cat_math',
            duration: 1800,
            timestamp: DateTime(2026, 1, 26, 14, 0),
            xpGained: 1800,
          ),
        );

        await notifier.deleteWorkRecord('rec_001');

        final records = await container.read(workRecordsProvider.future);
        expect(records.length, 1);
        expect(records[0].id, 'rec_002');
      });

      test('should handle deleting non-existent record silently', () async {
        final notifier = container.read(workRecordsProvider.notifier);

        await notifier.addWorkRecord(
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_programming',
            duration: 3600,
            timestamp: DateTime(2026, 1, 26, 10, 0),
            xpGained: 3600,
          ),
        );

        await notifier.deleteWorkRecord('non_existent');

        final records = await container.read(workRecordsProvider.future);
        expect(records.length, 1);
      });

      test('should persist deletion to storage', () async {
        final notifier = container.read(workRecordsProvider.notifier);

        await notifier.addWorkRecord(
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_programming',
            duration: 3600,
            timestamp: DateTime(2026, 1, 26, 10, 0),
            xpGained: 3600,
          ),
        );

        await notifier.deleteWorkRecord('rec_001');

        // Verify persistence
        final storageService = await container.read(
          storageServiceProvider.future,
        );
        final loaded = await storageService.loadRecords();

        expect(loaded, isEmpty);
      });
    });

    group('State consistency', () {
      test('should maintain correct state after multiple operations', () async {
        final notifier = container.read(workRecordsProvider.notifier);

        // Add records
        await notifier.addWorkRecord(
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_a',
            duration: 1000,
            timestamp: DateTime(2026, 1, 26, 10, 0),
            xpGained: 1000,
          ),
        );
        await notifier.addWorkRecord(
          WorkRecord(
            id: 'rec_002',
            categoryId: 'cat_b',
            duration: 2000,
            timestamp: DateTime(2026, 1, 26, 11, 0),
            xpGained: 2000,
          ),
        );

        // Update one
        await notifier.updateWorkRecord(
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_a',
            duration: 1500,
            timestamp: DateTime(2026, 1, 26, 10, 0),
            xpGained: 1500,
          ),
        );

        // Add another
        await notifier.addWorkRecord(
          WorkRecord(
            id: 'rec_003',
            categoryId: 'cat_c',
            duration: 3000,
            timestamp: DateTime(2026, 1, 26, 12, 0),
            xpGained: 3000,
          ),
        );

        // Delete one
        await notifier.deleteWorkRecord('rec_002');

        final records = await container.read(workRecordsProvider.future);
        expect(records.length, 2);
        expect(records[0].id, 'rec_001');
        expect(records[0].duration, 1500);
        expect(records[1].id, 'rec_003');
      });
    });
  });
}
