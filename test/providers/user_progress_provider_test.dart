import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:work_quest/models/user_progress.dart';
import 'package:work_quest/providers/storage_provider.dart';
import 'package:work_quest/providers/user_progress_provider.dart';

void main() {
  group('UserProgressProvider', () {
    late ProviderContainer container;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    group('userProgressProvider', () {
      test('should create default progress on first launch', () async {
        final progress = await container.read(userProgressProvider.future);

        expect(progress.xp, 0);
        expect(progress.level, 0);
        expect(progress.consecutiveDays, 0);
        expect(progress.totalWorkTime, 0);
        expect(progress.lastWorkDate, isNotNull);
      });

      test('should return AsyncLoading initially', () {
        final asyncValue = container.read(userProgressProvider);

        expect(asyncValue, isA<AsyncLoading>());
      });

      test('should return AsyncData after loading', () async {
        await container.read(userProgressProvider.future);

        final asyncValue = container.read(userProgressProvider);

        expect(asyncValue, isA<AsyncData<UserProgress>>());
      });

      test('should persist default progress to storage', () async {
        await container.read(userProgressProvider.future);

        // Verify persistence
        final storageService = await container.read(
          storageServiceProvider.future,
        );
        final loaded = await storageService.loadProgress();

        expect(loaded, isNotNull);
        expect(loaded!.xp, 0);
        expect(loaded.level, 0);
      });
    });

    group('UserProgressNotifier.updateProgress', () {
      test('should update progress directly', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        await notifier.updateProgress(
          UserProgress(
            xp: 5000,
            level: 2,
            consecutiveDays: 5,
            totalWorkTime: 36000,
            lastWorkDate: DateTime(2026, 1, 26),
          ),
        );

        final progress = await container.read(userProgressProvider.future);
        expect(progress.xp, 5000);
        expect(progress.level, 2);
        expect(progress.consecutiveDays, 5);
        expect(progress.totalWorkTime, 36000);
      });

      test('should persist update to storage', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        await notifier.updateProgress(
          UserProgress(
            xp: 10000,
            level: 3,
            consecutiveDays: 10,
            totalWorkTime: 72000,
            lastWorkDate: DateTime(2026, 1, 26),
          ),
        );

        // Verify persistence
        final storageService = await container.read(
          storageServiceProvider.future,
        );
        final loaded = await storageService.loadProgress();

        expect(loaded!.xp, 10000);
        expect(loaded.level, 3);
      });
    });

    group('UserProgressNotifier.addXp', () {
      test('should add XP to current progress', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        await notifier.addXp(1000);

        final progress = await container.read(userProgressProvider.future);
        expect(progress.xp, 1000);
      });

      test('should accumulate XP over multiple calls', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        await notifier.addXp(500);
        await notifier.addXp(300);
        await notifier.addXp(200);

        final progress = await container.read(userProgressProvider.future);
        expect(progress.xp, 1000);
      });

      test('should allow adding 0 XP', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        await notifier.addXp(1000);
        await notifier.addXp(0);

        final progress = await container.read(userProgressProvider.future);
        expect(progress.xp, 1000);
      });

      test('should throw ArgumentError for negative XP', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        expect(() => notifier.addXp(-100), throwsA(isA<ArgumentError>()));
      });

      test('should throw StateError when state is not loaded', () async {
        final notifier = container.read(userProgressProvider.notifier);
        // Don't wait for initialization

        // This will likely throw because state.value is null
        expect(() => notifier.addXp(100), throwsA(isA<StateError>()));
      });
    });

    group('UserProgressNotifier.levelUp', () {
      test('should update level', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        await notifier.levelUp(1);

        final progress = await container.read(userProgressProvider.future);
        expect(progress.level, 1);
      });

      test('should allow multiple level ups', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        await notifier.levelUp(1);
        await notifier.levelUp(2);
        await notifier.levelUp(5);

        final progress = await container.read(userProgressProvider.future);
        expect(progress.level, 5);
      });

      test('should throw ArgumentError for negative level', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        expect(() => notifier.levelUp(-1), throwsA(isA<ArgumentError>()));
      });

      test('should throw ArgumentError for level lower than current', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        await notifier.levelUp(5);

        expect(() => notifier.levelUp(3), throwsA(isA<ArgumentError>()));
      });

      test('should allow same level (no change)', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        await notifier.levelUp(3);
        await notifier.levelUp(3); // Same level

        final progress = await container.read(userProgressProvider.future);
        expect(progress.level, 3);
      });
    });

    group('UserProgressNotifier.updateStreak', () {
      test('should update consecutive days', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        await notifier.updateStreak(5, DateTime(2026, 1, 26));

        final progress = await container.read(userProgressProvider.future);
        expect(progress.consecutiveDays, 5);
        expect(progress.lastWorkDate, DateTime(2026, 1, 26));
      });

      test('should reset streak to 0', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        await notifier.updateStreak(10, DateTime(2026, 1, 25));
        await notifier.updateStreak(0, DateTime(2026, 1, 26));

        final progress = await container.read(userProgressProvider.future);
        expect(progress.consecutiveDays, 0);
      });

      test(
        'should throw ArgumentError for negative consecutive days',
        () async {
          final notifier = container.read(userProgressProvider.notifier);
          await container.read(userProgressProvider.future);

          expect(
            () => notifier.updateStreak(-1, DateTime(2026, 1, 26)),
            throwsA(isA<ArgumentError>()),
          );
        },
      );
    });

    group('UserProgressNotifier.addWorkTime', () {
      test('should add work time', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        await notifier.addWorkTime(3600); // 1 hour in seconds

        final progress = await container.read(userProgressProvider.future);
        expect(progress.totalWorkTime, 3600);
      });

      test('should accumulate work time', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        await notifier.addWorkTime(3600);
        await notifier.addWorkTime(1800);
        await notifier.addWorkTime(900);

        final progress = await container.read(userProgressProvider.future);
        expect(progress.totalWorkTime, 6300);
      });

      test('should allow adding 0 work time', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        await notifier.addWorkTime(3600);
        await notifier.addWorkTime(0);

        final progress = await container.read(userProgressProvider.future);
        expect(progress.totalWorkTime, 3600);
      });

      test('should throw ArgumentError for negative time', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        expect(() => notifier.addWorkTime(-100), throwsA(isA<ArgumentError>()));
      });
    });

    group('State consistency', () {
      test('should maintain all fields after multiple operations', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        await notifier.addXp(5000);
        await notifier.levelUp(2);
        await notifier.updateStreak(7, DateTime(2026, 1, 26));
        await notifier.addWorkTime(36000);
        await notifier.addXp(3000);

        final progress = await container.read(userProgressProvider.future);
        expect(progress.xp, 8000);
        expect(progress.level, 2);
        expect(progress.consecutiveDays, 7);
        expect(progress.totalWorkTime, 36000);
      });

      test('should persist all changes to storage', () async {
        final notifier = container.read(userProgressProvider.notifier);
        await container.read(userProgressProvider.future);

        await notifier.addXp(5000);
        await notifier.levelUp(2);
        await notifier.updateStreak(7, DateTime(2026, 1, 26));
        await notifier.addWorkTime(36000);

        // Verify persistence
        final storageService = await container.read(
          storageServiceProvider.future,
        );
        final loaded = await storageService.loadProgress();

        expect(loaded!.xp, 5000);
        expect(loaded.level, 2);
        expect(loaded.consecutiveDays, 7);
        expect(loaded.totalWorkTime, 36000);
      });
    });
  });
}
