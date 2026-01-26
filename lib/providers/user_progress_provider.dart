import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_progress.dart';
import 'storage_provider.dart';

/// ユーザー進捗情報の状態を管理するプロバイダ
///
/// XP、レベル、連続日数、総作業時間を管理し、StorageServiceと連携して永続化。
final userProgressProvider =
    AsyncNotifierProvider<UserProgressNotifier, UserProgress>(
      UserProgressNotifier.new,
    );

class UserProgressNotifier extends AsyncNotifier<UserProgress> {
  @override
  Future<UserProgress> build() async {
    final storageService = await ref.read(storageServiceProvider.future);
    final progress = await storageService.loadProgress();

    // 初回起動時：デフォルトのUserProgressを作成
    // 注意：レベルは0から開始（設計仕様に基づく。Lv0 = 0XP、Lv1 = 1000XP）
    if (progress == null) {
      final defaultProgress = UserProgress(
        xp: 0,
        level: 0,
        consecutiveDays: 0,
        totalWorkTime: 0,
        lastWorkDate: DateTime.now(),
      );
      final success = await storageService.saveProgress(defaultProgress);
      if (!success) {
        throw Exception('初期進捗データの保存に失敗しました');
      }
      return defaultProgress;
    }
    return progress;
  }

  /// 進捗情報を更新
  ///
  /// 保存に失敗した場合は例外をスローします。
  ///
  /// 注意：このメソッドは並行呼び出しに対応していません。
  Future<void> updateProgress(UserProgress updatedProgress) async {
    // レースコンディション防止：loading設定前に現在の値をキャプチャ
    // （パラメータで受け取るが、一貫性のためパターンを維持）
    final _ = state.value;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final success = await storageService.saveProgress(updatedProgress);
      if (!success) {
        throw Exception('進捗情報の保存に失敗しました');
      }
      return updatedProgress;
    });
  }

  /// XPを加算（利便性メソッド）
  ///
  /// [xpToAdd] は0以上である必要があります。
  /// 状態がloading/errorの場合は [StateError] をスローします。
  ///
  /// 注意：このメソッドは並行呼び出しに対応していません。
  /// 複数の更新を同時に行う場合は、updateProgressを直接使用してください。
  Future<void> addXp(int xpToAdd) async {
    if (xpToAdd < 0) {
      throw ArgumentError.value(xpToAdd, 'xpToAdd', '0以上である必要があります');
    }

    // レースコンディション防止：loading設定前に現在の値をキャプチャ
    final currentProgress = state.value;
    if (currentProgress == null) {
      throw StateError('進捗データが読み込まれていません');
    }

    final updatedProgress = currentProgress.copyWith(
      xp: currentProgress.xp + xpToAdd,
    );

    // アトミックに更新
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final success = await storageService.saveProgress(updatedProgress);
      if (!success) {
        throw Exception('XPの保存に失敗しました');
      }
      return updatedProgress;
    });
  }

  /// レベルアップ（利便性メソッド）
  ///
  /// [newLevel] は0以上かつ現在のレベル以上である必要があります。
  /// 状態がloading/errorの場合は [StateError] をスローします。
  ///
  /// 注意：このメソッドは並行呼び出しに対応していません。
  Future<void> levelUp(int newLevel) async {
    if (newLevel < 0) {
      throw ArgumentError.value(newLevel, 'newLevel', '0以上である必要があります');
    }

    // レースコンディション防止：loading設定前に現在の値をキャプチャ
    final currentProgress = state.value;
    if (currentProgress == null) {
      throw StateError('進捗データが読み込まれていません');
    }

    if (newLevel < currentProgress.level) {
      throw ArgumentError.value(
        newLevel,
        'newLevel',
        '現在のレベル(${currentProgress.level})以上である必要があります',
      );
    }

    final updatedProgress = currentProgress.copyWith(level: newLevel);

    // アトミックに更新
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final success = await storageService.saveProgress(updatedProgress);
      if (!success) {
        throw Exception('レベルの保存に失敗しました');
      }
      return updatedProgress;
    });
  }

  /// 連続日数を更新（利便性メソッド）
  ///
  /// [consecutiveDays] は0以上である必要があります。
  /// 状態がloading/errorの場合は [StateError] をスローします。
  ///
  /// 注意：このメソッドは並行呼び出しに対応していません。
  Future<void> updateStreak(int consecutiveDays, DateTime lastWorkDate) async {
    if (consecutiveDays < 0) {
      throw ArgumentError.value(
        consecutiveDays,
        'consecutiveDays',
        '0以上である必要があります',
      );
    }

    // レースコンディション防止：loading設定前に現在の値をキャプチャ
    final currentProgress = state.value;
    if (currentProgress == null) {
      throw StateError('進捗データが読み込まれていません');
    }

    final updatedProgress = currentProgress.copyWith(
      consecutiveDays: consecutiveDays,
      lastWorkDate: lastWorkDate,
    );

    // アトミックに更新
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final success = await storageService.saveProgress(updatedProgress);
      if (!success) {
        throw Exception('連続日数の保存に失敗しました');
      }
      return updatedProgress;
    });
  }

  /// 総作業時間を加算（利便性メソッド）
  ///
  /// [timeToAdd] は0以上である必要があります（秒単位）。
  /// 状態がloading/errorの場合は [StateError] をスローします。
  ///
  /// 注意：このメソッドは並行呼び出しに対応していません。
  Future<void> addWorkTime(int timeToAdd) async {
    if (timeToAdd < 0) {
      throw ArgumentError.value(timeToAdd, 'timeToAdd', '0以上である必要があります');
    }

    // レースコンディション防止：loading設定前に現在の値をキャプチャ
    final currentProgress = state.value;
    if (currentProgress == null) {
      throw StateError('進捗データが読み込まれていません');
    }

    final updatedProgress = currentProgress.copyWith(
      totalWorkTime: currentProgress.totalWorkTime + timeToAdd,
    );

    // アトミックに更新
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final success = await storageService.saveProgress(updatedProgress);
      if (!success) {
        throw Exception('作業時間の保存に失敗しました');
      }
      return updatedProgress;
    });
  }
}
