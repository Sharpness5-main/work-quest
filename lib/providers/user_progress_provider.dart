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
  Future<void> updateProgress(UserProgress updatedProgress) async {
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
  /// 状態がloading/errorの場合は [StateError] をスローします。
  Future<void> addXp(int xpToAdd) async {
    final currentProgress = state.value;
    if (currentProgress == null) {
      throw StateError('進捗データが読み込まれていません');
    }

    final updatedProgress = currentProgress.copyWith(
      xp: currentProgress.xp + xpToAdd,
    );
    await updateProgress(updatedProgress);
  }

  /// レベルアップ（利便性メソッド）
  ///
  /// 状態がloading/errorの場合は [StateError] をスローします。
  Future<void> levelUp(int newLevel) async {
    final currentProgress = state.value;
    if (currentProgress == null) {
      throw StateError('進捗データが読み込まれていません');
    }

    final updatedProgress = currentProgress.copyWith(level: newLevel);
    await updateProgress(updatedProgress);
  }

  /// 連続日数を更新（利便性メソッド）
  ///
  /// 状態がloading/errorの場合は [StateError] をスローします。
  Future<void> updateStreak(int consecutiveDays, DateTime lastWorkDate) async {
    final currentProgress = state.value;
    if (currentProgress == null) {
      throw StateError('進捗データが読み込まれていません');
    }

    final updatedProgress = currentProgress.copyWith(
      consecutiveDays: consecutiveDays,
      lastWorkDate: lastWorkDate,
    );
    await updateProgress(updatedProgress);
  }

  /// 総作業時間を加算（利便性メソッド）
  ///
  /// 状態がloading/errorの場合は [StateError] をスローします。
  Future<void> addWorkTime(int timeToAdd) async {
    final currentProgress = state.value;
    if (currentProgress == null) {
      throw StateError('進捗データが読み込まれていません');
    }

    final updatedProgress = currentProgress.copyWith(
      totalWorkTime: currentProgress.totalWorkTime + timeToAdd,
    );
    await updateProgress(updatedProgress);
  }
}
