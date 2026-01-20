/// バッジの種類を定義する列挙型
enum BadgeType {
  /// 毎日作業するとゲットできるバッジ
  dailyWorker('デイリーワーカー'),

  /// 一度に長時間作業するとゲットできるバッジ
  longTime('ロングタイム'),

  /// 連続して毎日作業するとゲットできるバッジ
  streak('ストリーク'),

  /// 複数のカテゴリーで作業するとゲットできるバッジ
  multiTask('マルチタスク'),

  /// 一日に長時間を累積して作業するとゲットできるバッジ
  marathon('マラソン'),

  /// 夜間(20:00-0:00)に作業するとゲットできるバッジ
  nighter('ナイター'),

  /// 早朝(5:00-9:00)に作業するとゲットできるバッジ
  mornings('モーニング'),

  /// 総作業時間でマイルストーンを達成するとゲットできるバッジ
  milestone('マイルストーン');

  final String label;
  const BadgeType(this.label);

  /// 列挙型から文字列表現を取得
  String toJson() => name;

  /// 文字列から列挙型を取得
  static BadgeType fromJson(String name) {
    return BadgeType.values.firstWhere(
      (badge) => badge.name == name,
      orElse: () => BadgeType.dailyWorker,
    );
  }
}

/// バッジのランク（難易度）を定義する列挙型
enum BadgeRank {
  /// ブロンズランク（難易度：低）
  bronze('ブロンズ'),

  /// シルバーランク（難易度：中）
  silver('シルバー'),

  /// ゴールドランク（難易度：高）
  gold('ゴールド'),

  /// プラチナランク（難易度：最高）
  platinum('プラチナ');

  final String label;
  const BadgeRank(this.label);

  /// 列挙型から文字列表現を取得
  String toJson() => name;

  /// 文字列から列挙型を取得
  static BadgeRank fromJson(String name) {
    return BadgeRank.values.firstWhere(
      (rank) => rank.name == name,
      orElse: () => BadgeRank.bronze,
    );
  }
}
