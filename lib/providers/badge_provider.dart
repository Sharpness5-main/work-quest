import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/badge.dart';
import '../models/badge_enums.dart';
import 'storage_provider.dart';

/// バッジリストの状態を管理するプロバイダ
///
/// 獲得したバッジを管理し、StorageServiceと連携して永続化。
final badgesProvider = AsyncNotifierProvider<BadgesNotifier, List<Badge>>(
  BadgesNotifier.new,
);

/// 全バッジ（重複含む）を統計情報として提供するプロバイダ
///
/// パンチカード以外に獲得した全てのバッジを保持。
final allBadgesProvider = Provider<AsyncValue<List<Badge>>>((ref) {
  return ref.watch(badgesProvider);
});

class BadgesNotifier extends AsyncNotifier<List<Badge>> {
  @override
  Future<List<Badge>> build() async {
    final storageService = await ref.read(storageServiceProvider.future);
    return await storageService.loadBadges();
  }

  /// バッジを追加
  Future<void> addBadge(Badge badge) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final currentBadges = state.value ?? [];
      final updatedBadges = [...currentBadges, badge];

      await storageService.saveBadges(updatedBadges);
      return updatedBadges;
    });
  }

  /// 特定のバッジタイプ・ランクを更新（獲得回数インクリメント）
  Future<void> updateBadgeCount(BadgeType type, BadgeRank rank) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final currentBadges = state.value ?? [];

      // 既存バッジを探す
      final existingIndex = currentBadges.indexWhere(
        (b) => b.type == type && b.rank == rank,
      );

      List<Badge> updatedBadges;
      if (existingIndex != -1) {
        // 既存バッジの獲得回数をインクリメント
        final existingBadge = currentBadges[existingIndex];
        final updatedBadge = existingBadge.copyWith(
          acquiredCount: existingBadge.acquiredCount + 1,
        );
        updatedBadges = List.from(currentBadges);
        updatedBadges[existingIndex] = updatedBadge;
      } else {
        // 新規バッジとして追加
        final newBadge = Badge(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          type: type,
          rank: rank,
          acquiredDate: DateTime.now(),
          acquiredCount: 1,
        );
        updatedBadges = [...currentBadges, newBadge];
      }

      await storageService.saveBadges(updatedBadges);
      return updatedBadges;
    });
  }
}
