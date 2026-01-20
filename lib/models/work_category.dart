import 'package:freezed_annotation/freezed_annotation.dart';

part 'work_category.freezed.dart';
part 'work_category.g.dart';

/// 作業内容（WorkCategory）モデル
///
/// ユーザーが定義する作業カテゴリを表すモデルです。
/// 例：「プログラミング」、「デザイン」、「ドキュメント作成」など
@freezed
abstract class WorkCategory with _$WorkCategory {
  const factory WorkCategory({
    /// カテゴリの一意識別子（UUID）
    required String id,

    /// カテゴリの名前
    /// 例："プログラミング", "デザイン"
    required String name,

    /// カテゴリが作成された日時
    required DateTime createdAt,
  }) = _WorkCategory;

  factory WorkCategory.fromJson(Map<String, dynamic> json) =>
      _$WorkCategoryFromJson(json);
}
