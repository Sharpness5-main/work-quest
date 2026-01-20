import 'package:freezed_annotation/freezed_annotation.dart';

part 'work_record.freezed.dart';
part 'work_record.g.dart';

/// 作業記録（WorkRecord）モデル
///
/// ユーザーが実施した作業記録を表すモデルです。
/// 作業内容、実施時刻、獲得XPなどを記録します。
@freezed
abstract class WorkRecord with _$WorkRecord {
  const factory WorkRecord({
    /// 記録の一意識別子（UUID）
    required String id,

    /// 作業内容カテゴリのID
    /// WorkCategory の id を参照
    required String categoryId,

    /// 作業時間（秒単位）
    /// 例: 1800 (30分), 3600 (1時間)
    required int duration,

    /// 記録の作成日時
    required DateTime timestamp,

    /// この記録で獲得したXP
    required int xpGained,

    /// 作業に関するメモ（オプション）
    /// 例: "データベース最適化", "バグ修正"
    String? memo,
  }) = _WorkRecord;

  factory WorkRecord.fromJson(Map<String, dynamic> json) =>
      _$WorkRecordFromJson(json);
}
