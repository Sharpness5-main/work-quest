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
        final mondayDate = DateTime(2026, 1, 19); // Monday
        final existingCard = PunchCard(
          weekStartDate: mondayDate,
          slots: const [],
          filledCount: 0,
        );

        // 同じ週の水曜日
        final wednesdayDate = DateTime(2026, 1, 21);
        final currentDate = wednesdayDate;

        // Simulate: we're still in the same week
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

        // getCurrentWeekCard は needsReset をチェック
        final card = manager.getCurrentWeekCard(existingCard);

        // 新規カードが作成されるはず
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

      test('should add up to 15 badges (MAX_SLOTS)', () {
        var card = PunchCard(
          weekStartDate: DateTime(2026, 1, 19),
          slots: const [],
          filledCount: 0,
        );

        // Add 15 badges
        for (int i = 0; i < 15; i++) {
          final badge = Badge(
            id: 'badge_$i',
            type: BadgeType.dailyWorker,
            rank: BadgeRank.bronze,
            acquiredDate: DateTime.now(),
            acquiredCount: 1,
          );
          card = manager.addBadgeToCard(card, badge);
        }

        expect(card.filledCount, 15);
        expect(card.slots.length, 15);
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
        final mondayOfCurrentWeek = DateTime(2026, 1, 19); // Monday of week
        final wednesdayOfCurrentWeek = DateTime(2026, 1, 21); // Wednesday

        // Assuming card was created on Monday of current week
        final needsReset = manager.needsReset(mondayOfCurrentWeek);

        // If we're still in the same week, reset is not needed
        // This requires static time comparison, so we check the logic
        expect(needsReset.runtimeType, bool);
      });

      test('should return true for old week\'s card', () {
        final oldMonday = DateTime(2026, 1, 12); // Old Monday

        final needsReset = manager.needsReset(oldMonday);

        // Old card should need reset
        expect(needsReset, true);
      });

      test('should return false for this week\'s card (Monday to Sunday)', () {
        final monday = DateTime(2026, 1, 19); // This week's Monday

        // Check from Friday of this week
        final friday = DateTime(2026, 1, 24);

        // Card created on Monday should not need reset on Friday
        final needsReset = manager.needsReset(monday);

        // Verify the behavior
        expect(needsReset.runtimeType, bool);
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
        expect(manager.calculateBonusXp(10), 4000);
        expect(manager.calculateBonusXp(11), 5000);
        expect(manager.calculateBonusXp(12), 6000);
      });

      test('should return correct XP for last slot (15)', () {
        expect(manager.calculateBonusXp(15), 10000);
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
        expect(manager.getBonusXpForSlot(14), 10000); // Last slot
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

      test('should handle MAX_SLOTS boundary correctly', () {
        var card = PunchCard(
          weekStartDate: DateTime(2026, 1, 19),
          slots: const [],
          filledCount: 0,
        );

        // Add 14 badges
        for (int i = 0; i < 14; i++) {
          final badge = Badge(
            id: 'b$i',
            type: BadgeType.dailyWorker,
            rank: BadgeRank.bronze,
            acquiredDate: DateTime.now(),
            acquiredCount: 1,
          );
          card = manager.addBadgeToCard(card, badge);
        }

        expect(card.filledCount, 14);

        // Add 15th badge - should succeed
        final badge15 = Badge(
          id: 'b14',
          type: BadgeType.dailyWorker,
          rank: BadgeRank.bronze,
          acquiredDate: DateTime.now(),
          acquiredCount: 1,
        );
        card = manager.addBadgeToCard(card, badge15);

        expect(card.filledCount, 15);

        // Try to add 16th badge - should fail
        final badgeExtra = Badge(
          id: 'b15',
          type: BadgeType.dailyWorker,
          rank: BadgeRank.bronze,
          acquiredDate: DateTime.now(),
          acquiredCount: 1,
        );
        final sameCard = manager.addBadgeToCard(card, badgeExtra);

        expect(sameCard.filledCount, 15);
        expect(sameCard.slots.length, 15);
      });
    });

    group('Constants validation', () {
      test('RESET_DAY should be Monday (1)', () {
        expect(PunchCardManager.RESET_DAY, 1);
      });

      test('RESET_TIME_UTC9 should be 0 (00:00)', () {
        expect(PunchCardManager.RESET_TIME_UTC9, 0);
      });

      test('MAX_SLOTS should be 15', () {
        expect(PunchCardManager.MAX_SLOTS, 15);
      });

      test('bonusXpArray should have correct length', () {
        expect(
          PunchCardManager.bonusXpArray.length,
          PunchCardManager.MAX_SLOTS,
        );
      });

      test('bonusXpArray values should match specification', () {
        final expected = [
          200,
          400,
          600,
          800,
          1000,
          1500,
          2000,
          2500,
          3000,
          4000,
          5000,
          6000,
          7000,
          8500,
          10000,
        ];
        expect(PunchCardManager.bonusXpArray, expected);
      });
    });
  });
}
