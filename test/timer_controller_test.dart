import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:work_quest/controllers/timer_controller.dart';

void main() {
  group('TimerController', () {
    late TimerController controller;

    setUp(() {
      controller = TimerController();
    });

    tearDown(() {
      controller.dispose();
    });

    test('should initialize with zero duration', () {
      expect(controller.getDuration(), Duration.zero);
      expect(controller.isRunning, false);
    });

    test('should start timer and update duration', () async {
      controller.startTimer();
      expect(controller.isRunning, true);

      // Wait for 2.1 seconds
      await Future.delayed(const Duration(milliseconds: 2100));

      final duration = controller.getDuration();
      expect(duration.inSeconds, greaterThanOrEqualTo(2));
      expect(duration.inSeconds, lessThanOrEqualTo(3));
    });

    test('should stop timer and maintain duration', () async {
      controller.startTimer();
      await Future.delayed(const Duration(milliseconds: 2100));

      controller.stopTimer();
      expect(controller.isRunning, false);

      final stoppedDuration = controller.getDuration();
      expect(stoppedDuration.inSeconds, greaterThanOrEqualTo(2));

      // Wait another second to verify timer is stopped
      await Future.delayed(const Duration(seconds: 1));
      expect(controller.getDuration(), stoppedDuration);
    });

    test('should reset timer to zero', () async {
      controller.startTimer();
      await Future.delayed(const Duration(seconds: 2));

      controller.resetTimer();
      expect(controller.getDuration(), Duration.zero);
      expect(controller.isRunning, false);
    });

    test('should not start timer twice', () async {
      controller.startTimer();
      await Future.delayed(const Duration(milliseconds: 500));

      // Try to start again
      controller.startTimer();

      await Future.delayed(const Duration(seconds: 1, milliseconds: 500));

      // Should still have ~2 seconds elapsed (not 4)
      final duration = controller.getDuration();
      expect(duration.inSeconds, greaterThanOrEqualTo(1));
      expect(duration.inSeconds, lessThanOrEqualTo(3));
    });

    test('should emit duration updates via stream', () async {
      final updates = <Duration>[];
      final subscription = controller.durationStream.listen((duration) {
        updates.add(duration);
      });

      controller.startTimer();
      await Future.delayed(const Duration(seconds: 3, milliseconds: 100));
      controller.stopTimer();

      await subscription.cancel();

      // Should have received at least 3 updates
      expect(updates.length, greaterThanOrEqualTo(3));

      // Check that updates are incrementing
      for (int i = 1; i < updates.length; i++) {
        expect(
          updates[i].inSeconds,
          greaterThanOrEqualTo(updates[i - 1].inSeconds),
        );
      }
    });

    test('should emit zero duration on reset via stream', () async {
      final updates = <Duration>[];
      final subscription = controller.durationStream.listen((duration) {
        updates.add(duration);
      });

      controller.startTimer();
      await Future.delayed(const Duration(milliseconds: 2100));
      controller.resetTimer();

      // Give time for last emission
      await Future.delayed(const Duration(milliseconds: 100));
      await subscription.cancel();

      // Last update should be zero
      expect(updates.last, Duration.zero);
    });

    test('should handle stop when not running', () {
      controller.stopTimer(); // Should not throw
      expect(controller.isRunning, false);
    });

    test('should handle multiple start-stop cycles', () async {
      // First cycle
      controller.startTimer();
      await Future.delayed(const Duration(seconds: 1));
      controller.stopTimer();

      final duration1 = controller.getDuration();
      expect(duration1.inSeconds, greaterThanOrEqualTo(1));

      // Second cycle (should continue from previous duration)
      controller.startTimer();
      await Future.delayed(const Duration(seconds: 1));
      controller.stopTimer();

      final duration2 = controller.getDuration();
      expect(duration2.inSeconds, greaterThanOrEqualTo(2));
      expect(duration2.inSeconds, greaterThan(duration1.inSeconds));
    });

    test('should reset timer between cycles', () async {
      controller.startTimer();
      await Future.delayed(const Duration(seconds: 2));
      controller.resetTimer();

      controller.startTimer();
      await Future.delayed(const Duration(seconds: 1));

      final duration = controller.getDuration();
      expect(duration.inSeconds, greaterThanOrEqualTo(1));
      expect(duration.inSeconds, lessThanOrEqualTo(2));
    });

    test('should dispose properly', () async {
      controller.startTimer();
      await Future.delayed(const Duration(milliseconds: 500));

      controller.dispose();

      expect(controller.isRunning, false);
      expect(controller.getDuration().inSeconds, greaterThanOrEqualTo(0));
    });

    test('should have accurate duration tracking', () async {
      controller.startTimer();

      // Check at multiple intervals
      await Future.delayed(const Duration(seconds: 1));
      expect(controller.getDuration().inSeconds, greaterThanOrEqualTo(1));
      expect(controller.getDuration().inSeconds, lessThanOrEqualTo(2));

      await Future.delayed(const Duration(seconds: 1));
      expect(controller.getDuration().inSeconds, greaterThanOrEqualTo(2));
      expect(controller.getDuration().inSeconds, lessThanOrEqualTo(3));

      await Future.delayed(const Duration(seconds: 1));
      expect(controller.getDuration().inSeconds, greaterThanOrEqualTo(3));
      expect(controller.getDuration().inSeconds, lessThanOrEqualTo(4));

      controller.stopTimer();
    });

    test('should maintain duration after stop and before reset', () async {
      controller.startTimer();
      await Future.delayed(const Duration(seconds: 2));
      controller.stopTimer();

      final duration1 = controller.getDuration();

      // Wait a bit
      await Future.delayed(const Duration(milliseconds: 500));

      final duration2 = controller.getDuration();

      // Duration should be exactly the same
      expect(duration1, duration2);
    });

    test('should handle rapid start-stop operations', () async {
      for (int i = 0; i < 5; i++) {
        controller.startTimer();
        await Future.delayed(const Duration(milliseconds: 1100));
        controller.stopTimer();
      }

      final duration = controller.getDuration();
      expect(duration.inSeconds, greaterThanOrEqualTo(5));
      expect(duration.inSeconds, lessThanOrEqualTo(6));
    });

    test('should support multiple stream listeners', () async {
      final updates1 = <Duration>[];
      final updates2 = <Duration>[];

      final subscription1 = controller.durationStream.listen((duration) {
        updates1.add(duration);
      });

      final subscription2 = controller.durationStream.listen((duration) {
        updates2.add(duration);
      });

      controller.startTimer();
      await Future.delayed(const Duration(seconds: 2, milliseconds: 100));
      controller.stopTimer();

      await subscription1.cancel();
      await subscription2.cancel();

      // Both listeners should receive updates
      expect(updates1.length, greaterThanOrEqualTo(2));
      expect(updates2.length, greaterThanOrEqualTo(2));
      expect(updates1.length, equals(updates2.length));
    });

    test('should return exact duration value', () {
      final exactDuration = controller.getDuration();
      expect(exactDuration, isA<Duration>());
      expect(exactDuration, Duration.zero);
    });

    test('should handle long running timer', () async {
      controller.startTimer();
      await Future.delayed(const Duration(milliseconds: 5100));

      final duration = controller.getDuration();
      expect(duration.inSeconds, greaterThanOrEqualTo(5));
      expect(duration.inSeconds, lessThanOrEqualTo(6));

      controller.stopTimer();
    });

    test('should emit duration immediately on reset', () async {
      bool resetEmitted = false;
      final subscription = controller.durationStream.listen((duration) {
        if (duration == Duration.zero) {
          resetEmitted = true;
        }
      });

      controller.startTimer();
      await Future.delayed(const Duration(seconds: 1));
      controller.resetTimer();

      // Give stream a moment to emit
      await Future.delayed(const Duration(milliseconds: 100));

      expect(resetEmitted, true);
      await subscription.cancel();
    });

    test('should safely handle operations after dispose', () {
      controller.dispose();

      // These should not throw errors
      expect(() => controller.startTimer(), returnsNormally);
      expect(() => controller.resetTimer(), returnsNormally);
      expect(() => controller.stopTimer(), returnsNormally);
      expect(
        () => controller.dispose(),
        returnsNormally,
      ); // Multiple dispose calls

      // State should remain consistent
      expect(controller.isRunning, false);
      expect(controller.getDuration(), Duration.zero);
    });

    test('should reset elapsed time after dispose and resetTimer', () async {
      // Run timer to accumulate time
      controller.startTimer();
      await Future.delayed(const Duration(milliseconds: 2100));

      final elapsedBeforeDispose = controller.getDuration();
      expect(elapsedBeforeDispose.inSeconds, greaterThanOrEqualTo(2));

      // Dispose the controller
      controller.dispose();

      // getDuration should return zero after dispose
      expect(controller.getDuration(), Duration.zero);

      // resetTimer should work without errors even after dispose
      expect(() => controller.resetTimer(), returnsNormally);

      // getDuration should still return zero
      expect(controller.getDuration(), Duration.zero);
    });
  });
}
