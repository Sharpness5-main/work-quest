import 'dart:math';
import 'package:work_quest/models/badge.dart';
import 'package:work_quest/models/badge_enums.dart';

/// バッジ判定エンジン
///
/// 8種類のバッジに対する獲得条件を判定し、
/// 対応するバッジオブジェクトを生成します。
class BadgeManager {
  /// 10分（秒）
  static const int tenMinutesInSeconds = 600;

  /// ボーナスXP配列（スロット埋め時）
  /// インデックス 0-14 に対応し、各スロットの値を定義
  static const List<int> bonusXpArray = [
    200, // スロット 0
    400, // スロット 1
    600, // スロット 2
    800, // スロット 3
    1000, // スロット 4
    1200, // スロット 5
    1500, // スロット 6
    1800, // スロット 7
    2100, // スロット 8
    2500, // スロット 9
    3000, // スロット 10
    3500, // スロット 11
    4000, // スロット 12
    4500, // スロット 13
    5000, // スロット 14
  ];

  /// デイリーワーカーをチェック
  ///
  /// その日初めて10分以上作業したか判定します。
  ///
  /// [dailyTotalTime] その日の合計作業時間（秒）。負数は不許可。
  /// [isFirstTodayCheck] その日初めてのバッジ判定か。
  ///
  /// 条件を満たす場合 Badge オブジェクト、満たさない場合 null を返します。
  Badge? checkDailyWorker(int dailyTotalTime, bool isFirstTodayCheck) {
    if (dailyTotalTime < 0) {
      throw ArgumentError.value(
        dailyTotalTime,
        'dailyTotalTime',
        'dailyTotalTime must be non-negative',
      );
    }

    if (dailyTotalTime >= tenMinutesInSeconds && isFirstTodayCheck) {
      final randomSuffix = Random().nextInt(10000);
      return Badge(
        id: '${DateTime.now().millisecondsSinceEpoch}_${randomSuffix}_dailyworker',
        type: BadgeType.dailyWorker,
        rank: BadgeRank.bronze,
        acquiredDate: DateTime.now(),
        acquiredCount: 1,
      );
    }
    return null;
  }

  /// ロングタイムをチェック
  ///
  /// 1回の作業が 30分/60分/120分/240分に達したか判定します。
  /// 対応するランクのバッジを返します。
  ///
  /// [duration] 1回の作業時間（秒）。
  ///
  /// 条件を満たす場合 Badge オブジェクト、満たさない場合 null を返します。
  Badge? checkLongTime(int duration) {
    if (duration < 0) {
      throw ArgumentError.value(
        duration,
        'duration',
        'duration must be non-negative',
      );
    }

    const Map<int, BadgeRank> thresholds = {
      1800: BadgeRank.bronze, // 30分
      3600: BadgeRank.silver, // 60分
      7200: BadgeRank.gold, // 120分
      14400: BadgeRank.platinum, // 240分
    };

    // 最も高いランクの条件に達したものを返す
    BadgeRank? rank;
    for (final entry in thresholds.entries) {
      if (duration >= entry.key) {
        rank = entry.value;
      } else {
        break;
      }
    }

    if (rank != null) {
      final randomSuffix = Random().nextInt(10000);
      return Badge(
        id: '${DateTime.now().millisecondsSinceEpoch}_${randomSuffix}_longtime',
        type: BadgeType.longTime,
        rank: rank,
        acquiredDate: DateTime.now(),
        acquiredCount: 1,
      );
    }
    return null;
  }

  /// ストリークをチェック
  ///
  /// 連続作業日数が 3/5/7/10/14/21/28/35日... に達したか判定します。
  /// このバッジはランク更新を行わず、新規獲得のみ。
  ///
  /// [consecutiveDays] 連続作業日数。
  ///
  /// 条件を満たす場合 Badge オブジェクト、満たさない場合 null を返します。
  Badge? checkStreak(int consecutiveDays) {
    if (consecutiveDays < 0) {
      throw ArgumentError.value(
        consecutiveDays,
        'consecutiveDays',
        'consecutiveDays must be non-negative',
      );
    }

    // 達成日数に対応するランクを判定
    BadgeRank? rank;
    if (consecutiveDays >= 21 && consecutiveDays % 7 == 0) {
      rank = BadgeRank.platinum; // 21, 28, 35... 7日ごと
    } else if (consecutiveDays >= 14) {
      rank = BadgeRank.gold; // 14日
    } else if (consecutiveDays >= 10) {
      rank = BadgeRank.gold; // 10日
    } else if (consecutiveDays >= 7) {
      rank = BadgeRank.silver; // 7日
    } else if (consecutiveDays >= 5) {
      rank = BadgeRank.silver; // 5日
    } else if (consecutiveDays >= 3) {
      rank = BadgeRank.bronze; // 3日
    }

    if (rank != null) {
      final randomSuffix = Random().nextInt(10000);
      return Badge(
        id: '${DateTime.now().millisecondsSinceEpoch}_${randomSuffix}_streak',
        type: BadgeType.streak,
        rank: rank,
        acquiredDate: DateTime.now(),
        acquiredCount: 1,
      );
    }
    return null;
  }

  /// マルチタスクをチェック
  ///
  /// 1日で異なる作業内容の数が 2/3/4/5種類に達したか判定します。
  ///
  /// [categoryCount] その日の異なる作業内容の数。
  ///
  /// 条件を満たす場合 Badge オブジェクト、満たさない場合 null を返します。
  Badge? checkMultiTask(int categoryCount) {
    if (categoryCount < 0) {
      throw ArgumentError.value(
        categoryCount,
        'categoryCount',
        'categoryCount must be non-negative',
      );
    }

    const Map<int, BadgeRank> thresholds = {
      2: BadgeRank.bronze,
      3: BadgeRank.silver,
      4: BadgeRank.gold,
      5: BadgeRank.platinum,
    };

    // 最も高いランクの条件に達したものを返す
    BadgeRank? rank;
    for (final entry in thresholds.entries) {
      if (categoryCount >= entry.key) {
        rank = entry.value;
      }
    }

    if (rank != null) {
      final randomSuffix = Random().nextInt(10000);
      return Badge(
        id: '${DateTime.now().millisecondsSinceEpoch}_${randomSuffix}_multitask',
        type: BadgeType.multiTask,
        rank: rank,
        acquiredDate: DateTime.now(),
        acquiredCount: 1,
      );
    }
    return null;
  }

  /// マラソンをチェック
  ///
  /// 1日の合計作業時間が 120分/240分/480分/600分に達したか判定します。
  ///
  /// [totalDailyTime] 1日の合計作業時間（秒）。
  ///
  /// 条件を満たす場合 Badge オブジェクト、満たさない場合 null を返します。
  Badge? checkMarathon(int totalDailyTime) {
    if (totalDailyTime < 0) {
      throw ArgumentError.value(
        totalDailyTime,
        'totalDailyTime',
        'totalDailyTime must be non-negative',
      );
    }

    const Map<int, BadgeRank> thresholds = {
      7200: BadgeRank.bronze, // 120分
      14400: BadgeRank.silver, // 240分
      28800: BadgeRank.gold, // 480分
      36000: BadgeRank.platinum, // 600分
    };

    // 最も高いランクの条件に達したものを返す
    BadgeRank? rank;
    for (final entry in thresholds.entries) {
      if (totalDailyTime >= entry.key) {
        rank = entry.value;
      } else {
        break;
      }
    }

    if (rank != null) {
      final randomSuffix = Random().nextInt(10000);
      return Badge(
        id: '${DateTime.now().millisecondsSinceEpoch}_${randomSuffix}_marathon',
        type: BadgeType.marathon,
        rank: rank,
        acquiredDate: DateTime.now(),
        acquiredCount: 1,
      );
    }
    return null;
  }

  /// ナイターをチェック
  ///
  /// その日の最後の作業が 20:00～0:00 に開始かつ 10分以上か判定します。
  ///
  /// [lastWorkTimestamp] その日の最後の作業の開始時刻。
  /// [lastWorkDuration] その日の最後の作業の作業時間（秒）。
  ///
  /// 条件を満たす場合 Badge オブジェクト、満たさない場合 null を返します。
  Badge? checkNighter(DateTime lastWorkTimestamp, int lastWorkDuration) {
    if (lastWorkDuration < 0) {
      throw ArgumentError.value(
        lastWorkDuration,
        'lastWorkDuration',
        'lastWorkDuration must be non-negative',
      );
    }

    final int hour = lastWorkTimestamp.hour;

    // 20:00～0:00 に開始かつ 10分以上
    if ((hour >= 20 || hour == 0) && lastWorkDuration >= tenMinutesInSeconds) {
      final randomSuffix = Random().nextInt(10000);
      return Badge(
        id: '${DateTime.now().millisecondsSinceEpoch}_${randomSuffix}_nighter',
        type: BadgeType.nighter,
        rank: BadgeRank.bronze,
        acquiredDate: DateTime.now(),
        acquiredCount: 1,
      );
    }
    return null;
  }

  /// モーニングをチェック
  ///
  /// その日の最初の作業が 5:00～9:00 に開始かつ 10分以上か判定します。
  ///
  /// [firstWorkTimestamp] その日の最初の作業の開始時刻。
  /// [firstWorkDuration] その日の最初の作業の作業時間（秒）。
  ///
  /// 条件を満たす場合 Badge オブジェクト、満たさない場合 null を返します。
  Badge? checkMornings(DateTime firstWorkTimestamp, int firstWorkDuration) {
    if (firstWorkDuration < 0) {
      throw ArgumentError.value(
        firstWorkDuration,
        'firstWorkDuration',
        'firstWorkDuration must be non-negative',
      );
    }

    final int hour = firstWorkTimestamp.hour;

    // 5:00～9:00 に開始かつ 10分以上
    if (hour >= 5 && hour < 9 && firstWorkDuration >= tenMinutesInSeconds) {
      final randomSuffix = Random().nextInt(10000);
      return Badge(
        id: '${DateTime.now().millisecondsSinceEpoch}_${randomSuffix}_mornings',
        type: BadgeType.mornings,
        rank: BadgeRank.bronze,
        acquiredDate: DateTime.now(),
        acquiredCount: 1,
      );
    }
    return null;
  }

  /// マイルストーンをチェック
  ///
  /// 通算作業時間が 50時間ごとに達成したか判定します。
  /// 新規獲得のみで、ランク更新を行いません。
  ///
  /// [totalWorkTime] 通算作業時間（秒）。
  ///
  /// 条件を満たす場合 Badge オブジェクト、満たさない場合 null を返します。
  Badge? checkMilestone(int totalWorkTime) {
    if (totalWorkTime < 0) {
      throw ArgumentError.value(
        totalWorkTime,
        'totalWorkTime',
        'totalWorkTime must be non-negative',
      );
    }

    const int fiftyHoursInSeconds = 50 * 3600;

    if (totalWorkTime > 0 && totalWorkTime % fiftyHoursInSeconds == 0) {
      // マイルストーンのランクを決定
      final int milestoneCount = totalWorkTime ~/ fiftyHoursInSeconds;
      BadgeRank rank;

      if (milestoneCount <= 4) {
        rank = BadgeRank.bronze; // 50h～200h
      } else if (milestoneCount <= 10) {
        rank = BadgeRank.silver; // 250h～500h
      } else if (milestoneCount <= 19) {
        rank = BadgeRank.gold; // 550h～950h
      } else {
        rank = BadgeRank.platinum; // 1000h以上
      }

      return Badge(
        id: '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(10000)}_milestone',
        type: BadgeType.milestone,
        rank: rank,
        acquiredDate: DateTime.now(),
        acquiredCount: 1,
      );
    }
    return null;
  }

  /// すべてのバッジを評価
  ///
  /// 8種類すべてのバッジ獲得条件を判定し、
  /// 獲得したバッジのリストを返します。
  ///
  /// [duration] 1回の作業時間（秒）。
  /// [dailyTotalTime] その日の合計作業時間（秒）。
  /// [consecutiveDays] 連続作業日数。
  /// [categoryCountToday] その日の異なる作業内容の数。
  /// [totalWorkTime] 通算作業時間（秒）。
  /// [lastWorkTimestamp] その日の最後の作業の開始時刻。
  /// [firstWorkTimestamp] その日の最初の作業の開始時刻。
  /// [isFirstTodayCheck] その日初めてのバッジ判定か。
  ///
  /// 獲得したバッジのリストを返します。
  List<Badge> evaluateAllBadges({
    required int duration,
    required int dailyTotalTime,
    required int consecutiveDays,
    required int categoryCountToday,
    required int totalWorkTime,
    required DateTime lastWorkTimestamp,
    required DateTime firstWorkTimestamp,
    required bool isFirstTodayCheck,
    required int lastWorkDuration,
    required int firstWorkDuration,
  }) {
    final List<Badge> acquiredBadges = [];

    // 各バッジを判定
    final dailyWorker = checkDailyWorker(dailyTotalTime, isFirstTodayCheck);
    if (dailyWorker != null) acquiredBadges.add(dailyWorker);

    final longTime = checkLongTime(duration);
    if (longTime != null) acquiredBadges.add(longTime);

    final streak = checkStreak(consecutiveDays);
    if (streak != null) acquiredBadges.add(streak);

    final multiTask = checkMultiTask(categoryCountToday);
    if (multiTask != null) acquiredBadges.add(multiTask);

    final marathon = checkMarathon(dailyTotalTime);
    if (marathon != null) acquiredBadges.add(marathon);

    final nighter = checkNighter(lastWorkTimestamp, lastWorkDuration);
    if (nighter != null) acquiredBadges.add(nighter);

    final mornings = checkMornings(firstWorkTimestamp, firstWorkDuration);
    if (mornings != null) acquiredBadges.add(mornings);

    final milestone = checkMilestone(totalWorkTime);
    if (milestone != null) acquiredBadges.add(milestone);

    return acquiredBadges;
  }
}
