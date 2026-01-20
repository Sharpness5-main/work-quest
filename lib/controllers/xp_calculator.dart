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
  /// Args:
  ///   duration: 作業時間（秒）
  ///
  /// Returns:
  ///   獲得XP（秒数）
  int calculateBaseXp(int duration) {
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
  /// Args:
  ///   level: レベル（0以上の整数）
  ///
  /// Returns:
  ///   そのレベルに到達するために必要なトータルXP
  int calculateNextLevelXp(int level) {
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
  /// Args:
  ///   totalXp: 現在のトータルXP
  ///
  /// Returns:
  ///   現在のレベル
  int getCurrentLevel(int totalXp) {
    int level = 0;
    // 次のレベルに必要なXPが totalXp を超えるまでレベルを上げていく
    while (calculateNextLevelXp(level + 1) <= totalXp) {
      level++;
    }
    return level;
  }
}
