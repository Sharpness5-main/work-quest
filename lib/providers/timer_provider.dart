import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/timer_controller.dart';

/// タイマーの状態を表すクラス
///
/// freezedを使用しない理由:
/// - JSON永続化が不要（メモリ内のみで使用）
/// - シンプルな同期状態で複雑な機能が不要
/// - TimerControllerとの緊密な連携のため軽量実装を優先
class TimerState {
  final Duration elapsed;
  final bool isRunning;
  final String? workingCategoryId;

  const TimerState({
    this.elapsed = Duration.zero,
    this.isRunning = false,
    this.workingCategoryId,
  });

  TimerState copyWith({
    Duration? elapsed,
    bool? isRunning,
    String? workingCategoryId,
    bool clearWorkingCategoryId = false,
  }) {
    return TimerState(
      elapsed: elapsed ?? this.elapsed,
      isRunning: isRunning ?? this.isRunning,
      workingCategoryId: clearWorkingCategoryId
          ? null
          : (workingCategoryId ?? this.workingCategoryId),
    );
  }
}

/// タイマーの状態を管理するプロバイダ
///
/// タイマーの開始・停止・リセットを管理。
/// auto-disposeを使用して、使用されていない場合は自動的にリソースを解放。
final timerProvider = NotifierProvider.autoDispose<TimerNotifier, TimerState>(
  TimerNotifier.new,
);

class TimerNotifier extends Notifier<TimerState> {
  late TimerController _controller;
  StreamSubscription<Duration>? _subscription;

  @override
  TimerState build() {
    _controller = TimerController();

    // ストリームを購読して状態を更新
    _subscription = _controller.durationStream.listen((duration) {
      state = state.copyWith(elapsed: duration);
    });

    // プロバイダがdisposeされるときにリソースをクリーンアップ
    ref.onDispose(() {
      _subscription?.cancel();
      _controller.dispose();
    });

    return const TimerState();
  }

  /// タイマーを開始する
  void startTimer({String? categoryId}) {
    _controller.startTimer();
    state = state.copyWith(isRunning: true, workingCategoryId: categoryId);
  }

  /// タイマーを停止する
  void stopTimer() {
    _controller.stopTimer();
    state = state.copyWith(isRunning: false, clearWorkingCategoryId: true);
  }

  /// タイマーをリセットする
  void resetTimer() {
    _controller.resetTimer();
    state = const TimerState();
  }

  /// 現在の経過時間を取得する
  ///
  /// [timerDurationProvider] を使用することを推奨します。
  /// このメソッドはプロバイダの state.elapsed を返します。
  /// （コントローラの値とストリーム経由で同期された状態値の一貫性を保証）
  Duration getDuration() {
    return state.elapsed;
  }
}

/// タイマーの経過時間を提供するプロバイダ（便利プロバイダ）
///
/// UIでリアルタイム表示に使用します。
final timerDurationProvider = Provider.autoDispose<Duration>((ref) {
  return ref.watch(timerProvider).elapsed;
});

/// タイマーの実行状態を提供するプロバイダ（便利プロバイダ）
///
/// タイマーが実行中かどうかを返します。
final timerIsRunningProvider = Provider.autoDispose<bool>((ref) {
  return ref.watch(timerProvider).isRunning;
});
