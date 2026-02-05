import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/badge.dart' as app_models;
import '../models/badge_enums.dart';
import '../models/user_progress.dart';
import '../models/work_record.dart';
import '../controllers/xp_calculator.dart';
import '../controllers/badge_manager.dart';
import '../controllers/punch_card_manager.dart';
import '../providers/user_progress_provider.dart';
import '../providers/badge_provider.dart';
import '../providers/punch_card_provider.dart';
import '../providers/work_record_provider.dart';
import '../providers/timer_provider.dart';
import '../utils/badge_ui_helpers.dart';

/// ResultScreenに渡すパラメータ
class ResultScreenParams {
  final String categoryId;
  final String categoryName;
  final int durationSeconds;
  final DateTime startTime;
  final DateTime endTime;

  const ResultScreenParams({
    required this.categoryId,
    required this.categoryName,
    required this.durationSeconds,
    required this.startTime,
    required this.endTime,
  });
}

/// XP計算結果を保持するクラス
class XpBreakdown {
  final int baseXp;
  final int badgeBonusXp;
  final int slotBonusXp;
  final int totalXp;
  final List<app_models.Badge> earnedBadges;
  final int newSlotsCount;

  const XpBreakdown({
    required this.baseXp,
    required this.badgeBonusXp,
    required this.slotBonusXp,
    required this.totalXp,
    required this.earnedBadges,
    required this.newSlotsCount,
  });
}

/// S1.5: 作業結果確認画面
///
/// 作業完了後にXP内訳、獲得バッジ、レベルアップ情報を表示。
/// 保存ボタンでデータを永続化し、ホーム画面に戻る。
class ResultScreen extends ConsumerStatefulWidget {
  final ResultScreenParams params;

  const ResultScreen({super.key, required this.params});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen>
    with SingleTickerProviderStateMixin {
  /// XP計算機
  static final _xpCalculator = XPCalculator();

  /// バッジ判定エンジン
  static final _badgeManager = BadgeManager();

  /// パンチカード管理機
  static final _punchCardManager = PunchCardManager();

  /// 計算済みXP内訳（initState時に計算）
  XpBreakdown? _xpBreakdown;

  /// 旧レベル（レベルアップ判定用）
  int _oldLevel = 0;

  /// 新レベル（計算後）
  int _newLevel = 0;

  /// 保存前のトータルXP（計算時に保持）
  int _oldTotalXp = 0;

  /// 保存後のトータルXP（計算時に保持）
  int _newTotalXp = 0;

  /// 保存完了フラグ
  bool _isSaved = false;

  /// データ読み込みリトライカウンター
  int _retryCount = 0;

  /// 最大リトライ回数
  static const int _maxRetries = 10;

  /// アニメーションコントローラ（バッジフェードイン用）
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // アニメーション設定
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );

    // XP計算を非同期で実行
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateXpBreakdown();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  /// XP内訳を計算
  Future<void> _calculateXpBreakdown() async {
    final userProgressAsync = ref.read(userProgressProvider);
    final badgesAsync = ref.read(badgesProvider);
    final punchCardAsync = ref.read(punchCardProvider);

    // すべてのデータが利用可能か確認
    final userProgress = userProgressAsync.value;
    final existingBadges = badgesAsync.value ?? [];
    final punchCard = punchCardAsync.value;

    if (userProgress == null || punchCard == null) {
      // リトライ回数をチェック
      _retryCount++;
      if (_retryCount >= _maxRetries) {
        // 最大リトライ回数に達した場合はエラー表示
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'データの読み込みに失敗しました。アプリを再起動してください。',
                style: TextStyle(fontFamily: 'MaruMonica'),
              ),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 5),
            ),
          );
        }
        return;
      }
      // データが読み込まれていない場合は少し待って再試行
      await Future.delayed(const Duration(milliseconds: 100));
      if (mounted) {
        _calculateXpBreakdown();
      }
      return;
    }

    // 旧レベルと旧XPを保存
    _oldLevel = userProgress.level;
    _oldTotalXp = userProgress.xp;

    // 1. 基本XP計算
    final baseXp = _xpCalculator.calculateBaseXp(widget.params.durationSeconds);

    // 2. バッジ判定
    final earnedBadges = _evaluateBadges(
      userProgress: userProgress,
      existingBadges: existingBadges,
    );

    // 3. バッジボーナスXP計算
    int badgeBonusXp = 0;
    for (final badge in earnedBadges) {
      badgeBonusXp += _getBadgeXp(badge.type, badge.rank);
    }

    // 4. スロットボーナスXP計算
    // 新規スロットとなるバッジのみカウント（ランク更新は除外）
    int slotBonusXp = 0;
    int newSlotsCount = 0;

    for (final badge in earnedBadges) {
      // 既存スロットに同タイプがあるか確認
      final existingSlotIndex = punchCard.slots.indexWhere(
        (slot) => slot.badgeType == badge.type,
      );

      // 既存スロットがない場合のみ新規スロット
      if (existingSlotIndex == -1) {
        final currentFilledWithNew = punchCard.filledCount + newSlotsCount;
        if (currentFilledWithNew < PunchCardManager.maxSlots) {
          slotBonusXp += _punchCardManager.calculateBonusXp(
            currentFilledWithNew + 1,
          );
          newSlotsCount++;
        }
      }
    }

    // 5. 合計XP
    final totalXp = baseXp + badgeBonusXp + slotBonusXp;

    // 6. 新レベル計算
    _newTotalXp = _oldTotalXp + totalXp;
    _newLevel = _xpCalculator.getCurrentLevel(_newTotalXp);

    setState(() {
      _xpBreakdown = XpBreakdown(
        baseXp: baseXp,
        badgeBonusXp: badgeBonusXp,
        slotBonusXp: slotBonusXp,
        totalXp: totalXp,
        earnedBadges: earnedBadges,
        newSlotsCount: newSlotsCount,
      );
    });

    // バッジアニメーション開始
    if (earnedBadges.isNotEmpty) {
      _animationController.forward();
    }

    // 自動保存を実行
    await _saveData();
  }

  /// データを保存（ResultScreen表示時に自動実行）
  Future<void> _saveData() async {
    if (_isSaved || _xpBreakdown == null) return;

    try {
      final breakdown = _xpBreakdown!;

      // 1. 作業記録を追加
      final workRecord = WorkRecord(
        id: '${DateTime.now().millisecondsSinceEpoch}_${widget.params.categoryId}',
        categoryId: widget.params.categoryId,
        duration: widget.params.durationSeconds,
        timestamp: widget.params.endTime,
        xpGained: breakdown.totalXp,
      );
      await ref.read(workRecordsProvider.notifier).addWorkRecord(workRecord);

      // 2. バッジを追加
      for (final badge in breakdown.earnedBadges) {
        await ref
            .read(badgesProvider.notifier)
            .updateBadgeCount(badge.type, badge.rank);
      }

      // 3. パンチカードにバッジを追加
      for (final badge in breakdown.earnedBadges) {
        await ref.read(punchCardProvider.notifier).addBadgeToPunchCard(badge);
      }

      // 4. ユーザー進捗を更新
      final currentProgress = ref.read(userProgressProvider).value;
      if (currentProgress != null) {
        // 連続日数の計算：lastWorkDateと比較して判定
        final newConsecutiveDays = _calculateConsecutiveDays(
          currentProgress.lastWorkDate,
          currentProgress.consecutiveDays,
        );

        final updatedProgress = currentProgress.copyWith(
          xp: currentProgress.xp + breakdown.totalXp,
          level: _newLevel,
          totalWorkTime:
              currentProgress.totalWorkTime + widget.params.durationSeconds,
          consecutiveDays: newConsecutiveDays,
          lastWorkDate: widget.params.startTime,
        );
        await ref
            .read(userProgressProvider.notifier)
            .updateProgress(updatedProgress);
      }

      // 5. タイマーをリセット
      ref.read(timerProvider.notifier).resetTimer();

      if (mounted) {
        setState(() {
          _isSaved = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '保存に失敗しました: $e',
              style: const TextStyle(fontFamily: 'MaruMonica'),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// 連続日数を計算
  ///
  /// lastWorkDateと現在の作業日を比較して、連続日数を適切に計算します。
  /// - 昨日作業した場合: +1（ストリーク継続）
  /// - 今日既に作業した場合: 維持（同日なので変更なし）
  /// - それ以外（2日以上前）: 1にリセット（ストリーク途切れ）
  int _calculateConsecutiveDays(DateTime? lastWorkDate, int currentStreak) {
    final workDate = DateTime(
      widget.params.startTime.year,
      widget.params.startTime.month,
      widget.params.startTime.day,
    );

    if (lastWorkDate == null) {
      // 初回作業
      return 1;
    }

    final lastDate = DateTime(
      lastWorkDate.year,
      lastWorkDate.month,
      lastWorkDate.day,
    );

    final difference = workDate.difference(lastDate).inDays;

    if (difference == 0) {
      // 同日: ストリーク維持
      return currentStreak;
    } else if (difference == 1) {
      // 翌日: ストリーク継続（+1）
      return currentStreak + 1;
    } else {
      // 2日以上空いた: ストリークリセット
      return 1;
    }
  }

  /// バッジ判定を実行
  List<app_models.Badge> _evaluateBadges({
    required UserProgress userProgress,
    required List<app_models.Badge> existingBadges,
  }) {
    final List<app_models.Badge> earnedBadges = [];
    final duration = widget.params.durationSeconds;

    // 作業日は開始時刻の日付を基準にする（日付またぎ対応）
    final workDate = DateTime(
      widget.params.startTime.year,
      widget.params.startTime.month,
      widget.params.startTime.day,
    );

    // 作業日に既に獲得したバッジタイプを取得
    final workDateBadgeTypes = existingBadges
        .where((b) {
          final badgeDate = DateTime(
            b.acquiredDate.year,
            b.acquiredDate.month,
            b.acquiredDate.day,
          );
          return badgeDate == workDate;
        })
        .map((b) => b.type)
        .toSet();

    // デイリーワーカー判定
    final isFirstWorkDateCheck = !workDateBadgeTypes.contains(
      BadgeType.dailyWorker,
    );
    final dailyWorkerBadge = _badgeManager.checkDailyWorker(
      duration,
      isFirstWorkDateCheck,
    );
    if (dailyWorkerBadge != null) {
      earnedBadges.add(dailyWorkerBadge);
    }

    // ロングタイム判定（条件を満たせば毎回獲得可能）
    final longTimeBadge = _badgeManager.checkLongTime(duration);
    if (longTimeBadge != null) {
      earnedBadges.add(longTimeBadge);
    }

    // ストリーク判定（10分以上作業が条件、1日1回）
    if (duration >= 600) {
      // 連続日数を計算（lastWorkDateと比較）
      final newConsecutiveDays = _calculateConsecutiveDays(
        userProgress.lastWorkDate,
        userProgress.consecutiveDays,
      );
      final streakBadge = _badgeManager.checkStreak(newConsecutiveDays);
      if (streakBadge != null &&
          !workDateBadgeTypes.contains(BadgeType.streak)) {
        earnedBadges.add(streakBadge);
      }
    }

    // ナイター判定（20:00-0:00に開始、条件を満たせば毎回獲得可能）
    final startHour = widget.params.startTime.hour;
    if (startHour >= 20 || startHour == 0) {
      final nighterBadge = _badgeManager.checkNighter(
        widget.params.startTime,
        duration,
      );
      if (nighterBadge != null) {
        earnedBadges.add(nighterBadge);
      }
    }

    // モーニング判定（5:00-9:00に開始、条件を満たせば毎回獲得可能）
    if (startHour >= 5 && startHour < 9) {
      final morningsBadge = _badgeManager.checkMornings(
        widget.params.startTime,
        duration,
      );
      if (morningsBadge != null) {
        earnedBadges.add(morningsBadge);
      }
    }

    // マルチタスク判定（当日の作業カテゴリー数をカウント、1日1回）
    final workRecordsAsync = ref.read(workRecordsProvider);
    final allRecords = workRecordsAsync.value ?? [];

    // 当日の作業記録を取得
    final todayRecords = allRecords.where((record) {
      final recordDate = DateTime(
        record.timestamp.year,
        record.timestamp.month,
        record.timestamp.day,
      );
      return recordDate == workDate;
    }).toList();

    // 今回の作業を含めたカテゴリー数をカウント
    final categoryIds = <String>{};
    for (final record in todayRecords) {
      categoryIds.add(record.categoryId);
    }
    categoryIds.add(widget.params.categoryId); // 今回の作業を追加

    final multiTaskBadge = _badgeManager.checkMultiTask(categoryIds.length);
    if (multiTaskBadge != null) {
      // 当日に既に同じタイプのバッジを獲得している場合、ランク比較
      final existingMultiTask = existingBadges.firstWhere(
        (b) {
          final badgeDate = DateTime(
            b.acquiredDate.year,
            b.acquiredDate.month,
            b.acquiredDate.day,
          );
          return b.type == BadgeType.multiTask && badgeDate == workDate;
        },
        orElse: () => app_models.Badge(
          id: '',
          type: BadgeType.multiTask,
          rank: BadgeRank.bronze,
          acquiredDate: DateTime.now(),
          acquiredCount: 0,
        ),
      );

      // 初回獲得 または ランクアップの場合のみ追加
      if (existingMultiTask.acquiredCount == 0 ||
          multiTaskBadge.rank.index > existingMultiTask.rank.index) {
        earnedBadges.add(multiTaskBadge);
      }
    }

    // マラソン判定（当日の累積作業時間、1日1回）
    // 今回の作業を含めた当日の累積作業時間を計算
    int todayTotalSeconds = duration; // 今回の作業時間
    for (final record in todayRecords) {
      todayTotalSeconds += record.duration;
    }

    final marathonBadge = _badgeManager.checkMarathon(todayTotalSeconds);
    if (marathonBadge != null) {
      // 当日に既に同じタイプのバッジを獲得している場合、ランク比較
      final existingMarathon = existingBadges.firstWhere(
        (b) {
          final badgeDate = DateTime(
            b.acquiredDate.year,
            b.acquiredDate.month,
            b.acquiredDate.day,
          );
          return b.type == BadgeType.marathon && badgeDate == workDate;
        },
        orElse: () => app_models.Badge(
          id: '',
          type: BadgeType.marathon,
          rank: BadgeRank.bronze,
          acquiredDate: DateTime.now(),
          acquiredCount: 0,
        ),
      );

      // 初回獲得 または ランクアップの場合のみ追加
      if (existingMarathon.acquiredCount == 0 ||
          marathonBadge.rank.index > existingMarathon.rank.index) {
        earnedBadges.add(marathonBadge);
      }
    }

    // マイルストーン判定（10分以上作業が条件）
    if (duration >= 600) {
      final newTotalWorkTime = userProgress.totalWorkTime + duration;
      final milestoneBadge = _badgeManager.checkMilestone(newTotalWorkTime);
      if (milestoneBadge != null) {
        earnedBadges.add(milestoneBadge);
      }
    }

    return earnedBadges;
  }

  /// バッジタイプとランクからXPを取得
  int _getBadgeXp(BadgeType type, BadgeRank rank) {
    switch (type) {
      case BadgeType.dailyWorker:
        return 200;
      case BadgeType.longTime:
        switch (rank) {
          case BadgeRank.bronze:
            return 300;
          case BadgeRank.silver:
            return 700;
          case BadgeRank.gold:
            return 1500;
          case BadgeRank.platinum:
            return 3500;
        }
      case BadgeType.streak:
        switch (rank) {
          case BadgeRank.bronze:
            return 500;
          case BadgeRank.silver:
            return 1200;
          case BadgeRank.gold:
            return 2500;
          case BadgeRank.platinum:
            return 5000;
        }
      case BadgeType.multiTask:
        switch (rank) {
          case BadgeRank.bronze:
            return 300;
          case BadgeRank.silver:
            return 600;
          case BadgeRank.gold:
            return 1000;
          case BadgeRank.platinum:
            return 1500;
        }
      case BadgeType.marathon:
        switch (rank) {
          case BadgeRank.bronze:
            return 400;
          case BadgeRank.silver:
            return 900;
          case BadgeRank.gold:
            return 2000;
          case BadgeRank.platinum:
            return 5000;
        }
      case BadgeType.nighter:
        return 250;
      case BadgeType.mornings:
        return 400;
      case BadgeType.milestone:
        switch (rank) {
          case BadgeRank.bronze:
            return 1000;
          case BadgeRank.silver:
            return 2000;
          case BadgeRank.gold:
            return 3500;
          case BadgeRank.platinum:
            return 6000;
        }
    }
  }

  /// 画面を閉じてホームに戻る
  void _returnToHome() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('作業結果', style: TextStyle(fontFamily: 'MaruMonica')),
        elevation: 0,
        backgroundColor: const Color(0xFF287DFF),
        automaticallyImplyLeading: false, // 戻るボタンを非表示
      ),
      body: _xpBreakdown == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 完了メッセージ
                    _buildCompletionMessage(),
                    const SizedBox(height: 24),

                    // 作業情報
                    _buildWorkInfo(),
                    const SizedBox(height: 24),

                    // XP内訳
                    _buildXpBreakdown(),
                    const SizedBox(height: 16),

                    // 獲得バッジ
                    if (_xpBreakdown!.earnedBadges.isNotEmpty)
                      _buildEarnedBadges(),
                    const SizedBox(height: 24),

                    // レベルアップ表示
                    if (_newLevel > _oldLevel) _buildLevelUpNotice(),

                    // パンチカード表示
                    _buildPunchCardSection(),
                    const SizedBox(height: 16),

                    // 進捗情報
                    _buildProgressInfo(),
                    const SizedBox(height: 32),

                    // ボタン
                    _buildActionButtons(),
                  ],
                ),
              ),
            ),
    );
  }

  /// 完了メッセージ
  Widget _buildCompletionMessage() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_box, color: Color(0xFF287DFF), size: 32),
          SizedBox(width: 8),
          Text(
            'お疲れ様でした！',
            style: TextStyle(
              fontFamily: 'MaruMonica',
              fontSize: 24,
              color: Color(0xFF287DFF),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// 作業情報
  Widget _buildWorkInfo() {
    final hours = widget.params.durationSeconds ~/ 3600;
    final minutes = (widget.params.durationSeconds % 3600) ~/ 60;
    final seconds = widget.params.durationSeconds % 60;
    final durationString =
        '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';

    // 開始時刻と終了時刻をフォーマット
    final startTimeString =
        '${widget.params.startTime.hour.toString().padLeft(2, '0')}:'
        '${widget.params.startTime.minute.toString().padLeft(2, '0')}';
    final endTimeString =
        '${widget.params.endTime.hour.toString().padLeft(2, '0')}:'
        '${widget.params.endTime.minute.toString().padLeft(2, '0')}';

    // 日付またぎチェック
    final startDate = DateTime(
      widget.params.startTime.year,
      widget.params.startTime.month,
      widget.params.startTime.day,
    );
    final endDate = DateTime(
      widget.params.endTime.year,
      widget.params.endTime.month,
      widget.params.endTime.day,
    );
    final isCrossDay = startDate != endDate;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '作業内容: ',
                style: TextStyle(fontFamily: 'MaruMonica', fontSize: 16),
              ),
              Text(
                widget.params.categoryName,
                style: const TextStyle(
                  fontFamily: 'MaruMonica',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text(
                '作業時刻: ',
                style: TextStyle(fontFamily: 'MaruMonica', fontSize: 16),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$startTimeString → $endTimeString',
                      style: const TextStyle(
                        fontFamily: 'HeadUpDaisy',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (isCrossDay)
                      Text(
                        '（日付またぎ: '
                        '${widget.params.startTime.month}/${widget.params.startTime.day} → '
                        '${widget.params.endTime.month}/${widget.params.endTime.day}）',
                        style: TextStyle(
                          fontFamily: 'MaruMonica',
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text(
                '作業時間: ',
                style: TextStyle(fontFamily: 'MaruMonica', fontSize: 16),
              ),
              Text(
                durationString,
                style: const TextStyle(
                  fontFamily: 'HeadUpDaisy',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// XP内訳
  Widget _buildXpBreakdown() {
    final breakdown = _xpBreakdown!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF287DFF), width: 2),
      ),
      child: Column(
        children: [
          // 基本XP
          _buildXpRow('基本XP:', breakdown.baseXp),
          if (breakdown.badgeBonusXp > 0) ...[
            const SizedBox(height: 8),
            _buildXpRow('バッジボーナス:', breakdown.badgeBonusXp),
          ],
          if (breakdown.slotBonusXp > 0) ...[
            const SizedBox(height: 8),
            _buildXpRow('スロットボーナス:', breakdown.slotBonusXp),
          ],
          const Divider(height: 24, thickness: 1),
          // 合計XP
          _buildXpRow('合計:', breakdown.totalXp, isTotal: true),
        ],
      ),
    );
  }

  /// XP行
  Widget _buildXpRow(String label, int xp, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'MaruMonica',
            fontSize: isTotal ? 18 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          '+${_formatNumber(xp)} XP',
          style: TextStyle(
            fontFamily: 'HeadUpDaisy',
            fontSize: isTotal ? 24 : 18,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? const Color(0xFF287DFF) : null,
          ),
        ),
      ],
    );
  }

  /// 数値フォーマット（カンマ区切り）
  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  /// 獲得バッジ
  Widget _buildEarnedBadges() {
    final badges = _xpBreakdown!.earnedBadges;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: badges.map((badge) => _buildBadgeChip(badge)).toList(),
      ),
    );
  }

  /// バッジチップ
  Widget _buildBadgeChip(app_models.Badge badge) {
    final color = BadgeUiHelpers.getRankColor(badge.rank);
    final icon = BadgeUiHelpers.getBadgeIcon(badge.type);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 4),
          Text(
            badge.type.label,
            style: const TextStyle(fontFamily: 'MaruMonica', fontSize: 12),
          ),
          Text(
            '(${badge.rank.label})',
            style: TextStyle(
              fontFamily: 'MaruMonica',
              fontSize: 10,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// レベルアップ通知
  Widget _buildLevelUpNotice() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        '★ Level UP! Lv$_oldLevel → Lv$_newLevel ★',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'HeadUpDaisy',
          fontSize: 20,
          color: Color(0xFFFF9800), // アクセントカラー
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// パンチカードセクション
  Widget _buildPunchCardSection() {
    final punchCardAsync = ref.watch(punchCardProvider);

    return punchCardAsync.when(
      data: (punchCard) {
        return Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '今週のパンチカード',
                    style: TextStyle(
                      fontFamily: 'MaruMonica',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF287DFF),
                    ),
                  ),
                  Text(
                    '${punchCard.filledCount} / 15',
                    style: const TextStyle(
                      fontFamily: 'MaruMonica',
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildMiniPunchCardGrid(punchCard),
              if (_xpBreakdown!.newSlotsCount > 0) ...[
                const SizedBox(height: 8),
                Text(
                  '+${_xpBreakdown!.newSlotsCount}個新しいスロットを獲得しました！',
                  style: const TextStyle(
                    fontFamily: 'MaruMonica',
                    fontSize: 12,
                    color: Color(0xFF287DFF),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  /// ミニパンチカードグリッド（5×3）
  Widget _buildMiniPunchCardGrid(punchCard) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        childAspectRatio: 1.0,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: 15,
      itemBuilder: (context, index) {
        final isFilled = index < punchCard.filledCount;

        if (isFilled) {
          final slot = punchCard.slots[index];
          return _buildMiniFilledSlot(slot);
        } else {
          return _buildMiniEmptySlot();
        }
      },
    );
  }

  /// ミニスロット：埋まっている
  Widget _buildMiniFilledSlot(slot) {
    final icon = BadgeUiHelpers.getBadgeIcon(slot.badgeType);
    final rankColor = BadgeUiHelpers.getRankColor(slot.rank);

    return InkWell(
      onTap: () => _showBadgeDetail(slot),
      borderRadius: BorderRadius.circular(4),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: rankColor, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: rankColor, size: 16),
            const SizedBox(height: 1),
            Text(
              slot.badgeType.label,
              style: const TextStyle(
                fontFamily: 'MaruMonica',
                fontSize: 7,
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

  /// ミニスロット：空
  Widget _buildMiniEmptySlot() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey[400]!, width: 1),
      ),
    );
  }

  /// バッジ詳細ダイアログを表示
  void _showBadgeDetail(slot) {
    final icon = BadgeUiHelpers.getBadgeIcon(slot.badgeType);
    final rankColor = BadgeUiHelpers.getRankColor(slot.rank);
    final description = BadgeUiHelpers.getBadgeDescription(slot.badgeType);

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

  /// 進捗情報
  Widget _buildProgressInfo() {
    // 計算済みの値を使用（Providerの値が更新されても二重加算しない）
    final nextLevelXp = _xpCalculator.calculateNextLevelXp(_newLevel + 1);
    final currentLevelXp = _newLevel == 0
        ? 0
        : _xpCalculator.calculateNextLevelXp(_newLevel);
    final xpInLevel = _newTotalXp - currentLevelXp;
    final xpNeeded = nextLevelXp - currentLevelXp;
    final progressValue = xpNeeded > 0 ? xpInLevel / xpNeeded : 0.0;
    final xpToNextLevel = nextLevelXp - _newTotalXp;

    return Column(
      children: [
        Text(
          'Level $_newLevel  [ $xpInLevel / $xpNeeded ]  (あと: ${_formatNumber(xpToNextLevel)} XP)',
          style: const TextStyle(fontFamily: 'MaruMonica', fontSize: 16),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progressValue.clamp(0.0, 1.0),
          backgroundColor: Colors.grey.shade300,
          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF287DFF)),
          minHeight: 12,
        ),
        const SizedBox(height: 4),
        Text(
          '${(progressValue * 100).toInt()}%',
          style: const TextStyle(fontFamily: 'HeadUpDaisy', fontSize: 16),
        ),
      ],
    );
  }

  /// アクションボタン
  Widget _buildActionButtons() {
    return Row(
      children: [
        // 閉じるボタン
        Expanded(
          child: ElevatedButton(
            onPressed: _isSaved ? _returnToHome : null,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: const RoundedRectangleBorder(),
              backgroundColor: const Color(0xFF287DFF),
            ),
            child: _isSaved
                ? const Text('閉じる', style: TextStyle(fontFamily: 'MaruMonica'))
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        '保存中...',
                        style: TextStyle(fontFamily: 'MaruMonica'),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
