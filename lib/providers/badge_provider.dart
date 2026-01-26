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

/// 全バッジ統計を提供するプロバイダ
///
/// badgesProviderの読み取り専用ラッパー。セマンティックな明確さのために分離。
/// - badgesProvider: 現在のバッジリストへの直接アクセス（Notifier操作用）
/// - allBadgesProvider: 統計表示用の読み取り専用ビュー（UI表示用）
///
/// 将来的にフィルタリングや変換ロジックを追加する可能性があるため、
/// 間接レイヤーとして維持。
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
  ///
  /// 保存に失敗した場合は例外をスローします。
  ///
  /// 注意：このメソッドは並行呼び出しに対応していません。
  /// 呼び出し側でBadgeのバリデーション（id重複、acquiredCount > 0等）を行ってください。
  Future<void> addBadge(Badge badge) async {
    // レースコンディション防止：loading設定前に現在の値をキャプチャ
    final currentBadges = state.value ?? [];
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final updatedBadges = [...currentBadges, badge];

      final success = await storageService.saveBadges(updatedBadges);
      if (!success) {
        throw Exception('バッジの保存に失敗しました');
      }
      return updatedBadges;
    });
  }

  /// 特定のバッジタイプ・ランクを更新（獲得回数インクリメント）
  ///
  /// 保存に失敗した場合は例外をスローします。
  /// 該当バッジが存在しない場合は新規作成されます。
  ///
  /// 注意：このメソッドは並行呼び出しに対応していません。
  Future<void> updateBadgeCount(BadgeType type, BadgeRank rank) async {
    // レースコンディション防止：loading設定前に現在の値をキャプチャ
    final currentBadges = state.value ?? [];
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);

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
        // ID生成：タイムスタンプ + タイプ + ランクで一意性を確保
        // （同一タイプ・ランクのバッジは1つしか存在しないため衝突しない）
        final now = DateTime.now();
        final newBadge = Badge(
          id: '${now.millisecondsSinceEpoch}_${type.name}_${rank.name}',
          type: type,
          rank: rank,
          acquiredDate: now,
          acquiredCount: 1,
        );
        updatedBadges = [...currentBadges, newBadge];
      }

      final success = await storageService.saveBadges(updatedBadges);
      if (!success) {
        throw Exception('バッジカウントの更新に失敗しました');
      }
      return updatedBadges;
    });
  }
}
