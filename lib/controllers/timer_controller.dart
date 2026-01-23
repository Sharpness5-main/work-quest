import 'dart:async';

/// タイマーコントローラ
///
/// 作業時間を計測するためのタイマーを管理します。
/// 秒単位での更新ストリームを提供し、start/stop/reset操作をサポートします。
class TimerController {
  Timer? _timer;
  Duration _elapsed = Duration.zero;
  bool _isRunning = false;

  // 秒単位で更新されるストリームコントローラ
  final StreamController<Duration> _durationController =
      StreamController<Duration>.broadcast();

  /// 経過時間の更新を通知するストリーム
  Stream<Duration> get durationStream => _durationController.stream;

  /// 現在のタイマーが動作中かどうか
  bool get isRunning => _isRunning;

  /// タイマーを開始する
  ///
  /// 既に動作中の場合は何もしません。
  /// 1秒ごとに経過時間を更新し、ストリームに通知します。
  void startTimer() {
    if (_isRunning) {
      return; // 既に動作中
    }

    _isRunning = true;
    // 開始時に即座に初回の更新を送信
    _durationController.add(_elapsed);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _elapsed += const Duration(seconds: 1);
      _durationController.add(_elapsed);
    });
  }

  /// タイマーを停止する
  ///
  /// タイマーが停止されますが、経過時間はリセットされません。
  void stopTimer() {
    if (!_isRunning) {
      return; // 既に停止中
    }

    _isRunning = false;
    _timer?.cancel();
    _timer = null;
  }

  /// タイマーをリセットする
  ///
  /// 経過時間を0に戻します。
  /// タイマーが動作中の場合は自動的に停止されます。
  void resetTimer() {
    stopTimer();
    _elapsed = Duration.zero;
    _durationController.add(_elapsed);
  }

  /// 現在の経過時間を取得する
  ///
  /// Returns: 現在の経過時間（Duration）
  Duration getDuration() {
    return _elapsed;
  }

  /// リソースを解放する
  ///
  /// タイマーとストリームコントローラをクリーンアップします。
  /// このインスタンスを破棄する前に必ず呼び出してください。
  void dispose() {
    stopTimer();
    _durationController.close();
  }
}
