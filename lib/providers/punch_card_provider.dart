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

/// PunchCardManagerのシングルトンインスタンス
///
/// ステートレスなマネージャーのため、毎回新規インスタンスを作成せずに再利用。
final _punchCardManager = PunchCardManager();

/// 今週のパンチカードを提供するプロバイダ
///
/// PunchCardManagerを使用してリセット判定を行う。
/// punchCardProviderがloading/errorの場合はnullを返します。
/// AsyncValueの処理はpunchCardProviderを直接watchしてください。
final currentWeekPunchCardProvider = Provider<PunchCard?>((ref) {
  final punchCardAsync = ref.watch(punchCardProvider);

  return punchCardAsync.whenOrNull(
    data: (punchCard) {
      // リセットが必要な場合は、getCurrentWeekCardを使用
      return _punchCardManager.getCurrentWeekCard(punchCard);
    },
  );
});

class PunchCardNotifier extends AsyncNotifier<PunchCard> {
  @override
  Future<PunchCard> build() async {
    final storageService = await ref.read(storageServiceProvider.future);
    final punchCard = await storageService.loadPunchCard();

    // 初回起動時またはリセット時：getCurrentWeekCardを使用
    return _punchCardManager.getCurrentWeekCard(punchCard);
  }

  /// パンチカードを更新
  ///
  /// 保存に失敗した場合は例外をスローします。
  Future<void> updatePunchCard(PunchCard updatedCard) async {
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
  Future<void> resetPunchCardIfNeeded() async {
    final currentCard = state.value;
    if (currentCard == null) {
      throw StateError('パンチカードが読み込まれていません');
    }

    if (_punchCardManager.needsReset(currentCard.weekStartDate)) {
      final newCard = _punchCardManager.getCurrentWeekCard(currentCard);
      await updatePunchCard(newCard);
    }
  }

  /// バッジをパンチカードに追加
  ///
  /// 状態がloading/errorの場合は [StateError] をスローします。
  ///
  /// 戻り値:
  /// - `success`: バッジ追加の成否（falseはスロット満杯を意味する）
  /// - `slotIndex`: 追加されたスロットのインデックス（失敗時はnull）
  /// - `bonusXp`: 獲得したスロットボーナスXP（成功時のみ有効）
  Future<Map<String, dynamic>> addBadgeToPunchCard(Badge badge) async {
    final currentCard = state.value;
    if (currentCard == null) {
      throw StateError('パンチカードが読み込まれていません');
    }

    // リセットが必要な場合は先にリセット
    final workingCard = _punchCardManager.getCurrentWeekCard(currentCard);

    // バッジをカードに追加
    final updatedCard = _punchCardManager.addBadgeToCard(workingCard, badge);

    // カードが変更されたかチェック
    if (updatedCard.filledCount > workingCard.filledCount) {
      // 成功：保存してボーナスXPを計算
      await updatePunchCard(updatedCard);
      final bonusXp = _punchCardManager.calculateBonusXp(
        updatedCard.filledCount,
      );

      return {
        'success': true,
        'slotIndex': updatedCard.filledCount - 1,
        'bonusXp': bonusXp,
      };
    } else {
      // 失敗：スロットが満杯
      return {'success': false, 'slotIndex': null, 'bonusXp': 0};
    }
  }
}
