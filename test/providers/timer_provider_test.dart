import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:work_quest/providers/timer_provider.dart';

void main() {
  group('TimerProvider', () {
    late ProviderContainer container;
    // Subscription to keep the auto-dispose provider active during testing
    ProviderSubscription<TimerState>? subscription;

    setUp(() {
      container = ProviderContainer();
      // Listen to the provider to prevent it from being auto-disposed during tests
      subscription = container.listen(timerProvider, (_, __) {});
    });

    tearDown(() {
      subscription?.close();
      container.dispose();
    });

    group('timerProvider', () {
      test('should initialize with default state', () {
        final timerState = container.read(timerProvider);

        expect(timerState.elapsed, Duration.zero);
        expect(timerState.isRunning, false);
      });

      test('should return TimerState', () {
        final timerState = container.read(timerProvider);

        expect(timerState, isA<TimerState>());
      });
    });

    group('TimerState', () {
      test('should create with default values', () {
        const state = TimerState();

        expect(state.elapsed, Duration.zero);
        expect(state.isRunning, false);
      });

      test('should create with custom values', () {
        const state = TimerState(
          elapsed: Duration(seconds: 120),
          isRunning: true,
        );

        expect(state.elapsed, const Duration(seconds: 120));
        expect(state.isRunning, true);
      });

      test('copyWith should update elapsed', () {
        const original = TimerState(
          elapsed: Duration(seconds: 60),
          isRunning: false,
        );
        final copied = original.copyWith(elapsed: const Duration(seconds: 90));

        expect(copied.elapsed, const Duration(seconds: 90));
        expect(copied.isRunning, false);
      });

      test('copyWith should update isRunning', () {
        const original = TimerState(
          elapsed: Duration(seconds: 60),
          isRunning: false,
        );
        final copied = original.copyWith(isRunning: true);

        expect(copied.elapsed, const Duration(seconds: 60));
        expect(copied.isRunning, true);
      });

      test('copyWith should update both values', () {
        const original = TimerState();
        final copied = original.copyWith(
          elapsed: const Duration(seconds: 100),
          isRunning: true,
        );

        expect(copied.elapsed, const Duration(seconds: 100));
        expect(copied.isRunning, true);
      });

      test('copyWith with no parameters should return equivalent state', () {
        const original = TimerState(
          elapsed: Duration(seconds: 60),
          isRunning: true,
        );
        final copied = original.copyWith();

        expect(copied.elapsed, original.elapsed);
        expect(copied.isRunning, original.isRunning);
      });
    });

    group('TimerNotifier.startTimer', () {
      test('should set isRunning to true', () {
        final notifier = container.read(timerProvider.notifier);

        notifier.startTimer();

        final state = container.read(timerProvider);
        expect(state.isRunning, true);
      });

      test('should not reset elapsed time on start', () async {
        final notifier = container.read(timerProvider.notifier);

        notifier.startTimer();

        // Wait a bit for timer to tick
        await Future.delayed(const Duration(milliseconds: 1100));

        notifier.stopTimer();
        notifier.startTimer();

        final state = container.read(timerProvider);
        // Elapsed should be preserved (at least 1 second)
        expect(state.elapsed.inSeconds, greaterThanOrEqualTo(1));
      });
    });

    group('TimerNotifier.stopTimer', () {
      test('should set isRunning to false', () {
        final notifier = container.read(timerProvider.notifier);

        notifier.startTimer();
        notifier.stopTimer();

        final state = container.read(timerProvider);
        expect(state.isRunning, false);
      });

      test('should preserve elapsed time', () async {
        final notifier = container.read(timerProvider.notifier);

        notifier.startTimer();
        await Future.delayed(const Duration(milliseconds: 1100));
        notifier.stopTimer();

        final state = container.read(timerProvider);
        expect(state.elapsed.inSeconds, greaterThanOrEqualTo(1));
      });

      test('should be safe to call when not running', () {
        final notifier = container.read(timerProvider.notifier);

        // Should not throw
        notifier.stopTimer();

        final state = container.read(timerProvider);
        expect(state.isRunning, false);
      });
    });

    group('TimerNotifier.resetTimer', () {
      test('should reset elapsed to zero', () async {
        final notifier = container.read(timerProvider.notifier);

        notifier.startTimer();
        await Future.delayed(const Duration(milliseconds: 1100));
        notifier.resetTimer();

        final state = container.read(timerProvider);
        expect(state.elapsed, Duration.zero);
      });

      test('should set isRunning to false', () {
        final notifier = container.read(timerProvider.notifier);

        notifier.startTimer();
        notifier.resetTimer();

        final state = container.read(timerProvider);
        expect(state.isRunning, false);
      });

      test('should be safe to call when not running', () {
        final notifier = container.read(timerProvider.notifier);

        // Should not throw
        notifier.resetTimer();

        final state = container.read(timerProvider);
        expect(state.elapsed, Duration.zero);
        expect(state.isRunning, false);
      });
    });

    group('TimerNotifier.getDuration', () {
      test('should return zero initially', () {
        final notifier = container.read(timerProvider.notifier);

        final duration = notifier.getDuration();

        expect(duration, Duration.zero);
      });

      test('should return elapsed time while running', () async {
        final notifier = container.read(timerProvider.notifier);

        notifier.startTimer();
        await Future.delayed(const Duration(milliseconds: 1100));

        final duration = notifier.getDuration();
        expect(duration.inSeconds, greaterThanOrEqualTo(1));

        notifier.stopTimer();
      });

      test('should return elapsed time after stopping', () async {
        final notifier = container.read(timerProvider.notifier);

        notifier.startTimer();
        await Future.delayed(const Duration(milliseconds: 1100));
        notifier.stopTimer();

        final duration = notifier.getDuration();
        expect(duration.inSeconds, greaterThanOrEqualTo(1));
      });
    });

    group('timerDurationProvider', () {
      test('should return zero initially', () {
        final duration = container.read(timerDurationProvider);

        expect(duration, Duration.zero);
      });

      test('should update when timer runs', () async {
        final notifier = container.read(timerProvider.notifier);

        notifier.startTimer();
        await Future.delayed(const Duration(milliseconds: 1100));

        final duration = container.read(timerDurationProvider);
        expect(duration.inSeconds, greaterThanOrEqualTo(1));

        notifier.stopTimer();
      });

      test('should reset to zero on resetTimer', () async {
        final notifier = container.read(timerProvider.notifier);

        notifier.startTimer();
        await Future.delayed(const Duration(milliseconds: 1100));
        notifier.resetTimer();

        final duration = container.read(timerDurationProvider);
        expect(duration, Duration.zero);
      });
    });

    group('timerIsRunningProvider', () {
      test('should return false initially', () {
        final isRunning = container.read(timerIsRunningProvider);

        expect(isRunning, false);
      });

      test('should return true when timer is running', () {
        final notifier = container.read(timerProvider.notifier);

        notifier.startTimer();

        final isRunning = container.read(timerIsRunningProvider);
        expect(isRunning, true);

        notifier.stopTimer();
      });

      test('should return false after stopping', () {
        final notifier = container.read(timerProvider.notifier);

        notifier.startTimer();
        notifier.stopTimer();

        final isRunning = container.read(timerIsRunningProvider);
        expect(isRunning, false);
      });

      test('should return false after reset', () {
        final notifier = container.read(timerProvider.notifier);

        notifier.startTimer();
        notifier.resetTimer();

        final isRunning = container.read(timerIsRunningProvider);
        expect(isRunning, false);
      });
    });

    group('Timer lifecycle', () {
      test('start-stop-start should accumulate time', () async {
        final notifier = container.read(timerProvider.notifier);

        // First session
        notifier.startTimer();
        await Future.delayed(const Duration(milliseconds: 1100));
        notifier.stopTimer();

        final afterFirstSession = container.read(timerDurationProvider);
        expect(afterFirstSession.inSeconds, greaterThanOrEqualTo(1));

        // Second session
        notifier.startTimer();
        await Future.delayed(const Duration(milliseconds: 1100));
        notifier.stopTimer();

        final afterSecondSession = container.read(timerDurationProvider);
        expect(afterSecondSession.inSeconds, greaterThanOrEqualTo(2));
      });

      test('full workflow: start, pause, resume, stop, reset', () async {
        final notifier = container.read(timerProvider.notifier);

        // Start
        notifier.startTimer();
        expect(container.read(timerIsRunningProvider), true);

        await Future.delayed(const Duration(milliseconds: 1100));

        // Pause
        notifier.stopTimer();
        expect(container.read(timerIsRunningProvider), false);
        final pausedDuration = container.read(timerDurationProvider);
        expect(pausedDuration.inSeconds, greaterThanOrEqualTo(1));

        // Resume
        notifier.startTimer();
        expect(container.read(timerIsRunningProvider), true);

        await Future.delayed(const Duration(milliseconds: 1100));

        // Stop
        notifier.stopTimer();
        final finalDuration = container.read(timerDurationProvider);
        expect(finalDuration.inSeconds, greaterThanOrEqualTo(2));

        // Reset
        notifier.resetTimer();
        expect(container.read(timerDurationProvider), Duration.zero);
        expect(container.read(timerIsRunningProvider), false);
      });
    });

    group('State change notifications', () {
      test('should notify on startTimer', () {
        final notifier = container.read(timerProvider.notifier);
        final states = <TimerState>[];

        container.listen(timerProvider, (previous, next) {
          states.add(next);
        }, fireImmediately: false);

        notifier.startTimer();

        expect(states.isNotEmpty, true);
        expect(states.last.isRunning, true);

        notifier.stopTimer();
      });

      test('should notify on stopTimer', () {
        final notifier = container.read(timerProvider.notifier);
        final states = <TimerState>[];

        notifier.startTimer();

        container.listen(timerProvider, (previous, next) {
          states.add(next);
        }, fireImmediately: false);

        notifier.stopTimer();

        expect(states.isNotEmpty, true);
        expect(states.last.isRunning, false);
      });

      test('should notify on resetTimer', () {
        final notifier = container.read(timerProvider.notifier);
        final states = <TimerState>[];

        notifier.startTimer();

        container.listen(timerProvider, (previous, next) {
          states.add(next);
        }, fireImmediately: false);

        notifier.resetTimer();

        expect(states.isNotEmpty, true);
        expect(states.last.elapsed, Duration.zero);
        expect(states.last.isRunning, false);
      });
    });

    group('Auto-dispose behavior', () {
      test('should clean up when container is disposed', () async {
        final localContainer = ProviderContainer();
        final notifier = localContainer.read(timerProvider.notifier);

        notifier.startTimer();
        await Future.delayed(const Duration(milliseconds: 100));

        // Should not throw on dispose
        localContainer.dispose();
      });
    });
  });
}
