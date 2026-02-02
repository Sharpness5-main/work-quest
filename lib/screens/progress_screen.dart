import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/user_progress_provider.dart';
import '../providers/work_record_provider.dart';
import '../providers/category_provider.dart';
import '../providers/badge_provider.dart';
import '../controllers/xp_calculator.dart';
import '../models/user_progress.dart';
import '../models/work_record.dart';
import '../models/work_category.dart';
import '../models/badge.dart' as badge_model;
import '../models/badge_enums.dart';
import '../widgets/app_bottom_navigation.dart';

/// S5: 進捗確認画面
///
/// ユーザーの進捗状況を表示する画面：
/// - レベル・XP表示
/// - XPプログレスバー
/// - 統計情報（総作業時間、連続日数、今月の作業時間、カテゴリ別作業時間）
/// - バッジ統計（種類別・ランク別）
/// - パンチカード表示ボタン（準備中）
class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  /// XP計算機（ビルドごとの再作成を避ける）
  static final _xpCalculator = XPCalculator();

  /// BottomNavigationBarのタップ処理
  void _onNavTap(int index) {
    if (index == NavIndex.progress) {
      // 既に進捗画面にいる場合は何もしない
      return;
    }

    if (index == NavIndex.home) {
      // S1（ホーム画面）に戻る
      Navigator.popUntil(context, (route) => route.isFirst);
    } else if (index == NavIndex.category) {
      // S2（作業内容管理画面）
      Navigator.pushReplacementNamed(context, '/category');
    } else if (index == NavIndex.history) {
      // S3（履歴画面）
      Navigator.pushReplacementNamed(context, '/history');
    }
  }

  /// SnackBar表示
  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'MaruMonica'),
        ),
        backgroundColor: isError ? Colors.red : null,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// パンチカード表示ボタン押下
  void _onPunchCardTap() {
    _showSnackBar('パンチカード機能は準備中です');
  }

  @override
  Widget build(BuildContext context) {
    final userProgressAsync = ref.watch(userProgressProvider);
    final workRecordsAsync = ref.watch(workRecordsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final badgesAsync = ref.watch(badgesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('進捗確認', style: TextStyle(fontFamily: 'MaruMonica')),
        automaticallyImplyLeading: false, // 戻るボタンなし
        elevation: 2,
        backgroundColor: const Color(0xFF287DFF),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // レベル・XP・統計・バッジを順に表示
            userProgressAsync.when(
              data: (progress) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // レベル表示
                  _buildLevelCard(progress),
                  const SizedBox(height: 16),

                  // XPカード
                  _buildXpCard(progress),
                  const SizedBox(height: 16),

                  // 統計情報カード
                  workRecordsAsync.when(
                    data: (records) => categoriesAsync.when(
                      data: (categories) =>
                          _buildStatisticsCard(progress, records, categories),
                      loading: () => _buildLoadingCard('統計情報'),
                      error: (error, _) => _buildErrorCard('統計情報の読み込みエラー'),
                    ),
                    loading: () => _buildLoadingCard('統計情報'),
                    error: (error, _) => _buildErrorCard('統計情報の読み込みエラー'),
                  ),
                  const SizedBox(height: 16),

                  // バッジ統計カード
                  badgesAsync.when(
                    data: (badges) => _buildBadgeStatisticsCard(badges),
                    loading: () => _buildLoadingCard('バッジ統計'),
                    error: (error, _) => _buildErrorCard('バッジ統計の読み込みエラー'),
                  ),
                  const SizedBox(height: 16),

                  // パンチカードボタン
                  _buildPunchCardButton(),
                ],
              ),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, _) => const Center(
                child: Text(
                  '進捗データの読み込みに失敗しました',
                  style: TextStyle(fontFamily: 'MaruMonica'),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: NavIndex.progress,
        onTap: _onNavTap,
      ),
    );
  }

  /// レベル表示カード
  Widget _buildLevelCard(UserProgress progress) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.zero,
        border: Border.all(color: const Color(0xFF287DFF), width: 2),
      ),
      child: Center(
        child: Text(
          'Level ${progress.level}',
          style: const TextStyle(
            fontFamily: 'HeadUpDaisy',
            fontSize: 48,
            color: Color(0xFF287DFF),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  /// XPカード
  Widget _buildXpCard(UserProgress progress) {
    final nextLevelXp = _xpCalculator.calculateNextLevelXp(progress.level + 1);
    final currentLevelBaseXp = progress.level > 0
        ? _xpCalculator.calculateNextLevelXp(progress.level)
        : 0;
    final xpInCurrentLevel = progress.xp - currentLevelBaseXp;
    final xpNeededForLevel = nextLevelXp - currentLevelBaseXp;
    final progressValue = (xpInCurrentLevel / xpNeededForLevel).clamp(0.0, 1.0);
    final percentage = (progressValue * 100).toStringAsFixed(1);
    final remaining = (nextLevelXp - progress.xp)
        .clamp(0, double.infinity)
        .toInt();

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey, width: 2),
        borderRadius: BorderRadius.zero,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: Color(0xFF287DFF)),
              SizedBox(width: 8),
              Text(
                'XP情報',
                style: TextStyle(
                  fontFamily: 'MaruMonica',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            '現在のXP',
            style: TextStyle(fontFamily: 'MaruMonica', fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            '${_formatNumber(progress.xp)} / ${_formatNumber(nextLevelXp)}',
            style: const TextStyle(
              fontFamily: 'HeadUpDaisy',
              fontSize: 28,
              color: Color(0xFF287DFF),
            ),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: progressValue,
            backgroundColor: Colors.grey[300],
            color: const Color(0xFF287DFF),
            minHeight: 20,
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              '$percentage%',
              style: const TextStyle(
                fontFamily: 'MaruMonica',
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            '次のレベルまで',
            style: TextStyle(fontFamily: 'MaruMonica', fontSize: 14),
          ),
          Text(
            'あと ${_formatNumber(remaining)} XP',
            style: const TextStyle(
              fontFamily: 'MaruMonica',
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// 統計情報カード
  Widget _buildStatisticsCard(
    UserProgress progress,
    List<WorkRecord> records,
    List<WorkCategory> categories,
  ) {
    // 総作業時間（recordsから直接計算）
    // Note: 編集・削除に対して常に正確な値を表示するため、全レコードから再計算
    // レコード数が10万件を超える場合は月次集計への移行を検討（Phase 6.x以降）
    final totalWorkTime = records.fold<int>(
      0,
      (sum, record) => sum + record.duration,
    );
    final totalTimeStr = _formatDuration(totalWorkTime);

    // 連続作業日数
    final streakStr = _formatStreak(progress);

    // 今月の作業時間
    final thisMonthTime = _calculateThisMonthTime(records);
    final thisMonthStr = _formatDuration(thisMonthTime);

    // カテゴリ別作業時間（上位5件）
    final topCategories = _calculateTopCategories(records, categories);

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey, width: 2),
        borderRadius: BorderRadius.zero,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.bar_chart, color: Color(0xFF287DFF)),
              SizedBox(width: 8),
              Text(
                '統計情報',
                style: TextStyle(
                  fontFamily: 'MaruMonica',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildStatItem(Icons.timer, '総作業時間', totalTimeStr),
          const SizedBox(height: 12),
          _buildStatItem(Icons.local_fire_department, '連続作業日数', streakStr),
          const SizedBox(height: 12),
          _buildStatItem(Icons.calendar_today, '今月の作業時間', thisMonthStr),
          const SizedBox(height: 12),
          _buildStatItem(Icons.folder, 'カテゴリ別作業時間（上位5件）', ''),
          if (topCategories.isEmpty)
            const Padding(
              padding: EdgeInsets.only(left: 32.0, top: 4),
              child: Text(
                '作業記録がありません',
                style: TextStyle(fontFamily: 'MaruMonica', fontSize: 14),
              ),
            ),
          ...topCategories.asMap().entries.map((entry) {
            final rank = entry.key + 1;
            final item = entry.value;
            return Padding(
              padding: const EdgeInsets.only(left: 32.0, top: 4),
              child: Text(
                '$rank. ${item['name']}: ${item['time']}',
                style: const TextStyle(fontFamily: 'MaruMonica', fontSize: 16),
              ),
            );
          }),
        ],
      ),
    );
  }

  /// 統計項目
  Widget _buildStatItem(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF287DFF), size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'MaruMonica',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (value.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontFamily: 'MaruMonica',
                      fontSize: 16,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// バッジ統計カード
  Widget _buildBadgeStatisticsCard(List<badge_model.Badge> badges) {
    // 種類別集計
    final typeStats = <BadgeType, int>{};
    for (final type in BadgeType.values) {
      typeStats[type] = badges.where((b) => b.type == type).length;
    }

    // ランク別集計
    final rankStats = <BadgeRank, int>{};
    for (final rank in BadgeRank.values) {
      rankStats[rank] = badges.where((b) => b.rank == rank).length;
    }

    final totalBadges = badges.length;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey, width: 2),
        borderRadius: BorderRadius.zero,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('🏅', style: TextStyle(fontSize: 20)),
              SizedBox(width: 8),
              Text(
                'バッジ統計',
                style: TextStyle(
                  fontFamily: 'MaruMonica',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '獲得バッジ数: $totalBadges個',
            style: const TextStyle(
              fontFamily: 'MaruMonica',
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '種類別:',
            style: TextStyle(
              fontFamily: 'MaruMonica',
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...BadgeType.values.map((type) {
            final count = typeStats[type] ?? 0;
            final name = _getBadgeTypeName(type);
            return Padding(
              padding: const EdgeInsets.only(left: 16.0, bottom: 4),
              child: Text(
                '・$name: $count個',
                style: const TextStyle(fontFamily: 'MaruMonica', fontSize: 14),
              ),
            );
          }),
          const SizedBox(height: 12),
          const Text(
            'ランク別:',
            style: TextStyle(
              fontFamily: 'MaruMonica',
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...BadgeRank.values.map((rank) {
            final count = rankStats[rank] ?? 0;
            final emoji = _getRankEmoji(rank);
            final name = _getRankName(rank);
            return Padding(
              padding: const EdgeInsets.only(left: 16.0, bottom: 4),
              child: Text(
                '$emoji $name: $count個',
                style: const TextStyle(fontFamily: 'MaruMonica', fontSize: 14),
              ),
            );
          }),
        ],
      ),
    );
  }

  /// パンチカードボタン
  Widget _buildPunchCardButton() {
    return ElevatedButton.icon(
      onPressed: _onPunchCardTap,
      icon: const Text('📋', style: TextStyle(fontSize: 20)),
      label: const Text(
        'パンチカードを見る',
        style: TextStyle(fontFamily: 'MaruMonica', fontSize: 16),
      ),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: const RoundedRectangleBorder(),
        backgroundColor: const Color(0xFF287DFF),
      ),
    );
  }

  /// ローディングカード
  Widget _buildLoadingCard(String title) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey, width: 2),
        borderRadius: BorderRadius.zero,
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'MaruMonica',
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          const CircularProgressIndicator(),
        ],
      ),
    );
  }

  /// エラーカード
  Widget _buildErrorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.red, width: 2),
        borderRadius: BorderRadius.zero,
      ),
      child: Text(
        message,
        style: const TextStyle(fontFamily: 'MaruMonica', color: Colors.red),
      ),
    );
  }

  /// 数値をカンマ区切りでフォーマット
  String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  /// 秒数を「XX時間YY分」形式にフォーマット
  String _formatDuration(int seconds) {
    if (seconds == 0) return '0時間 0分';

    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;

    if (hours > 0 && minutes > 0) {
      return '$hours時間 $minutes分';
    } else if (hours > 0) {
      return '$hours時間';
    } else {
      return '$minutes分';
    }
  }

  /// 連続日数をフォーマット
  String _formatStreak(UserProgress progress) {
    if (progress.consecutiveDays == 0) return '0日連続';

    // lastWorkDateが今日または昨日かチェック
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final lastWorkDay = DateTime(
      progress.lastWorkDate.year,
      progress.lastWorkDate.month,
      progress.lastWorkDate.day,
    );

    if (lastWorkDay == today || lastWorkDay == yesterday) {
      return '${progress.consecutiveDays}日連続';
    } else {
      // 連続記録が途切れている
      return '0日連続 (最後: ${progress.lastWorkDate.year}/${progress.lastWorkDate.month}/${progress.lastWorkDate.day})';
    }
  }

  /// 今月の作業時間を計算
  int _calculateThisMonthTime(List<WorkRecord> records) {
    final now = DateTime.now();
    final thisMonth = records.where((record) {
      return record.timestamp.year == now.year &&
          record.timestamp.month == now.month;
    });

    return thisMonth.fold<int>(0, (sum, record) => sum + record.duration);
  }

  /// カテゴリ別作業時間の上位5件を計算
  List<Map<String, String>> _calculateTopCategories(
    List<WorkRecord> records,
    List<WorkCategory> categories,
  ) {
    if (records.isEmpty) return [];

    // カテゴリIDごとに合計時間を集計
    final categoryTimes = <String, int>{};
    for (final record in records) {
      categoryTimes[record.categoryId] =
          (categoryTimes[record.categoryId] ?? 0) + record.duration;
    }

    // 秒数の降順でソート
    final sortedEntries = categoryTimes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // 上位5件を取得
    final top5 = sortedEntries.take(5).toList();

    // カテゴリ名と時間をフォーマット
    return top5.map((entry) {
      final categoryId = entry.key;
      final seconds = entry.value;

      // カテゴリ名を取得
      final category = categories.firstWhere(
        (cat) => cat.id == categoryId,
        orElse: () =>
            WorkCategory(id: categoryId, name: '不明', createdAt: DateTime.now()),
      );

      final hours = seconds ~/ 3600;
      final minutes = (seconds % 3600) ~/ 60;
      String timeStr;
      if (hours > 0 && minutes > 0) {
        timeStr = '${hours}h ${minutes}m';
      } else if (hours > 0) {
        timeStr = '${hours}h';
      } else {
        timeStr = '${minutes}m';
      }

      return {'name': category.name, 'time': timeStr};
    }).toList();
  }

  /// バッジタイプ名を取得
  String _getBadgeTypeName(BadgeType type) {
    switch (type) {
      case BadgeType.dailyWorker:
        return 'デイリーワーカー';
      case BadgeType.longTime:
        return 'ロングタイム';
      case BadgeType.streak:
        return 'ストリーク';
      case BadgeType.multiTask:
        return 'マルチタスク';
      case BadgeType.marathon:
        return 'マラソン';
      case BadgeType.nighter:
        return '夜型';
      case BadgeType.mornings:
        return '朝型';
      case BadgeType.milestone:
        return 'マイルストーン';
    }
  }

  /// ランク絵文字を取得
  String _getRankEmoji(BadgeRank rank) {
    switch (rank) {
      case BadgeRank.bronze:
        return '🥉';
      case BadgeRank.silver:
        return '🥈';
      case BadgeRank.gold:
        return '🥇';
      case BadgeRank.platinum:
        return '💎';
    }
  }

  /// ランク名を取得
  String _getRankName(BadgeRank rank) {
    switch (rank) {
      case BadgeRank.bronze:
        return 'Bronze';
      case BadgeRank.silver:
        return 'Silver';
      case BadgeRank.gold:
        return 'Gold';
      case BadgeRank.platinum:
        return 'Platinum';
    }
  }
}
