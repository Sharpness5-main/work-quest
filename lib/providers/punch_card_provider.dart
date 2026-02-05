import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/punch_card.dart';
import '../models/badge.dart';
import '../controllers/punch_card_manager.dart';
import 'storage_provider.dart';

/// パンチカードの状態を管理するプロバイダ
///
/// 週次リセット、スロット管理を行い、StorageServiceと連携して永続化。
final punchCardProvider = AsyncNotifierProvider<PunchCardNotifier, PunchCard>(
  PunchCardNotifier.new,
);

/// PunchCardManagerを提供するプロバイダ
///
/// テスタビリティと依存性注入のため、プロバイダとして提供。
/// ステートレスなマネージャーのため、通常のProviderで十分。
final punchCardManagerProvider = Provider<PunchCardManager>((ref) {
  return PunchCardManager();
});

/// 今週のパンチカードを提供するプロバイダ
///
/// PunchCardManagerを使用してリセット判定を行う。
/// punchCardProviderがloading/errorの場合はnullを返します。
/// AsyncValueの処理はpunchCardProviderを直接watchしてください。
final currentWeekPunchCardProvider = Provider<PunchCard?>((ref) {
  final punchCardAsync = ref.watch(punchCardProvider);
  final punchCardManager = ref.watch(punchCardManagerProvider);

  return punchCardAsync.whenOrNull(
    data: (punchCard) {
      // リセットが必要な場合は、getCurrentWeekCardを使用
      return punchCardManager.getCurrentWeekCard(punchCard);
    },
  );
});

class PunchCardNotifier extends AsyncNotifier<PunchCard> {
  /// PunchCardManagerのインスタンス（build時に初期化）
  late final PunchCardManager _manager;

  @override
  Future<PunchCard> build() async {
    _manager = ref.read(punchCardManagerProvider);
    final storageService = await ref.read(storageServiceProvider.future);
    final punchCard = await storageService.loadPunchCard();

    // 初回起動時またはリセット時：getCurrentWeekCardを使用
    return _manager.getCurrentWeekCard(punchCard);
  }

  /// パンチカードを更新
  ///
  /// 保存に失敗した場合は例外をスローします。
  ///
  /// 注意：このメソッドは並行呼び出しに対応していません。
  Future<void> updatePunchCard(PunchCard updatedCard) async {
    // レースコンディション防止：loading設定前に現在の値をキャプチャ
    // （パラメータで受け取るが、一貫性のためパターンを維持）
    final _ = state.value;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final success = await storageService.savePunchCard(updatedCard);
      if (!success) {
        throw Exception('パンチカードの保存に失敗しました');
      }
      return updatedCard;
    });
  }

  /// 必要に応じてパンチカードをリセット
  ///
  /// 状態がloading/errorの場合は [StateError] をスローします。
  ///
  /// 注意：このメソッドは並行呼び出しに対応していません。
  Future<void> resetPunchCardIfNeeded() async {
    // レースコンディション防止：loading設定前に現在の値をキャプチャ
    final currentCard = state.value;
    if (currentCard == null) {
      throw StateError('パンチカードが読み込まれていません');
    }

    if (_manager.needsReset(currentCard.weekStartDate)) {
      // アトミックに更新するため、キャプチャした値を使用
      state = const AsyncValue.loading();
      state = await AsyncValue.guard(() async {
        final newCard = _manager.getCurrentWeekCard(currentCard);
        final storageService = await ref.read(storageServiceProvider.future);
        final success = await storageService.savePunchCard(newCard);
        if (!success) {
          throw Exception('パンチカードのリセットに失敗しました');
        }
        return newCard;
      });
    }
  }

  /// バッジをパンチカードに追加
  ///
  /// 状態がloading/errorの場合は [StateError] をスローします。
  ///
  /// 戻り値:
  /// - `success`: バッジ追加の成否（falseはスロット満杯または重複を意味する）
  /// - `slotIndex`: 追加されたスロットのインデックス（失敗時はnull）
  /// - `bonusXp`: 獲得したスロットボーナスXP（新規追加時のみ、ランク昇格時は0）
  /// - `isUpgrade`: ランク昇格かどうか
  ///
  /// 注意：このメソッドは並行呼び出しに対応していません。
  Future<Map<String, dynamic>> addBadgeToPunchCard(Badge badge) async {
    // レースコンディション防止：loading設定前に現在の値をキャプチャ
    final currentCard = state.value;
    if (currentCard == null) {
      throw StateError('パンチカードが読み込まれていません');
    }

    // リセットが必要な場合は先にリセット（キャプチャした値を使用）
    final workingCard = _manager.getCurrentWeekCard(currentCard);

    // バッジをカードに追加（または更新）
    final updatedCard = _manager.addBadgeToCard(workingCard, badge);

    // カードが変更されたかチェック
    final isNewSlot = updatedCard.filledCount > workingCard.filledCount;
    final isUpgrade = updatedCard.slots != workingCard.slots && !isNewSlot;

    if (isNewSlot || isUpgrade) {
      // 成功：アトミックに保存
      state = const AsyncValue.loading();
      state = await AsyncValue.guard(() async {
        final storageService = await ref.read(storageServiceProvider.future);
        final success = await storageService.savePunchCard(updatedCard);
        if (!success) {
          throw Exception('パンチカードへのバッジ追加に失敗しました');
        }
        return updatedCard;
      });

      // ボーナスXPは新規スロット追加時のみ
      final bonusXp = isNewSlot
          ? _manager.calculateBonusXp(updatedCard.filledCount)
          : 0;

      return {
        'success': true,
        'slotIndex': isNewSlot ? updatedCard.filledCount - 1 : null,
        'bonusXp': bonusXp,
        'isUpgrade': isUpgrade,
      };
    } else {
      // 失敗：スロットが満杯または重複
      return {
        'success': false,
        'slotIndex': null,
        'bonusXp': 0,
        'isUpgrade': false,
      };
    }
  }
}
