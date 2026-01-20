import 'dart:math' as math;

/// XP計算エンジン
///
/// 作業時間からXPを計算し、レベルアップの判定を行うロジックを提供します。
class XPCalculator {
  /// 1秒あたりのXP（定数）
  static const int baseXpPerSecond = 1;

  /// レベルアップの基本値（定数）
  static const int levelXpBase = 1000;

  /// 基本XPを計算する
  ///
  /// 作業時間（秒）をXPに変換します。
  /// 計算式: baseXP = duration(秒) × 1
  ///
  /// [duration] 作業時間（秒）。負数は不許可。
  ///
  /// 獲得XP（秒数）を返します。
  int calculateBaseXp(int duration) {
    if (duration < 0) {
      throw ArgumentError.value(duration, 'duration', 'duration must be non-negative');
    }
    return duration * baseXpPerSecond;
  }

  /// 指定レベルに必要なトータルXPを計算する
  ///
  /// 次のレベルに到達するために必要なトータルXPを返します。
  /// 計算式: NextLevelXP = level^1.5 × 1000 (端数四捨五入)
  ///
  /// Examples:
  ///   Lv0 : 0 XP
  ///   Lv1 : 1000 XP
  ///   Lv2 : 2828 XP
  ///   Lv3 : 5196 XP
  ///   Lv10: 31623 XP
  ///
  /// [level] レベル（0以上の整数）。負数は不許可。
  ///
  /// そのレベルに到達するために必要なトータルXPを返します。
  int calculateNextLevelXp(int level) {
    if (level < 0) {
      throw ArgumentError.value(level, 'level', 'level must be non-negative');
    }
    if (level == 0) {
      return 0;
    }
    // level^1.5 × 1000 を計算し、四捨五入
    double baseXp = (level * math.pow(level, 0.5).toDouble()) * levelXpBase;
    return baseXp.round();
  }

  /// 現在のトータルXPからレベルを取得する
  ///
  /// 累積XPから現在のレベルを判定します。
  /// 各レベルに必要なXP以上の値であれば、そのレベルと判定します。
  ///
  /// [totalXp] 現在のトータルXP。負数は不許可。
  ///
  /// 現在のレベルを返します。
  int getCurrentLevel(int totalXp) {
    if (totalXp < 0) {
      throw ArgumentError.value(totalXp, 'totalXp', 'totalXp must be non-negative');
    }

    // XPが0の場合はレベル0
    if (totalXp == 0) {
      return 0;
    }

    // level^1.5 × levelXpBase ≈ totalXp を逆算して、おおよそのレベルを求める
    // level ≈ (totalXp / levelXpBase)^(2/3)
    double approxLevel =
        math.pow(totalXp / levelXpBase, 2.0 / 3.0).toDouble();
    int level = approxLevel.floor();
    if (level < 0) {
      level = 0;
    }

    // 端数処理（round）の影響で逆算結果が多少ずれる可能性があるため、
    // 近傍のレベルを少数回チェックして正確なレベルを求める
    int bestLevel = 0;
    for (int candidate = level - 2; candidate <= level + 2; candidate++) {
      if (candidate < 0) {
        continue;
      }
      int requiredXp = calculateNextLevelXp(candidate);
      if (requiredXp <= totalXp && candidate >= bestLevel) {
        bestLevel = candidate;
      }
    }

    return bestLevel;
  }
}
