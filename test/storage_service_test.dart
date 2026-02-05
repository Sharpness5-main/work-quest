import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:work_quest/controllers/storage_service.dart';
import 'package:work_quest/models/badge.dart';
import 'package:work_quest/models/badge_enums.dart';
import 'package:work_quest/models/punch_card.dart';
import 'package:work_quest/models/user_progress.dart';
import 'package:work_quest/models/work_category.dart';
import 'package:work_quest/models/work_record.dart';

void main() {
  group('StorageService', () {
    late StorageService storageService;

    setUp(() async {
      // Mock SharedPreferences
      SharedPreferences.setMockInitialValues({});
      storageService = StorageService();
      await storageService.init();
    });

    group('WorkRecord Methods', () {
      test('should save and load empty record list', () async {
        final result = await storageService.saveRecords([]);
        expect(result, true);

        final loaded = await storageService.loadRecords();
        expect(loaded.isEmpty, true);
      });

      test('should save and load single work record', () async {
        final record = WorkRecord(
          id: 'rec_001',
          categoryId: 'cat_math',
          duration: 3600,
          timestamp: DateTime(2026, 1, 23, 10, 0),
          xpGained: 3600,
          memo: 'Linear Algebra',
        );

        final saveResult = await storageService.saveRecords([record]);
        expect(saveResult, true);

        final loaded = await storageService.loadRecords();
        expect(loaded.length, 1);
        expect(loaded[0].id, 'rec_001');
        expect(loaded[0].categoryId, 'cat_math');
        expect(loaded[0].duration, 3600);
        expect(loaded[0].memo, 'Linear Algebra');
      });

      test('should save and load multiple work records', () async {
        final records = [
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_math',
            duration: 3600,
            timestamp: DateTime(2026, 1, 23, 10, 0),
            xpGained: 3600,
          ),
          WorkRecord(
            id: 'rec_002',
            categoryId: 'cat_english',
            duration: 1800,
            timestamp: DateTime(2026, 1, 23, 14, 0),
            xpGained: 1800,
          ),
          WorkRecord(
            id: 'rec_003',
            categoryId: 'cat_programming',
            duration: 7200,
            timestamp: DateTime(2026, 1, 23, 16, 0),
            xpGained: 7200,
          ),
        ];

        final saveResult = await storageService.saveRecords(records);
        expect(saveResult, true);

        final loaded = await storageService.loadRecords();
        expect(loaded.length, 3);
        expect(loaded[0].categoryId, 'cat_math');
        expect(loaded[1].categoryId, 'cat_english');
        expect(loaded[2].categoryId, 'cat_programming');
      });

      test('should overwrite existing records', () async {
        final firstSet = [
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_math',
            duration: 3600,
            timestamp: DateTime(2026, 1, 23),
            xpGained: 3600,
          ),
        ];

        await storageService.saveRecords(firstSet);
        var loaded = await storageService.loadRecords();
        expect(loaded.length, 1);

        final secondSet = [
          WorkRecord(
            id: 'rec_002',
            categoryId: 'cat_english',
            duration: 1800,
            timestamp: DateTime(2026, 1, 23),
            xpGained: 1800,
          ),
          WorkRecord(
            id: 'rec_003',
            categoryId: 'cat_programming',
            duration: 7200,
            timestamp: DateTime(2026, 1, 23),
            xpGained: 7200,
          ),
        ];

        await storageService.saveRecords(secondSet);
        loaded = await storageService.loadRecords();
        expect(loaded.length, 2);
        expect(loaded[0].id, 'rec_002');
        expect(loaded[1].id, 'rec_003');
      });
    });

    group('WorkCategory Methods', () {
      test('should save and load empty category list', () async {
        final result = await storageService.saveCategories([]);
        expect(result, true);

        final loaded = await storageService.loadCategories();
        expect(loaded.isEmpty, true);
      });

      test('should save and load single category', () async {
        final category = WorkCategory(
          id: 'cat_001',
          name: 'Mathematics',
          createdAt: DateTime(2026, 1, 23),
        );

        final saveResult = await storageService.saveCategories([category]);
        expect(saveResult, true);

        final loaded = await storageService.loadCategories();
        expect(loaded.length, 1);
        expect(loaded[0].id, 'cat_001');
        expect(loaded[0].name, 'Mathematics');
      });

      test('should save and load multiple categories', () async {
        final categories = [
          WorkCategory(
            id: 'cat_001',
            name: 'Mathematics',
            createdAt: DateTime(2026, 1, 23),
          ),
          WorkCategory(
            id: 'cat_002',
            name: 'English',
            createdAt: DateTime(2026, 1, 23),
          ),
          WorkCategory(
            id: 'cat_003',
            name: 'Programming',
            createdAt: DateTime(2026, 1, 23),
          ),
          WorkCategory(
            id: 'cat_004',
            name: 'Physics',
            createdAt: DateTime(2026, 1, 23),
          ),
        ];

        final saveResult = await storageService.saveCategories(categories);
        expect(saveResult, true);

        final loaded = await storageService.loadCategories();
        expect(loaded.length, 4);
        expect(loaded[0].name, 'Mathematics');
        expect(loaded[3].name, 'Physics');
      });
    });

    group('UserProgress Methods', () {
      test('should return null for non-existent progress', () async {
        final loaded = await storageService.loadProgress();
        expect(loaded, isNull);
      });

      test('should save and load user progress', () async {
        final progress = UserProgress(
          xp: 5000,
          level: 5,
          consecutiveDays: 7,
          totalWorkTime: 86400,
          lastWorkDate: DateTime(2026, 1, 23),
        );

        final saveResult = await storageService.saveProgress(progress);
        expect(saveResult, true);

        final loaded = await storageService.loadProgress();
        expect(loaded, isNotNull);
        expect(loaded!.xp, 5000);
        expect(loaded.level, 5);
        expect(loaded.consecutiveDays, 7);
        expect(loaded.totalWorkTime, 86400);
      });

      test('should overwrite existing progress', () async {
        final firstProgress = UserProgress(
          xp: 1000,
          level: 1,
          consecutiveDays: 1,
          totalWorkTime: 3600,
          lastWorkDate: DateTime(2026, 1, 23),
        );

        await storageService.saveProgress(firstProgress);
        var loaded = await storageService.loadProgress();
        expect(loaded!.xp, 1000);

        final secondProgress = UserProgress(
          xp: 10000,
          level: 10,
          consecutiveDays: 30,
          totalWorkTime: 432000,
          lastWorkDate: DateTime(2026, 1, 23),
        );

        await storageService.saveProgress(secondProgress);
        loaded = await storageService.loadProgress();
        expect(loaded!.xp, 10000);
        expect(loaded.level, 10);
      });
    });

    group('Badge Methods', () {
      test('should save and load empty badge list', () async {
        final result = await storageService.saveBadges([]);
        expect(result, true);

        final loaded = await storageService.loadBadges();
        expect(loaded.isEmpty, true);
      });

      test('should save and load single badge', () async {
        final badge = Badge(
          id: 'badge_001',
          type: BadgeType.dailyWorker,
          rank: BadgeRank.bronze,
          acquiredDate: DateTime(2026, 1, 23),
          acquiredCount: 1,
        );

        final saveResult = await storageService.saveBadges([badge]);
        expect(saveResult, true);

        final loaded = await storageService.loadBadges();
        expect(loaded.length, 1);
        expect(loaded[0].id, 'badge_001');
        expect(loaded[0].type, BadgeType.dailyWorker);
        expect(loaded[0].rank, BadgeRank.bronze);
        expect(loaded[0].acquiredCount, 1);
      });

      test('should save and load multiple badges', () async {
        final badges = [
          Badge(
            id: 'badge_001',
            type: BadgeType.dailyWorker,
            rank: BadgeRank.bronze,
            acquiredDate: DateTime(2026, 1, 23),
            acquiredCount: 1,
          ),
          Badge(
            id: 'badge_002',
            type: BadgeType.longTime,
            rank: BadgeRank.silver,
            acquiredDate: DateTime(2026, 1, 23),
            acquiredCount: 2,
          ),
          Badge(
            id: 'badge_003',
            type: BadgeType.streak,
            rank: BadgeRank.gold,
            acquiredDate: DateTime(2026, 1, 20),
            acquiredCount: 1,
          ),
        ];

        final saveResult = await storageService.saveBadges(badges);
        expect(saveResult, true);

        final loaded = await storageService.loadBadges();
        expect(loaded.length, 3);
        expect(loaded[0].type, BadgeType.dailyWorker);
        expect(loaded[1].type, BadgeType.longTime);
        expect(loaded[2].type, BadgeType.streak);
      });

      test('should preserve badge rank information', () async {
        final badges = [
          Badge(
            id: 'b1',
            type: BadgeType.marathon,
            rank: BadgeRank.platinum,
            acquiredDate: DateTime(2026, 1, 23),
            acquiredCount: 1,
          ),
          Badge(
            id: 'b2',
            type: BadgeType.milestone,
            rank: BadgeRank.gold,
            acquiredDate: DateTime(2026, 1, 20),
            acquiredCount: 2,
          ),
        ];

        await storageService.saveBadges(badges);
        final loaded = await storageService.loadBadges();

        expect(loaded[0].rank, BadgeRank.platinum);
        expect(loaded[1].rank, BadgeRank.gold);
      });
    });

    group('PunchCard Methods', () {
      test('should return null for non-existent punch card', () async {
        final loaded = await storageService.loadPunchCard();
        expect(loaded, isNull);
      });

      test('should save and load empty punch card', () async {
        final punchCard = PunchCard(
          weekStartDate: DateTime(2026, 1, 19),
          slots: const [],
          filledCount: 0,
        );

        final saveResult = await storageService.savePunchCard(punchCard);
        expect(saveResult, true);

        final loaded = await storageService.loadPunchCard();
        expect(loaded, isNotNull);
        expect(loaded!.filledCount, 0);
        expect(loaded.slots.isEmpty, true);
      });

      test('should save and load punch card with slots', () async {
        final testDate = DateTime(2026, 1, 19);
        final slots = [
          PunchCardSlot(
            badgeId: 'badge_001',
            badgeType: BadgeType.dailyWorker,
            rank: BadgeRank.bronze,
            acquiredDate: testDate,
          ),
          PunchCardSlot(
            badgeId: 'badge_002',
            badgeType: BadgeType.longTime,
            rank: BadgeRank.silver,
            acquiredDate: testDate,
          ),
        ];

        final punchCard = PunchCard(
          weekStartDate: testDate,
          slots: slots,
          filledCount: 2,
        );

        final saveResult = await storageService.savePunchCard(punchCard);
        expect(saveResult, true);

        final loaded = await storageService.loadPunchCard();
        expect(loaded, isNotNull);
        expect(loaded!.filledCount, 2);
        expect(loaded.slots.length, 2);
        expect(loaded.slots[0].badgeId, 'badge_001');
        expect(loaded.slots[1].badgeType, BadgeType.longTime);
      });

      test('should save and load full punch card (15 slots)', () async {
        final testDate = DateTime(2026, 1, 19);
        final slots = List.generate(15, (index) {
          return PunchCardSlot(
            badgeId: 'badge_$index',
            badgeType: BadgeType.dailyWorker,
            rank: BadgeRank.bronze,
            acquiredDate: testDate,
          );
        });

        final punchCard = PunchCard(
          weekStartDate: DateTime(2026, 1, 19),
          slots: slots,
          filledCount: 15,
        );

        final saveResult = await storageService.savePunchCard(punchCard);
        expect(saveResult, true);

        final loaded = await storageService.loadPunchCard();
        expect(loaded, isNotNull);
        expect(loaded!.filledCount, 15);
        expect(loaded.slots.length, 15);
      });

      test('should overwrite existing punch card', () async {
        final firstCard = PunchCard(
          weekStartDate: DateTime(2026, 1, 19),
          slots: const [],
          filledCount: 0,
        );

        await storageService.savePunchCard(firstCard);
        var loaded = await storageService.loadPunchCard();
        expect(loaded!.filledCount, 0);

        final secondCard = PunchCard(
          weekStartDate: DateTime(2026, 1, 26),
          slots: [
            PunchCardSlot(
              badgeId: 'badge_new',
              badgeType: BadgeType.streak,
              rank: BadgeRank.gold,
              acquiredDate: DateTime(2026, 1, 26),
            ),
          ],
          filledCount: 1,
        );

        await storageService.savePunchCard(secondCard);
        loaded = await storageService.loadPunchCard();
        expect(loaded!.filledCount, 1);
        expect(loaded.weekStartDate.day, 26);
      });
    });

    group('clearAllData', () {
      test('should clear all stored data', () async {
        // Save all types of data
        await storageService.saveRecords([
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_math',
            duration: 3600,
            timestamp: DateTime(2026, 1, 23),
            xpGained: 3600,
          ),
        ]);

        await storageService.saveCategories([
          WorkCategory(
            id: 'cat_001',
            name: 'Mathematics',
            createdAt: DateTime(2026, 1, 23),
          ),
        ]);

        await storageService.saveProgress(
          UserProgress(
            xp: 5000,
            level: 5,
            consecutiveDays: 7,
            totalWorkTime: 86400,
            lastWorkDate: DateTime(2026, 1, 23),
          ),
        );

        await storageService.saveBadges([
          Badge(
            id: 'badge_001',
            type: BadgeType.dailyWorker,
            rank: BadgeRank.bronze,
            acquiredDate: DateTime(2026, 1, 23),
            acquiredCount: 1,
          ),
        ]);

        await storageService.savePunchCard(
          PunchCard(
            weekStartDate: DateTime(2026, 1, 19),
            slots: const [],
            filledCount: 0,
          ),
        );

        // Clear all
        final clearResult = await storageService.clearAllData();
        expect(clearResult, true);

        // Verify all are cleared
        final records = await storageService.loadRecords();
        final categories = await storageService.loadCategories();
        final progress = await storageService.loadProgress();
        final badges = await storageService.loadBadges();
        final punchCard = await storageService.loadPunchCard();

        expect(records.isEmpty, true);
        expect(categories.isEmpty, true);
        expect(progress, isNull);
        expect(badges.isEmpty, true);
        expect(punchCard, isNull);
      });
    });

    group('getStoredDataInfo', () {
      test('should return all false for empty storage', () async {
        final info = storageService.getStoredDataInfo();

        expect(info['hasRecords'], false);
        expect(info['hasCategories'], false);
        expect(info['hasProgress'], false);
        expect(info['hasBadges'], false);
        expect(info['hasPunchCard'], false);
      });

      test('should return true for stored data', () async {
        await storageService.saveRecords([
          WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_math',
            duration: 3600,
            timestamp: DateTime(2026, 1, 23),
            xpGained: 3600,
          ),
        ]);

        await storageService.saveProgress(
          UserProgress(
            xp: 5000,
            level: 5,
            consecutiveDays: 7,
            totalWorkTime: 86400,
            lastWorkDate: DateTime(2026, 1, 23),
          ),
        );

        final info = storageService.getStoredDataInfo();

        expect(info['hasRecords'], true);
        expect(info['hasProgress'], true);
        expect(info['hasCategories'], false);
        expect(info['hasBadges'], false);
        expect(info['hasPunchCard'], false);
      });
    });

    group('Data Persistence Across Multiple Calls', () {
      test(
        'should maintain data consistency across save/load cycles',
        () async {
          final originalRecord = WorkRecord(
            id: 'rec_001',
            categoryId: 'cat_math',
            duration: 3600,
            timestamp: DateTime(2026, 1, 23, 10, 0),
            xpGained: 3600,
            memo: 'Algebra',
          );

          // Save and load multiple times
          await storageService.saveRecords([originalRecord]);
          var loaded1 = await storageService.loadRecords();
          expect(loaded1[0].id, originalRecord.id);

          var loaded2 = await storageService.loadRecords();
          expect(loaded2[0].categoryId, originalRecord.categoryId);

          var loaded3 = await storageService.loadRecords();
          expect(loaded3[0].duration, originalRecord.duration);
          expect(loaded3[0].memo, originalRecord.memo);
        },
      );

      test(
        'should handle complex data with multiple concurrent operations',
        () async {
          final records = [
            WorkRecord(
              id: 'rec_001',
              categoryId: 'cat_math',
              duration: 3600,
              timestamp: DateTime(2026, 1, 23),
              xpGained: 3600,
            ),
          ];

          final categories = [
            WorkCategory(
              id: 'cat_001',
              name: 'Mathematics',
              createdAt: DateTime(2026, 1, 23),
            ),
          ];

          final progress = UserProgress(
            xp: 5000,
            level: 5,
            consecutiveDays: 7,
            totalWorkTime: 86400,
            lastWorkDate: DateTime(2026, 1, 23),
          );

          // Save all
          await storageService.saveRecords(records);
          await storageService.saveCategories(categories);
          await storageService.saveProgress(progress);

          // Load all
          final loadedRecords = await storageService.loadRecords();
          final loadedCategories = await storageService.loadCategories();
          final loadedProgress = await storageService.loadProgress();

          expect(loadedRecords.length, 1);
          expect(loadedCategories.length, 1);
          expect(loadedProgress, isNotNull);
        },
      );
    });
  });
}
