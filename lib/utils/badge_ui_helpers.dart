import 'package:flutter/material.dart';
import '../models/badge_enums.dart';

/// バッジ表示に関する共通ユーティリティクラス
///
/// PunchCardScreenとResultScreenで使用されるバッジアイコン、
/// ランク色、説明文の取得メソッドを提供します。
class BadgeUiHelpers {
  /// バッジタイプに対応するMaterial Iconを返す
  static IconData getBadgeIcon(BadgeType type) {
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
  static Color getRankColor(BadgeRank rank) {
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
  static String getBadgeDescription(BadgeType type) {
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
}
