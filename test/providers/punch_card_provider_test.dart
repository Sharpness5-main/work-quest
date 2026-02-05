import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:work_quest/controllers/punch_card_manager.dart';
import 'package:work_quest/models/badge.dart';
import 'package:work_quest/models/badge_enums.dart';
import 'package:work_quest/models/punch_card.dart';
import 'package:work_quest/providers/punch_card_provider.dart';
import 'package:work_quest/providers/storage_provider.dart';

void main() {
  group('PunchCardProvider', () {
    late ProviderContainer container;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    group('punchCardManagerProvider', () {
      test('should provide PunchCardManager instance', () {
        final manager = container.read(punchCardManagerProvider);

        expect(manager, isA<PunchCardManager>());
      });

      test('should return same instance on multiple reads', () {
        final manager1 = container.read(punchCardManagerProvider);
        final manager2 = container.read(punchCardManagerProvider);

        expect(identical(manager1, manager2), true);
      });
    });

    group('punchCardProvider', () {
      test('should create new punch card on first launch', () async {
        final punchCard = await container.read(punchCardProvider.future);

        expect(punchCard, isNotNull);
        expect(punchCard.filledCount, 0);
        expect(punchCard.slots, isEmpty);
        expect(punchCard.weekStartDate, isNotNull);
      });

      test('should return AsyncLoading initially', () {
        final asyncValue = container.read(punchCardProvider);

        expect(asyncValue, isA<AsyncLoading>());
      });

      test('should return AsyncData after loading', () async {
        await container.read(punchCardProvider.future);

        final asyncValue = container.read(punchCardProvider);

        expect(asyncValue, isA<AsyncData<PunchCard>>());
      });

      test('weekStartDate should be a Monday', () async {
        final punchCard = await container.read(punchCardProvider.future);

        // Monday = 1 in Dart
        expect(punchCard.weekStartDate.weekday, DateTime.monday);
      });
    });

    group('currentWeekPunchCardProvider', () {
      test('should return punch card when data is available', () async {
        await container.read(punchCardProvider.future);

        final currentCard = container.read(currentWeekPunchCardProvider);

        expect(currentCard, isNotNull);
      });

      test('should return null when punchCardProvider is loading', () {
        final currentCard = container.read(currentWeekPunchCardProvider);

        expect(currentCard, isNull);
      });

      test('should return same data as punchCardProvider', () async {
        final punchCard = await container.read(punchCardProvider.future);
        final currentCard = container.read(currentWeekPunchCardProvider);

        expect(currentCard!.weekStartDate, punchCard.weekStartDate);
        expect(currentCard.filledCount, punchCard.filledCount);
      });
    });

    group('PunchCardNotifier.updatePunchCard', () {
      test('should update punch card directly', () async {
        final notifier = container.read(punchCardProvider.notifier);
        await container.read(punchCardProvider.future);

        final newCard = PunchCard(
          weekStartDate: DateTime(2026, 1, 20), // Monday
          slots: [
            PunchCardSlot(
              badgeId: 'badge_001',
              badgeType: BadgeType.dailyWorker,
              rank: BadgeRank.bronze,
              acquiredDate: DateTime(2026, 1, 20),
            ),
          ],
          filledCount: 1,
        );

        await notifier.updatePunchCard(newCard);

        final punchCard = await container.read(punchCardProvider.future);
        expect(punchCard.filledCount, 1);
        expect(punchCard.slots.length, 1);
      });

      test('should persist update to storage', () async {
        final notifier = container.read(punchCardProvider.notifier);
        await container.read(punchCardProvider.future);

        final newCard = PunchCard(
          weekStartDate: DateTime(2026, 1, 20),
          slots: [
            PunchCardSlot(
              badgeId: 'badge_001',
              badgeType: BadgeType.dailyWorker,
              rank: BadgeRank.bronze,
              acquiredDate: DateTime(2026, 1, 20),
            ),
          ],
          filledCount: 1,
        );

        await notifier.updatePunchCard(newCard);

        // Verify persistence
        final storageService = await container.read(
          storageServiceProvider.future,
        );
        final loaded = await storageService.loadPunchCard();

        expect(loaded!.filledCount, 1);
      });
    });

    group('PunchCardNotifier.resetPunchCardIfNeeded', () {
      test('should throw StateError when state is not loaded', () async {
        final notifier = container.read(punchCardProvider.notifier);
        // Don't wait for initialization

        expect(
          () => notifier.resetPunchCardIfNeeded(),
          throwsA(isA<StateError>()),
        );
      });

      test('should not reset if week has not changed', () async {
        final notifier = container.read(punchCardProvider.notifier);
        final initialCard = await container.read(punchCardProvider.future);

        await notifier.resetPunchCardIfNeeded();

        final currentCard = await container.read(punchCardProvider.future);
        expect(currentCard.weekStartDate, initialCard.weekStartDate);
      });
    });

    group('PunchCardNotifier.addBadgeToPunchCard', () {
      test('should add badge to punch card successfully', () async {
        final notifier = container.read(punchCardProvider.notifier);
        await container.read(punchCardProvider.future);

        final badge = Badge(
          id: 'badge_001',
          type: BadgeType.dailyWorker,
          rank: BadgeRank.bronze,
          acquiredDate: DateTime(2026, 1, 26),
          acquiredCount: 1,
        );

        final result = await notifier.addBadgeToPunchCard(badge);

        expect(result['success'], true);
        expect(result['slotIndex'], 0);
        expect(result['bonusXp'], isA<int>());

        final punchCard = await container.read(punchCardProvider.future);
        expect(punchCard.filledCount, 1);
        expect(punchCard.slots[0].badgeType, BadgeType.dailyWorker);
      });

      test('should return correct bonus XP for slot position', () async {
        final notifier = container.read(punchCardProvider.notifier);
        await container.read(punchCardProvider.future);

        // First badge
        final badge1 = Badge(
          id: 'badge_001',
          type: BadgeType.dailyWorker,
          rank: BadgeRank.bronze,
          acquiredDate: DateTime(2026, 1, 26),
          acquiredCount: 1,
        );
        final result1 = await notifier.addBadgeToPunchCard(badge1);

        // Bonus XP array: [200, 400, 600, ...]
        expect(result1['bonusXp'], 200);

        // Second badge
        final badge2 = Badge(
          id: 'badge_002',
          type: BadgeType.longTime,
          rank: BadgeRank.silver,
          acquiredDate: DateTime(2026, 1, 26),
          acquiredCount: 1,
        );
        final result2 = await notifier.addBadgeToPunchCard(badge2);

        expect(result2['bonusXp'], 400);
      });

      test('should add multiple badges', () async {
        final notifier = container.read(punchCardProvider.notifier);
        await container.read(punchCardProvider.future);

        for (int i = 0; i < 5; i++) {
          await notifier.addBadgeToPunchCard(
            Badge(
              id: 'badge_$i',
              type: BadgeType.values[i % BadgeType.values.length],
              rank: BadgeRank.bronze,
              acquiredDate: DateTime(2026, 1, 26),
              acquiredCount: 1,
            ),
          );
        }

        final punchCard = await container.read(punchCardProvider.future);
        expect(punchCard.filledCount, 5);
      });

      test('should fail when punch card is full', () async {
        final notifier = container.read(punchCardProvider.notifier);
        await container.read(punchCardProvider.future);

        // Fill all 15 slots
        for (int i = 0; i < 15; i++) {
          await notifier.addBadgeToPunchCard(
            Badge(
              id: 'badge_$i',
              type: BadgeType.values[i % BadgeType.values.length],
              rank: BadgeRank.bronze,
              acquiredDate: DateTime(2026, 1, 26),
              acquiredCount: 1,
            ),
          );
        }

        // Try to add one more
        final result = await notifier.addBadgeToPunchCard(
          Badge(
            id: 'badge_overflow',
            type: BadgeType.dailyWorker,
            rank: BadgeRank.bronze,
            acquiredDate: DateTime(2026, 1, 26),
            acquiredCount: 1,
          ),
        );

        expect(result['success'], false);
        expect(result['slotIndex'], isNull);
        expect(result['bonusXp'], 0);
      });

      test('should throw StateError when state is not loaded', () async {
        final notifier = container.read(punchCardProvider.notifier);
        // Don't wait for initialization

        final badge = Badge(
          id: 'badge_001',
          type: BadgeType.dailyWorker,
          rank: BadgeRank.bronze,
          acquiredDate: DateTime(2026, 1, 26),
          acquiredCount: 1,
        );

        expect(
          () => notifier.addBadgeToPunchCard(badge),
          throwsA(isA<StateError>()),
        );
      });

      test('should persist badge additions to storage', () async {
        final notifier = container.read(punchCardProvider.notifier);
        await container.read(punchCardProvider.future);

        await notifier.addBadgeToPunchCard(
          Badge(
            id: 'badge_001',
            type: BadgeType.dailyWorker,
            rank: BadgeRank.bronze,
            acquiredDate: DateTime(2026, 1, 26),
            acquiredCount: 1,
          ),
        );

        // Verify persistence
        final storageService = await container.read(
          storageServiceProvider.future,
        );
        final loaded = await storageService.loadPunchCard();

        expect(loaded!.filledCount, 1);
        expect(loaded.slots[0].badgeType, BadgeType.dailyWorker);
      });
    });

    group('State consistency', () {
      test('should maintain state after multiple operations', () async {
        final notifier = container.read(punchCardProvider.notifier);
        await container.read(punchCardProvider.future);

        // Add badges
        await notifier.addBadgeToPunchCard(
          Badge(
            id: 'badge_001',
            type: BadgeType.dailyWorker,
            rank: BadgeRank.bronze,
            acquiredDate: DateTime(2026, 1, 26),
            acquiredCount: 1,
          ),
        );

        await notifier.addBadgeToPunchCard(
          Badge(
            id: 'badge_002',
            type: BadgeType.longTime,
            rank: BadgeRank.silver,
            acquiredDate: DateTime(2026, 1, 26),
            acquiredCount: 1,
          ),
        );

        // Check reset
        await notifier.resetPunchCardIfNeeded();

        final punchCard = await container.read(punchCardProvider.future);
        expect(punchCard.filledCount, 2);
        expect(punchCard.slots.length, 2);
      });
    });
  });
}
