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
final currentWeekPunchCardProvider = Provider<AsyncValue<PunchCard>>((ref) {
  final punchCardAsync = ref.watch(punchCardProvider);

  return punchCardAsync.when(
    data: (punchCard) {
      // リセットが必要な場合は、getCurrentWeekCardを使用
      final currentCard = _punchCardManager.getCurrentWeekCard(punchCard);
      return AsyncValue.data(currentCard);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stackTrace) => AsyncValue.error(error, stackTrace),
  );
});

class PunchCardNotifier extends AsyncNotifier<PunchCard> {
  final _manager = PunchCardManager();

  @override
  Future<PunchCard> build() async {
    final storageService = await ref.read(storageServiceProvider.future);
    final punchCard = await storageService.loadPunchCard();

    // 初回起動時またはリセット時：getCurrentWeekCardを使用
    return _manager.getCurrentWeekCard(punchCard);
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

    if (_manager.needsReset(currentCard.weekStartDate)) {
      final newCard = _manager.getCurrentWeekCard(currentCard);
      await updatePunchCard(newCard);
    }
  }

  /// バッジをパンチカードに追加
  ///
  /// 状態がloading/errorの場合は [StateError] をスローします。
  Future<Map<String, dynamic>> addBadgeToPunchCard(Badge badge) async {
    final currentCard = state.value;
    if (currentCard == null) {
      throw StateError('パンチカードが読み込まれていません');
    }

    // リセットが必要な場合は先にリセット
    final workingCard = _manager.getCurrentWeekCard(currentCard);

    // バッジをカードに追加
    final updatedCard = _manager.addBadgeToCard(workingCard, badge);

    // カードが変更されたかチェック
    if (updatedCard.filledCount > workingCard.filledCount) {
      // 成功：保存してボーナスXPを計算
      await updatePunchCard(updatedCard);
      final bonusXp = _manager.calculateBonusXp(updatedCard.filledCount);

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
