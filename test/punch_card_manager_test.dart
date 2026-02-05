import 'package:flutter_test/flutter_test.dart';
import 'package:work_quest/controllers/punch_card_manager.dart';
import 'package:work_quest/models/badge.dart';
import 'package:work_quest/models/badge_enums.dart';
import 'package:work_quest/models/punch_card.dart';

void main() {
  group('PunchCardManager', () {
    late PunchCardManager manager;

    setUp(() {
      manager = PunchCardManager();
    });

    group('getCurrentWeekCard', () {
      test('should create new card when existingCard is null', () {
        final card = manager.getCurrentWeekCard(null);

        expect(card.slots.isEmpty, true);
        expect(card.filledCount, 0);
        expect(card.weekStartDate.weekday, 1); // Monday
      });

      test('should return existing card when no reset needed', () {
        // 今週の月曜日を取得
        final now = DateTime.now();
        final mondayDate = now.subtract(Duration(days: now.weekday - 1));
        final mondayStart = DateTime(
          mondayDate.year,
          mondayDate.month,
          mondayDate.day,
        );

        final existingCard = PunchCard(
          weekStartDate: mondayStart,
          slots: const [],
          filledCount: 0,
        );

        final card = manager.getCurrentWeekCard(existingCard);

        expect(card, existingCard);
      });

      test('should create new card when reset is needed', () {
        final oldMondayDate = DateTime(2026, 1, 12); // Old Monday
        final existingCard = PunchCard(
          weekStartDate: oldMondayDate,
          slots: const [],
          filledCount: 0,
        );

        // getCurrentWeekCard checks needsReset
        final card = manager.getCurrentWeekCard(existingCard);

        // A new card should be created
        expect(card.weekStartDate.isAfter(oldMondayDate), true);
      });
    });

    group('addBadgeToCard', () {
      test('should add badge to empty card', () {
        final card = PunchCard(
          weekStartDate: DateTime(2026, 1, 19),
          slots: const [],
          filledCount: 0,
        );

        final badge = Badge(
          id: 'badge_001',
          type: BadgeType.dailyWorker,
          rank: BadgeRank.bronze,
          acquiredDate: DateTime.now(),
          acquiredCount: 1,
        );

        final updatedCard = manager.addBadgeToCard(card, badge);

        expect(updatedCard.slots.length, 1);
        expect(updatedCard.filledCount, 1);
        expect(updatedCard.slots[0].badgeId, 'badge_001');
        expect(updatedCard.slots[0].badgeType, BadgeType.dailyWorker);
        expect(updatedCard.slots[0].rank, BadgeRank.bronze);
      });

      test('should add multiple badges sequentially', () {
        var card = PunchCard(
          weekStartDate: DateTime(2026, 1, 19),
          slots: const [],
          filledCount: 0,
        );

        // Add first badge
        final badge1 = Badge(
          id: 'badge_001',
          type: BadgeType.dailyWorker,
          rank: BadgeRank.bronze,
          acquiredDate: DateTime.now(),
          acquiredCount: 1,
        );
        card = manager.addBadgeToCard(card, badge1);

        // Add second badge
        final badge2 = Badge(
          id: 'badge_002',
          type: BadgeType.longTime,
          rank: BadgeRank.silver,
          acquiredDate: DateTime.now(),
          acquiredCount: 1,
        );
        card = manager.addBadgeToCard(card, badge2);

        expect(card.slots.length, 2);
        expect(card.filledCount, 2);
        expect(card.slots[0].badgeId, 'badge_001');
        expect(card.slots[1].badgeId, 'badge_002');
      });

      test('should not add badge when card is full', () {
        // Create a full card
        final slots = List.generate(15, (index) {
          return PunchCardSlot(
            badgeId: 'badge_$index',
            badgeType: BadgeType.dailyWorker,
            rank: BadgeRank.bronze,
            acquiredDate: DateTime(2026, 1, 19),
          );
        });

        final fullCard = PunchCard(
          weekStartDate: DateTime(2026, 1, 19),
          slots: slots,
          filledCount: 15,
        );

        final badge = Badge(
          id: 'badge_extra',
          type: BadgeType.longTime,
          rank: BadgeRank.gold,
          acquiredDate: DateTime.now(),
          acquiredCount: 1,
        );

        final updatedCard = manager.addBadgeToCard(fullCard, badge);

        expect(updatedCard.slots.length, 15);
        expect(updatedCard.filledCount, 15);
        expect(updatedCard, fullCard);
      });

      test('should add up to 8 different badge types (one per type)', () {
        var card = PunchCard(
          weekStartDate: DateTime(2026, 1, 19),
          slots: const [],
          filledCount: 0,
        );

        // Add all 8 badge types
        final badgeTypes = BadgeType.values; // All 8 types

        for (int i = 0; i < badgeTypes.length; i++) {
          final badge = Badge(
            id: 'badge_$i',
            type: badgeTypes[i],
            rank: BadgeRank.bronze,
            acquiredDate: DateTime(2026, 1, 19 + i),
            acquiredCount: 1,
          );
          card = manager.addBadgeToCard(card, badge);
        }

        expect(card.filledCount, 8); // Maximum possible with 8 badge types
        expect(card.slots.length, 8);
      });
    });

    group('getWeeklyReset', () {
      test('should return next Monday when given a date in the week', () {
        final wednesday = DateTime(2026, 1, 21); // Wednesday
        final nextReset = manager.getWeeklyReset(wednesday);

        expect(nextReset.weekday, 1); // Monday
        expect(nextReset.isAfter(wednesday), true);
      });

      test('should return the following Monday from Monday', () {
        final monday = DateTime(2026, 1, 19); // Monday
        final nextReset = manager.getWeeklyReset(monday);

        expect(nextReset.weekday, 1); // Monday
        expect(nextReset.day, 26); // Next Monday
      });

      test('should reset time to 00:00 (UTC+9)', () {
        final someDate = DateTime(2026, 1, 21, 15, 30, 45); // Wed 15:30:45
        final nextReset = manager.getWeeklyReset(someDate);

        expect(nextReset.hour, 0);
        expect(nextReset.minute, 0);
        expect(nextReset.second, 0);
      });
    });

    group('needsReset', () {
      test('should return false for current week\'s card', () {
        // Get the current week's Monday
        final now = DateTime.now();
        final currentWeekStart = manager
            .getWeeklyReset(now)
            .subtract(const Duration(days: 7));

        // Card created at the start of current week should not need reset
        final needsReset = manager.needsReset(currentWeekStart);

        expect(needsReset, false);
      });

      test('should return true for old week\'s card', () {
        // Create a date from 2 weeks ago
        final twoWeeksAgo = DateTime.now().subtract(const Duration(days: 14));
        final oldWeekStart = manager
            .getWeeklyReset(twoWeeksAgo)
            .subtract(const Duration(days: 7));

        final needsReset = manager.needsReset(oldWeekStart);

        // Old card should need reset
        expect(needsReset, true);
      });
    });

    group('calculateBonusXp', () {
      test('should return correct XP for each slot', () {
        expect(manager.calculateBonusXp(1), 200);
        expect(manager.calculateBonusXp(2), 400);
        expect(manager.calculateBonusXp(3), 600);
        expect(manager.calculateBonusXp(4), 800);
        expect(manager.calculateBonusXp(5), 1000);
      });

      test('should return correct XP for mid-range slots', () {
        expect(manager.calculateBonusXp(10), 2500);
        expect(manager.calculateBonusXp(11), 3000);
        expect(manager.calculateBonusXp(12), 3500);
      });

      test('should return correct XP for last slot (15)', () {
        expect(manager.calculateBonusXp(15), 5000);
      });

      test('should return 0 for invalid filledCount (0)', () {
        expect(manager.calculateBonusXp(0), 0);
      });

      test('should return 0 for invalid filledCount (negative)', () {
        expect(manager.calculateBonusXp(-1), 0);
      });

      test('should return 0 for filledCount exceeding MAX_SLOTS', () {
        expect(manager.calculateBonusXp(16), 0);
        expect(manager.calculateBonusXp(100), 0);
      });

      test('bonusXpArray should have 15 elements', () {
        expect(PunchCardManager.bonusXpArray.length, 15);
      });

      test('bonusXpArray should be in ascending order', () {
        const array = PunchCardManager.bonusXpArray;
        for (int i = 0; i < array.length - 1; i++) {
          expect(array[i] < array[i + 1], true);
        }
      });
    });

    group('getBonusXpForSlot', () {
      test('should return correct XP for valid slot indices', () {
        expect(manager.getBonusXpForSlot(0), 200); // First slot
        expect(manager.getBonusXpForSlot(4), 1000); // Fifth slot
        expect(manager.getBonusXpForSlot(14), 5000); // Last slot (index 14)
      });

      test('should return 0 for negative slot index', () {
        expect(manager.getBonusXpForSlot(-1), 0);
      });

      test('should return 0 for slot index >= MAX_SLOTS', () {
        expect(manager.getBonusXpForSlot(15), 0);
        expect(manager.getBonusXpForSlot(100), 0);
      });
    });

    group('Card workflow integration', () {
      test('should create, add badges, and track filledCount correctly', () {
        var card = manager.getCurrentWeekCard(null);

        expect(card.filledCount, 0);
        expect(card.slots.isEmpty, true);

        // Add first badge
        final badge1 = Badge(
          id: 'b1',
          type: BadgeType.dailyWorker,
          rank: BadgeRank.bronze,
          acquiredDate: DateTime.now(),
          acquiredCount: 1,
        );
        card = manager.addBadgeToCard(card, badge1);

        expect(card.filledCount, 1);
        expect(manager.calculateBonusXp(card.filledCount), 200);

        // Add second badge
        final badge2 = Badge(
          id: 'b2',
          type: BadgeType.longTime,
          rank: BadgeRank.gold,
          acquiredDate: DateTime.now(),
          acquiredCount: 1,
        );
        card = manager.addBadgeToCard(card, badge2);

        expect(card.filledCount, 2);
        expect(manager.calculateBonusXp(card.filledCount), 400);
      });

      test('should handle complete workflow with multiple badges', () {
        var card = manager.getCurrentWeekCard(null);

        final badgeTypes = [
          BadgeType.dailyWorker,
          BadgeType.longTime,
          BadgeType.streak,
          BadgeType.multiTask,
        ];

        for (int i = 0; i < badgeTypes.length; i++) {
          final badge = Badge(
            id: 'badge_$i',
            type: badgeTypes[i],
            rank: BadgeRank.bronze,
            acquiredDate: DateTime.now(),
            acquiredCount: 1,
          );
          card = manager.addBadgeToCard(card, badge);
        }

        expect(card.filledCount, 4);
        expect(card.slots.length, 4);

        // Verify each badge was added
        for (int i = 0; i < 4; i++) {
          expect(card.slots[i].badgeType, badgeTypes[i]);
        }
      });
    });

    group('Edge cases and validations', () {
      test('should maintain original card reference property during add', () {
        final originalCard = PunchCard(
          weekStartDate: DateTime(2026, 1, 19),
          slots: const [],
          filledCount: 0,
        );

        final badge = Badge(
          id: 'test',
          type: BadgeType.dailyWorker,
          rank: BadgeRank.bronze,
          acquiredDate: DateTime.now(),
          acquiredCount: 1,
        );

        final newCard = manager.addBadgeToCard(originalCard, badge);

        // Original should not be modified
        expect(originalCard.filledCount, 0);
        expect(originalCard.slots.isEmpty, true);

        // New card should have the badge
        expect(newCard.filledCount, 1);
      });

      test('should handle badge type limit correctly (8 types max)', () {
        var card = PunchCard(
          weekStartDate: DateTime(2026, 1, 19),
          slots: const [],
          filledCount: 0,
        );

        final badgeTypes = BadgeType.values; // All 8 types

        // Add 7 badges (indices 0-6: all types except milestone)
        for (int i = 0; i < 7; i++) {
          final badge = Badge(
            id: 'b$i',
            type: badgeTypes[i],
            rank: BadgeRank.bronze,
            acquiredDate: DateTime(2026, 1, 19 + i),
            acquiredCount: 1,
          );
          card = manager.addBadgeToCard(card, badge);
        }

        expect(card.filledCount, 7);

        // Add 8th badge (milestone - index 7) - should succeed
        final badge8 = Badge(
          id: 'b7',
          type: BadgeType.milestone,
          rank: BadgeRank.bronze,
          acquiredDate: DateTime(2026, 1, 26),
          acquiredCount: 1,
        );
        card = manager.addBadgeToCard(card, badge8);

        expect(card.filledCount, 8);

        // Try adding extra badge of existing type with same date - should not add (duplicate)
        final badgeExtra = Badge(
          id: 'extra',
          type: BadgeType.dailyWorker,
          rank: BadgeRank.bronze,
          acquiredDate: DateTime(2026, 1, 19),
          acquiredCount: 1,
        );
        final sameCard = manager.addBadgeToCard(card, badgeExtra);

        expect(sameCard.filledCount, 8);
        expect(sameCard.slots.length, 8);
      });
    });

    group('Constants validation', () {
      test('RESET_DAY should be Monday (1)', () {
        expect(PunchCardManager.resetDay, 1);
      });

      test('RESET_TIME_UTC9 should be 0 (00:00)', () {
        expect(PunchCardManager.resetTimeUtc9, 0);
      });

      test('MAX_SLOTS should be 15', () {
        expect(PunchCardManager.maxSlots, 15);
      });

      test('bonusXpArray should have correct length', () {
        expect(PunchCardManager.bonusXpArray.length, PunchCardManager.maxSlots);
      });

      test('bonusXpArray values should match specification', () {
        final expected = [
          200,
          400,
          600,
          800,
          1000,
          1200,
          1500,
          1800,
          2100,
          2500,
          3000,
          3500,
          4000,
          4500,
          5000,
        ];
        expect(PunchCardManager.bonusXpArray, expected);
      });
    });
  });
}
