import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/punch_card.dart';
import '../models/badge_enums.dart';
import '../providers/punch_card_provider.dart';
import '../controllers/punch_card_manager.dart';

/// S5.5: パンチカード画面
///
/// 今週（月曜日～日曜日）に獲得したバッジを15スロットのグリッドで表示し、
/// ボーナスXPの獲得状況を確認できる画面。
class PunchCardScreen extends ConsumerWidget {
  const PunchCardScreen({super.key});

  /// バッジタイプに対応するIconを返す
  static IconData _getBadgeIcon(BadgeType type) {
    switch (type) {
      case BadgeType.dailyWorker:
        return Icons.work;
      case BadgeType.longTime:
        return Icons.timer;
      case BadgeType.streak:
        return Icons.local_fire_department;
      case BadgeType.multiTask:
        return Icons.view_module;
      case BadgeType.marathon:
        return Icons.run_circle;
      case BadgeType.nighter:
        return Icons.nightlight_round;
      case BadgeType.mornings:
        return Icons.wb_sunny;
      case BadgeType.milestone:
        return Icons.emoji_events;
    }
  }

  /// バッジランクに対応する枠線色を返す
  static Color _getRankColor(BadgeRank rank) {
    switch (rank) {
      case BadgeRank.bronze:
        return Colors.brown.shade400;
      case BadgeRank.silver:
        return Colors.grey.shade400;
      case BadgeRank.gold:
        return Colors.amber.shade600;
      case BadgeRank.platinum:
        return Colors.blueGrey.shade300;
    }
  }

  /// バッジタイプに対応する説明文を返す
  static String _getBadgeDescription(BadgeType type) {
    switch (type) {
      case BadgeType.dailyWorker:
        return '毎日作業すると獲得できるバッジです。\n継続的な努力を評価します！';
      case BadgeType.longTime:
        return '一度に長時間作業すると獲得できるバッジです。\n集中力の高さを評価します！';
      case BadgeType.streak:
        return '連続して毎日作業すると獲得できるバッジです。\n継続は力なり！';
      case BadgeType.multiTask:
        return '複数のカテゴリーで作業すると獲得できるバッジです。\n幅広いスキルを評価します！';
      case BadgeType.marathon:
        return '一日に長時間を累積して作業すると獲得できるバッジです。\n持久力を評価します！';
      case BadgeType.nighter:
        return '夜間（20:00-0:00）に作業すると獲得できるバッジです。\n夜型のあなたに！';
      case BadgeType.mornings:
        return '早朝（5:00-9:00）に作業すると獲得できるバッジです。\n朝型のあなたに！';
      case BadgeType.milestone:
        return '総作業時間でマイルストーンを達成すると獲得できるバッジです。\n総努力量を評価します！';
    }
  }

  /// 週の期間を表示用にフォーマット
  /// 例: "2026/2/3 (月) ～ 2/9 (日)"
  static String _formatWeekPeriod(DateTime weekStartDate) {
    final weekEndDate = weekStartDate.add(const Duration(days: 6));
    final startFormat = DateFormat('yyyy/M/d (E)', 'ja_JP');
    final endFormat = DateFormat('M/d (E)', 'ja_JP');

    return '${startFormat.format(weekStartDate)} ～ ${endFormat.format(weekEndDate)}';
  }

  /// 獲得したボーナスXPの合計を計算
  static int _calculateTotalBonusXp(int filledCount) {
    int total = 0;
    for (int i = 0; i < filledCount; i++) {
      total += PunchCardManager.bonusXpArray[i];
    }
    return total;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final punchCardAsync = ref.watch(punchCardProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'パンチカード',
          style: TextStyle(fontFamily: 'MaruMonica', color: Colors.white),
        ),
        backgroundColor: const Color(0xFF287DFF),
        elevation: 2,
        automaticallyImplyLeading: false, // 左上の戻る矢印を非表示
      ),
      body: punchCardAsync.when(
        data: (punchCard) => _buildPunchCardContent(context, punchCard),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => const Center(
          child: Text(
            'パンチカードの読み込みに失敗しました',
            style: TextStyle(
              fontFamily: 'MaruMonica',
              fontSize: 16,
              color: Colors.red,
            ),
          ),
        ),
      ),
      // 開発用：DEBUGモード時のみダミーバッジ追加ボタンを表示
      floatingActionButton: kDebugMode
          ? _buildDebugFAB(context, ref, punchCardAsync)
          : null,
    );
  }

  /// パンチカードのメインコンテンツ
  Widget _buildPunchCardContent(BuildContext context, PunchCard punchCard) {
    final totalBonusXp = _calculateTotalBonusXp(punchCard.filledCount);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // ヘッダーセクション
          _buildHeaderSection(punchCard.weekStartDate),
          const SizedBox(height: 16),

          // 進捗表示
          _buildProgressSection(punchCard.filledCount, totalBonusXp),
          const SizedBox(height: 24),

          // パンチカードグリッド
          _buildPunchCardGrid(context, punchCard),
          const SizedBox(height: 64),

          // 閉じるボタン
          _buildCloseButton(context),
        ],
      ),
    );
  }

  /// ヘッダーセクション：週期間表示
  Widget _buildHeaderSection(DateTime weekStartDate) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          const Text(
            '今週のパンチカード',
            style: TextStyle(
              fontFamily: 'MaruMonica',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            _formatWeekPeriod(weekStartDate),
            style: const TextStyle(
              fontFamily: 'MaruMonica',
              fontSize: 16,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// 進捗表示：スロット達成数とボーナスXP合計
  Widget _buildProgressSection(int filledCount, int totalBonusXp) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            '$filledCount / 15 スロット達成',
            style: const TextStyle(
              fontFamily: 'MaruMonica',
              fontSize: 16,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            '獲得ボーナスXP: $totalBonusXp XP',
            style: const TextStyle(
              fontFamily: 'MaruMonica',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF287DFF),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// パンチカードグリッド：5列×3行の15スロット
  Widget _buildPunchCardGrid(BuildContext context, PunchCard punchCard) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        childAspectRatio: 1.0,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: 15,
      itemBuilder: (builderContext, index) {
        final isFilled = index < punchCard.filledCount;

        if (isFilled) {
          // 埋まっているスロット：バッジ表示
          final slot = punchCard.slots[index];
          return _buildFilledSlot(context, slot);
        } else {
          // 空いているスロット：ボーナスXP表示
          final bonusXp = PunchCardManager.bonusXpArray[index];
          return _buildEmptySlot(bonusXp);
        }
      },
    );
  }

  /// 埋まっているスロット：バッジアイコン + ランク色枠線 + バッジ名
  Widget _buildFilledSlot(BuildContext context, PunchCardSlot slot) {
    final icon = _getBadgeIcon(slot.badgeType);
    final rankColor = _getRankColor(slot.rank);

    return InkWell(
      onTap: () => _showBadgeDetail(context, slot),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: rankColor, width: 3),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: rankColor, size: 28),
            const SizedBox(height: 2),
            Text(
              slot.badgeType.label,
              style: const TextStyle(
                fontFamily: 'MaruMonica',
                fontSize: 9,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// 空いているスロット：ボーナスXP表示
  Widget _buildEmptySlot(int bonusXp) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[400]!, width: 1),
      ),
      child: Center(
        child: Text(
          '$bonusXp XP',
          style: const TextStyle(
            fontFamily: 'MaruMonica',
            fontSize: 14,
            color: Colors.black54,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  /// 閉じるボタン：ProgressScreenに戻る
  Widget _buildCloseButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => Navigator.pop(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF287DFF),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Text(
          '閉じる',
          style: TextStyle(
            fontFamily: 'MaruMonica',
            fontSize: 16,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  /// 開発用：ダミーバッジ追加用のフローティングアクションボタン
  Widget? _buildDebugFAB(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<PunchCard> punchCardAsync,
  ) {
    return punchCardAsync.maybeWhen(
      data: (punchCard) {
        // すでに15個埋まっている場合は非表示
        if (punchCard.filledCount >= 15) {
          return null;
        }

        return FloatingActionButton.extended(
          onPressed: () => _showDebugMenu(context, ref, punchCard),
          backgroundColor: Colors.orange,
          icon: const Icon(Icons.bug_report),
          label: const Text('デバッグ', style: TextStyle(fontFamily: 'MaruMonica')),
        );
      },
      orElse: () => null,
    );
  }

  /// 開発用：ダミーバッジ追加メニューを表示
  void _showDebugMenu(
    BuildContext context,
    WidgetRef ref,
    PunchCard currentCard,
  ) {
    final remainingSlots = 15 - currentCard.filledCount;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          '開発用メニュー',
          style: TextStyle(fontFamily: 'MaruMonica'),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '現在: ${currentCard.filledCount}/15 スロット',
              style: const TextStyle(fontFamily: 'MaruMonica'),
            ),
            Text(
              '残り: $remainingSlots スロット',
              style: const TextStyle(fontFamily: 'MaruMonica'),
            ),
            const SizedBox(height: 16),
            const Text(
              'ダミーバッジを追加:',
              style: TextStyle(
                fontFamily: 'MaruMonica',
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'キャンセル',
              style: TextStyle(fontFamily: 'MaruMonica'),
            ),
          ),
          if (remainingSlots >= 1)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _addDummyBadges(context, ref, currentCard, 1);
              },
              child: const Text(
                '+1個',
                style: TextStyle(fontFamily: 'MaruMonica'),
              ),
            ),
          if (remainingSlots >= 3)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _addDummyBadges(context, ref, currentCard, 3);
              },
              child: const Text(
                '+3個',
                style: TextStyle(fontFamily: 'MaruMonica'),
              ),
            ),
          if (remainingSlots >= 5)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _addDummyBadges(context, ref, currentCard, 5);
              },
              child: const Text(
                '+5個',
                style: TextStyle(fontFamily: 'MaruMonica'),
              ),
            ),
          if (remainingSlots > 0)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _addDummyBadges(context, ref, currentCard, remainingSlots);
              },
              child: Text(
                '全て埋める ($remainingSlots個)',
                style: const TextStyle(fontFamily: 'MaruMonica'),
              ),
            ),
        ],
      ),
    );
  }

  /// 開発用：ダミーバッジを追加してプロバイダーを更新
  Future<void> _addDummyBadges(
    BuildContext context,
    WidgetRef ref,
    PunchCard currentCard,
    int count,
  ) async {
    final manager = PunchCardManager();
    final updatedCard = manager.addDummyBadges(currentCard, count);

    // プロバイダーの状態を直接更新
    await ref.read(punchCardProvider.notifier).updatePunchCard(updatedCard);

    // スナックバーで通知
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'ダミーバッジを$count個追加しました',
            style: const TextStyle(fontFamily: 'MaruMonica'),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  /// バッジ詳細ダイアログを表示
  void _showBadgeDetail(BuildContext context, PunchCardSlot slot) {
    final icon = _getBadgeIcon(slot.badgeType);
    final rankColor = _getRankColor(slot.rank);
    final description = _getBadgeDescription(slot.badgeType);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(icon, color: rankColor, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    slot.badgeType.label,
                    style: const TextStyle(
                      fontFamily: 'MaruMonica',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    slot.rank.label,
                    style: TextStyle(
                      fontFamily: 'MaruMonica',
                      fontSize: 14,
                      color: rankColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: Text(
          description,
          style: const TextStyle(
            fontFamily: 'MaruMonica',
            fontSize: 14,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              '閉じる',
              style: TextStyle(fontFamily: 'MaruMonica'),
            ),
          ),
        ],
      ),
    );
  }
}
