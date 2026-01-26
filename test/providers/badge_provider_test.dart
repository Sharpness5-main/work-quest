import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:work_quest/models/badge.dart';
import 'package:work_quest/models/badge_enums.dart';
import 'package:work_quest/providers/badge_provider.dart';
import 'package:work_quest/providers/storage_provider.dart';

void main() {
  group('BadgeProvider', () {
    late ProviderContainer container;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    group('badgesProvider', () {
      test('should load empty list on first launch', () async {
        final badges = await container.read(badgesProvider.future);

        expect(badges, isEmpty);
      });

      test('should return AsyncLoading initially', () {
        final asyncValue = container.read(badgesProvider);

        expect(asyncValue, isA<AsyncLoading>());
      });

      test('should return AsyncData after loading', () async {
        await container.read(badgesProvider.future);

        final asyncValue = container.read(badgesProvider);

        expect(asyncValue, isA<AsyncData<List<Badge>>>());
      });
    });

    group('allBadgesProvider', () {
      test('should return same value as badgesProvider', () async {
        await container.read(badgesProvider.future);

        final badges = container.read(badgesProvider);
        final allBadges = container.read(allBadgesProvider);

        expect(allBadges, badges);
      });

      test('should be AsyncValue wrapping List<Badge>', () async {
        await container.read(badgesProvider.future);

        final allBadges = container.read(allBadgesProvider);

        expect(allBadges, isA<AsyncValue<List<Badge>>>());
      });
    });

    group('BadgesNotifier.addBadge', () {
      test('should add a badge successfully', () async {
        final notifier = container.read(badgesProvider.notifier);
        final badge = Badge(
          id: 'badge_001',
          type: BadgeType.dailyWorker,
          rank: BadgeRank.bronze,
          acquiredDate: DateTime(2026, 1, 26),
          acquiredCount: 1,
        );

        await notifier.addBadge(badge);

        final badges = await container.read(badgesProvider.future);
        expect(badges.length, 1);
        expect(badges[0].id, 'badge_001');
        expect(badges[0].type, BadgeType.dailyWorker);
        expect(badges[0].rank, BadgeRank.bronze);
      });

      test('should add multiple badges', () async {
        final notifier = container.read(badgesProvider.notifier);

        await notifier.addBadge(
          Badge(
            id: 'badge_001',
            type: BadgeType.dailyWorker,
            rank: BadgeRank.bronze,
            acquiredDate: DateTime(2026, 1, 26),
            acquiredCount: 1,
          ),
        );

        await notifier.addBadge(
          Badge(
            id: 'badge_002',
            type: BadgeType.longTime,
            rank: BadgeRank.silver,
            acquiredDate: DateTime(2026, 1, 26),
            acquiredCount: 1,
          ),
        );

        await notifier.addBadge(
          Badge(
            id: 'badge_003',
            type: BadgeType.streak,
            rank: BadgeRank.gold,
            acquiredDate: DateTime(2026, 1, 26),
            acquiredCount: 1,
          ),
        );

        final badges = await container.read(badgesProvider.future);
        expect(badges.length, 3);
      });

      test('should persist badges to storage', () async {
        final notifier = container.read(badgesProvider.notifier);

        await notifier.addBadge(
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
        final loaded = await storageService.loadBadges();

        expect(loaded.length, 1);
        expect(loaded[0].id, 'badge_001');
      });
    });

    group('BadgesNotifier.updateBadgeCount', () {
      test('should create new badge when type/rank does not exist', () async {
        final notifier = container.read(badgesProvider.notifier);

        await notifier.updateBadgeCount(
          BadgeType.dailyWorker,
          BadgeRank.bronze,
        );

        final badges = await container.read(badgesProvider.future);
        expect(badges.length, 1);
        expect(badges[0].type, BadgeType.dailyWorker);
        expect(badges[0].rank, BadgeRank.bronze);
        expect(badges[0].acquiredCount, 1);
      });

      test('should increment count for existing badge', () async {
        final notifier = container.read(badgesProvider.notifier);

        await notifier.updateBadgeCount(
          BadgeType.dailyWorker,
          BadgeRank.bronze,
        );
        await notifier.updateBadgeCount(
          BadgeType.dailyWorker,
          BadgeRank.bronze,
        );
        await notifier.updateBadgeCount(
          BadgeType.dailyWorker,
          BadgeRank.bronze,
        );

        final badges = await container.read(badgesProvider.future);
        expect(badges.length, 1);
        expect(badges[0].acquiredCount, 3);
      });

      test('should handle different types separately', () async {
        final notifier = container.read(badgesProvider.notifier);

        await notifier.updateBadgeCount(
          BadgeType.dailyWorker,
          BadgeRank.bronze,
        );
        await notifier.updateBadgeCount(BadgeType.longTime, BadgeRank.bronze);
        await notifier.updateBadgeCount(
          BadgeType.dailyWorker,
          BadgeRank.bronze,
        );

        final badges = await container.read(badgesProvider.future);
        expect(badges.length, 2);

        final dailyWorker = badges.firstWhere(
          (b) => b.type == BadgeType.dailyWorker,
        );
        final longTime = badges.firstWhere((b) => b.type == BadgeType.longTime);

        expect(dailyWorker.acquiredCount, 2);
        expect(longTime.acquiredCount, 1);
      });

      test('should handle different ranks of same type separately', () async {
        final notifier = container.read(badgesProvider.notifier);

        await notifier.updateBadgeCount(BadgeType.longTime, BadgeRank.bronze);
        await notifier.updateBadgeCount(BadgeType.longTime, BadgeRank.silver);
        await notifier.updateBadgeCount(BadgeType.longTime, BadgeRank.gold);
        await notifier.updateBadgeCount(BadgeType.longTime, BadgeRank.bronze);

        final badges = await container.read(badgesProvider.future);
        expect(badges.length, 3);

        final bronze = badges.firstWhere(
          (b) => b.type == BadgeType.longTime && b.rank == BadgeRank.bronze,
        );
        expect(bronze.acquiredCount, 2);
      });

      test('should generate unique ID for new badges', () async {
        final notifier = container.read(badgesProvider.notifier);

        await notifier.updateBadgeCount(
          BadgeType.dailyWorker,
          BadgeRank.bronze,
        );
        await notifier.updateBadgeCount(BadgeType.longTime, BadgeRank.silver);

        final badges = await container.read(badgesProvider.future);

        // IDs should contain type and rank info
        expect(badges[0].id, contains('dailyWorker'));
        expect(badges[0].id, contains('bronze'));
        expect(badges[1].id, contains('longTime'));
        expect(badges[1].id, contains('silver'));
      });

      test('should persist badge count updates to storage', () async {
        final notifier = container.read(badgesProvider.notifier);

        await notifier.updateBadgeCount(
          BadgeType.dailyWorker,
          BadgeRank.bronze,
        );
        await notifier.updateBadgeCount(
          BadgeType.dailyWorker,
          BadgeRank.bronze,
        );

        // Verify persistence
        final storageService = await container.read(
          storageServiceProvider.future,
        );
        final loaded = await storageService.loadBadges();

        expect(loaded.length, 1);
        expect(loaded[0].acquiredCount, 2);
      });
    });

    group('All badge types', () {
      test('should handle all BadgeType values', () async {
        final notifier = container.read(badgesProvider.notifier);

        for (final type in BadgeType.values) {
          await notifier.updateBadgeCount(type, BadgeRank.bronze);
        }

        final badges = await container.read(badgesProvider.future);
        expect(badges.length, BadgeType.values.length);
      });

      test('should handle all BadgeRank values', () async {
        final notifier = container.read(badgesProvider.notifier);

        for (final rank in BadgeRank.values) {
          await notifier.updateBadgeCount(BadgeType.longTime, rank);
        }

        final badges = await container.read(badgesProvider.future);
        expect(badges.length, BadgeRank.values.length);
      });
    });

    group('State consistency', () {
      test('should maintain state after mixed operations', () async {
        final notifier = container.read(badgesProvider.notifier);

        // Add direct badge
        await notifier.addBadge(
          Badge(
            id: 'badge_direct',
            type: BadgeType.milestone,
            rank: BadgeRank.platinum,
            acquiredDate: DateTime(2026, 1, 26),
            acquiredCount: 1,
          ),
        );

        // Update badge counts
        await notifier.updateBadgeCount(
          BadgeType.dailyWorker,
          BadgeRank.bronze,
        );
        await notifier.updateBadgeCount(
          BadgeType.dailyWorker,
          BadgeRank.bronze,
        );
        await notifier.updateBadgeCount(BadgeType.streak, BadgeRank.silver);

        final badges = await container.read(badgesProvider.future);
        expect(badges.length, 3);

        final milestone = badges.firstWhere((b) => b.id == 'badge_direct');
        final dailyWorker = badges.firstWhere(
          (b) => b.type == BadgeType.dailyWorker,
        );
        final streak = badges.firstWhere((b) => b.type == BadgeType.streak);

        expect(milestone.acquiredCount, 1);
        expect(dailyWorker.acquiredCount, 2);
        expect(streak.acquiredCount, 1);
      });
    });
  });
}
